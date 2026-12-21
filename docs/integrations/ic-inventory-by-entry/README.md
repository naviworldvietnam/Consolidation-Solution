# IC Inventory by Entry API

## Request

The API uses the same response fields and calculations as the IC Inventory API, but each request requires one positive Item Ledger Entry number. The Business Unit field `NWV IC Inventory Entry Nos.` accepts multiple numbers separated by `|`; the consolidation import makes one API request per number.

```http
GET /api/NWV/NWVCons/v1.0/companies({companyId})/nwvGetICByEntries?$filter=entryno%20eq%201234
```

`entryno` must be a single integer filter. Requests without it, or with a non-integer or non-positive value, are rejected. The endpoint is read-only.

## Response

The response follows the standard Business Central API collection shape and includes the inventory fields exposed by the existing `consGetICs` API. For example:

```json
{
  "value": [
    {
      "entryno": 1234,
      "postingdate": "2026-12-01",
      "itemno": "ITEM-001"
    }
  ]
}
```

An unknown Entry No. returns an empty `value` collection.

## Flow

```mermaid
sequenceDiagram
    participant Client
    participant BC as Business Central API
    participant ILE as Item Ledger Entry
    Client->>BC: GET with entryno filter (OAuth 2.0)
    BC->>ILE: Read the specified entry and calculate inventory values
    ILE-->>BC: Entry data
    BC-->>Client: API response
```

## Errors and service limits

Missing or invalid Entry No. filters are rejected by the API page. Authentication and platform errors follow standard Business Central API behavior. The endpoint is synchronous and subject to the Business Central service limits; no separate latency or throughput SLA is defined.
