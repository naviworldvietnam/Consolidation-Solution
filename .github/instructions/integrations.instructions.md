---
applyTo: "**/Integration/**, **/Api/**, **/*Api*.al, **/*Integration*.al, **/*Webhook*.al"
description: "Integration patterns — REST, webhooks, OAuth, idempotency, retry, schema versioning"
---

# Integration Rules

> Applies to integration code, API pages, webhook handlers. Read in addition to `.github/copilot-instructions.md` and `al-coding.instructions.md`.

---

## 1. Pattern Selection

Default to **cloud-compatible, scalable** designs.

| Pattern | Use when | AL implementation |
|---|---|---|
| **REST API (outbound)** | BC calls a third-party service | `HttpClient` + `HttpRequestMessage` / `HttpResponseMessage`; never DotNet HTTP types |
| **REST API (inbound)** | Third-party calls BC | Custom **API Pages** (`PageType = API`) with OData V4 binding; use `APIPublisher`, `APIGroup`, `APIVersion` properties |
| **Webhook / Event push** | BC pushes events to external | Outbound HTTP from a **Codeunit subscribed to business events** (e.g., `OnAfterPostSalesDoc`) |
| **Azure Function** | Heavy compute / non-AL logic / orchestration | BC calls the Function over HTTPS; pass auth via Function key in `IsolatedStorage` or AAD token |
| **Power Platform** | Citizen-developer flows, approvals, no-code automations | Expose BC entities via **standard or custom connector**; use Power Automate flows on top |
| **Dataverse** | Bi-directional sync with Dynamics 365 CE / Sales / Customer Service | Use **Business Central – Dataverse integration** (standard) before custom code |
| **Microsoft Fabric / OneLake** | Analytics, BI, large-volume read | Enable **Read-Scale-Out** + Fabric Link; never mass-export via OData for analytics |
| **Event-based / message bus** | Loose coupling, async, multi-consumer | Push to **Azure Service Bus / Event Grid** from a BC codeunit; consumers subscribe independently |

---

## 2. Outbound HTTP Pattern

```al
procedure CallExternalApi(Payload: Text) Response: Text
var
    Client: HttpClient;
    Request: HttpRequestMessage;
    ResponseMsg: HttpResponseMessage;
    Content: HttpContent;
    Headers: HttpHeaders;
    Url: Text;
    Token: SecretText;
begin
    Url := GetEndpoint();           // from Setup table
    Token := GetOAuthToken();        // from IsolatedStorage / AAD

    Content.WriteFrom(Payload);
    Content.GetHeaders(Headers);
    Headers.Clear(); // drop default Content-Type so we set it explicitly below
    Headers.Add('Content-Type', 'application/json');

    Request.Method := 'POST';
    Request.SetRequestUri(Url);
    Request.Content := Content;
    Request.GetHeaders(Headers);
    // HttpHeaders.Add(Text, SecretText) overload requires runtime 10.0+ (BC 22+)
    Headers.Add('Authorization', SecretStrSubstNo('Bearer %1', Token));

    if not Client.Send(Request, ResponseMsg) then
        Error(ConnectionFailedErr);

    if not ResponseMsg.IsSuccessStatusCode() then
        HandleHttpError(ResponseMsg);

    ResponseMsg.Content.ReadAs(Response);
end;
```

Rules:
- Wrap in **retry-with-backoff** (3 attempts, exponential, max 30s total) — respect `429 Retry-After`
- Log call boundary via `Session.LogMessage` with correlation ID
- Never block UI thread for slow external calls — push to **Job Queue** instead
- Use `SecretText` and `SecretStrSubstNo` so secrets never leak to telemetry

---

## 3. Inbound API Page

```al
page 50130 "NWV Customer API"
{
    PageType = API;
    APIPublisher = 'naviworld';
    APIGroup = 'sales';
    APIVersion = 'v1.0';
    EntityName = 'customer';
    EntitySetName = 'customers';
    SourceTable = Customer;
    DelayedInsert = true;
    ODataKeyFields = SystemId;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(systemId; Rec.SystemId) { Caption = 'systemId'; Editable = false; }
                field(displayName; Rec.Name) { Caption = 'displayName'; }
                ...
            }
        }
    }
}
```

Rules:
- **Version your API** (`APIVersion = 'v1.0'`); **never break a published version** — publish `v2.0` instead
- Always include `SystemId` as the OData key
- Use `DelayedInsert = true` so insert/modify happens after all fields are populated
- Document the contract: payload examples, error codes, SLA — in repo `/docs/api/`

---

## 4. Authentication

- ✅ **OAuth 2.0** (AAD/Entra ID) — default
- ✅ **Function key** for Azure Functions — store in `IsolatedStorage`
- ❌ **Basic Auth** — banned for new integrations
- ❌ **Embedded API keys in code** — banned

```al
// Get an AAD token for an Azure Function or Graph
procedure GetOAuthToken(): SecretText
var
    OAuth2: Codeunit OAuth2;
    AccessToken: SecretText;
    Scopes: List of [Text];
begin
    Scopes.Add(GetScope());                 // e.g., 'https://graph.microsoft.com/.default'
    OAuth2.AcquireTokenWithClientCredentials(
        GetClientId(),
        GetClientSecretFromStorage(),
        GetAuthUrl(),
        '',
        Scopes,
        AccessToken);
    exit(AccessToken);
end;
```

---

## 5. Secret Storage

```al
// Write
IsolatedStorage.Set('NWV.Sales.ClientSecret', SecretValue, DataScope::Module);

// Read
IsolatedStorage.Get('NWV.Sales.ClientSecret', DataScope::Module, SecretValue);
```

- Scope: `User`, `Company`, or `Module` — pick the smallest that works
- Key naming: `<Affix>.<Module>.<Purpose>` → `NWV.Sales.ClientSecret`
- Never store secrets in regular fields, even if encrypted

---

## 6. Idempotency

- Every **inbound** integration handler must be safe to retry
- Use a **correlation ID** (header or payload field) and a **dedupe table** keyed on `(SourceSystem, CorrelationId)`
- On duplicate: return the cached response with the original status code, do not re-process

```al
// Pseudo-pattern
if NWVIdempotencyLog.Find(SourceSystem, CorrelationId) then begin
    ReturnCachedResponse(NWVIdempotencyLog);
    exit;
end;
ProcessPayload(...);
NWVIdempotencyLog.Insert(SourceSystem, CorrelationId, ResponseSnapshot);
```

---

## 7. Retry & Throttling

- 3 attempts, exponential backoff (e.g., 1s, 4s, 16s)
- Honour **`Retry-After`** header on `429` and `503`
- **Circuit-break** after N consecutive failures — log and stop, don't hammer

---

## 8. Logging Boundaries

Every integration call must log boundary events:

| Event | When | Severity |
|---|---|---|
| `NWV-INT-1001` | Outbound request sent | Normal |
| `NWV-INT-1002` | Inbound request received | Normal |
| `NWV-INT-2001` | HTTP error (4xx) | Warning |
| `NWV-INT-2002` | HTTP error (5xx) | Warning |
| `NWV-INT-3001` | Retry exhausted / circuit open | Error |
| `NWV-INT-9001` | Auth token refresh failure | Error |

Always include `correlation_id`, `source_system`, `endpoint`. Never log payloads with PII or secrets.

---

## 9. Schema Versioning

- Increment `APIVersion` on any breaking change (field removed, type changed, semantic change)
- Keep prior version active for at least one **major** release cycle
- Document deprecation in `CHANGELOG.md` and the API readme

---

## 10. Anti-Patterns (Copilot must reject)

- ❌ Polling BC from external every minute when an event push would do
- ❌ Custom OData endpoint when a Page API or standard API exists
- ❌ Synchronous calls to slow external systems on user-interactive triggers (use Job Queue / Task Scheduler instead)
- ❌ Hard-coded URLs/keys; use `Setup` table + `IsolatedStorage`
- ❌ Returning raw exceptions or stack traces to external callers — wrap in clean error contracts
- ❌ Mass-exporting via OData for analytics — use Fabric Link / Read-Scale-Out
- ❌ Storing OAuth refresh tokens in regular table fields

---

## 11. Documentation Per Integration

Every integration must have a readme in `/docs/integrations/<name>/` with:
- Sequence diagram (Mermaid)
- Sample request and response payloads
- Error codes and meanings
- SLA (latency, throughput, retry policy)
- Contact owner (NWV side + customer side)
