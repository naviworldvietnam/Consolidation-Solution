---
applyTo: ".github/workflows/**, **/AL-Go-Settings.json, **/*.yml, **/*.yaml, **/build.ps1"
description: "DevOps — AL-Go for GitHub, CI/CD, AppSource auto-submission, Git/PR workflow"
---

# DevOps Rules

> Applies to CI/CD pipelines, build scripts, workflow files. Read in addition to `.github/copilot-instructions.md`.

---

## 1. Toolchain — AL-Go for GitHub (preferred)

NaviWorld uses **AL-Go for GitHub** as the standard build/release framework for BC extensions:

- Repo bootstrap: use the AL-Go template (`microsoft/AL-Go-AppSource` for AppSource apps, `microsoft/AL-Go-PTE` for per-tenant)
- All pipeline behaviour configured via `AL-Go-Settings.json` — **don't write hand-rolled YAML** unless you know AL-Go cannot do it
- Update AL-Go to latest stable release every quarter (read release notes — there are breaking changes)

> **Source:** GitHub — `github.com/microsoft/AL-Go`

---

## 2. Required Pipelines

| Pipeline | Trigger | Purpose |
|---|---|---|
| **CI build** | Every PR + push to `main` | Compile, run all four analyzers, run tests |
| **Nightly build** | Cron @ 02:00 ICT | Full rebuild + signing on the latest BC artifact |
| **Release** | Manual dispatch / tag push | Sign, package, upload to OneDrive/Storage, notify |
| **AppSource submission** (AppSource apps only) | Manual dispatch | Auto-submit to Partner Center |

All pipelines must run with **no warnings suppressed** and **all four analyzers enabled** (CodeCop, AppSourceCop, PerTenantExtensionCop, UICop).

---

## 3. Secrets & Signing

- Store secrets in **GitHub Environment Secrets** (not repo secrets) so they can be scoped to `production` / `staging`
- Code-signing certificate stored encrypted; pipeline retrieves it via Azure Key Vault when possible
- Required secrets:
  - `LICENSEFILEURL` (BC license)
  - `INSIDERSASTOKEN` (insider builds, optional)
  - `CODESIGNCERTIFICATEURL` + `CODESIGNCERTIFICATEPASSWORD` (signing)
  - `APPSOURCECONTEXT` (Partner Center auto-submission, AppSource only)
  - `STORAGECONTEXT` (publish artifacts to Azure Storage)
- **Never** print secrets to logs — pipeline output is retained

---

## 4. Branch Protection

`main` must be protected:
- ✅ Require PR review (≥ 1 approver, project lead for breaking changes)
- ✅ Require CI checks to pass
- ✅ Require branches to be up-to-date before merge
- ✅ Require linear history (squash or rebase merges only)
- ✅ Block force-push and direct push
- ✅ Required signing on commits (GPG / SSH)

---

## 5. Branch & Commit Conventions

### Branches
- `feature/NWV-<ticket>-<short-desc>`
- `bugfix/NWV-<ticket>-<short-desc>`
- `hotfix/NWV-<ticket>-<short-desc>`
- `release/<major.minor>` (release branches)

### Commits — Conventional Commits

```
feat(sales): add loyalty card validation
fix(integration): retry on 429 with exponential backoff
chore(deps): bump BC artifacts to 25.4
test(sales): cover VIP discount edge case
docs(api): document v1.0 customer endpoint
```

Allowed types: `feat`, `fix`, `chore`, `test`, `docs`, `refactor`, `perf`, `ci`, `build`.

---

## 6. PR Template

Required sections in `.github/pull_request_template.md`:

- **Description** — what & why
- **Ticket link** — Azure DevOps / Jira / Linear URL
- **Type of change** — feature / bugfix / chore / breaking
- **Test evidence** — test names, screenshots for UI changes, before/after for behaviour changes
- **Breaking changes?** — yes/no; if yes, deprecation plan
- **Documentation updated?** — README / CHANGELOG / ADR
- **Checklist** — analyzers pass, tests added, no `SUPER` required, no banned patterns

---

## 7. Versioning

- **SemVer** in `app.json`: `<major>.<minor>.<build>.<revision>`
- `<build>` and `<revision>` set automatically by AL-Go from run number
- Bump `<minor>` for new features, `<major>` for breaking changes
- Each version must have a `CHANGELOG.md` entry (Keep a Changelog format)

---

## 8. Dependencies

- Pin BC artifact version in `AL-Go-Settings.json` — do not float on `latest`
- Schedule a **monthly dependency-review PR** (BC artifact bump + AL-Go bump)
- Test against **next-major** BC artifact in a separate workflow to catch upgrade-impact early

---

## 9. AppSource Submission Pipeline

- Enable AL-Go's `Deliver to AppSource` workflow
- `AppSourceContext` secret holds Partner Center credentials
- Submission triggers on **release tag matching `v*.*.*.*`**
- Artifacts published: `.app`, `.runtime.app`, `Test.app`, library apps
- Manual smoke test on a sandbox tenant before approving the Partner Center submission

> **Source:** Microsoft Learn — *Submit your app to AppSource* and the AL-Go `Deliver to AppSource` action.

---

## 10. Telemetry / Observability for Pipelines

- Emit pipeline metrics (build time, test count, failures) to a tracking sheet or Application Insights
- Alert the team channel on **CI failure on `main`** (Slack/Teams webhook) — do not let red builds linger
- Track **mean time to recovery** as a DORA metric

---

## 11. Anti-Patterns

- ❌ Hand-written workflow YAML when AL-Go covers the scenario
- ❌ Suppressing analyzer warnings in `AppSourceCop.json` without a `<TODO>` comment and ticket link
- ❌ Inlining secrets into `app.json` or `AL-Go-Settings.json`
- ❌ Pushing `.app` files into Git — they belong in artifacts / storage
- ❌ Skipping tests "because the build is failing" — fix the test or revert the change
- ❌ Force-pushing to `main` or release branches
