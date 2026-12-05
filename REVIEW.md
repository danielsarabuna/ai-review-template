# Code Review Rules (`REVIEW.md`)

> Dedicated defect checklist for critic agents (`/code-review`, AWS Kiro Reviewer, or PR review bots).
> Do **not** comment on formatting already enforced by the linter. Focus strictly on bugs, security, and regressions.

## Severity Levels

- **`[BLOCKING]`** — Must be fixed before opening or merging a PR.
- **`[WARN]`** — Likely maintenance or reliability issue; fix or explain why it is safe.
- **`[NIT]`** — Optional clarity improvement; never blocks a PR.

---

## 1. Correctness & Null / Boundary Safety `[BLOCKING]`

- Flag unchecked `null` / `undefined` / `None` dereferences on external inputs, DB queries, optional env vars, and array indexing.
- Flag off-by-one errors in pagination, slicing, rate limits, and retry counters.
- Flag silent error swallowing (`catch {}`, ignored error return values, unawaited promises).
- Flag non-deterministic assumptions in tests (wall-clock `Date.now()`, unseeded random, ordering without `ORDER BY`).

## 2. Security & Authz `[BLOCKING]`

- Every new or modified route/endpoint must explicitly verify **authentication** and **resource-level authorization** (ownership / tenant / role check — never trust client-supplied `userId` or `tenantId`).
- No string-interpolated SQL, shell commands, or HTML (`dangerouslySetInnerHTML` / `innerHTML` without sanitization).
- No hardcoded secrets, API keys, JWT secrets, or `.env` values committed or logged.
- Validate and bound all request payloads (types, string lengths, pagination limits, upload sizes).

## 3. Resource & Memory Leaks `[BLOCKING]`

- Every opened connection, stream, file handle, timer (`setInterval`), event listener, or subscription must have a deterministic cleanup / disposal path (`finally`, `using`, `AbortController`, `useEffect` cleanup).
- Flag unbounded in-memory caches, maps, or arrays that grow per request without eviction or size caps.
- Every outbound HTTP / DB / RPC call must set a timeout and propagate cancellation tokens where supported.

## 4. Database & Data Integrity `[BLOCKING]`

- Multi-step writes that must succeed or fail together must run inside a transaction.
- Flag N+1 query loops inside request handlers or batch jobs.
- Migrations must be safe for zero-downtime rollout: no destructive `DROP COLUMN` / `NOT NULL` without a backfill or default on live tables.
- Idempotency required on webhooks, payment callbacks, and queue consumers.

## 5. Tests & Regression Coverage `[BLOCKING]`

- Every new route, state transition, or bug fix must include at least one automated test covering the failure or edge case.
- Flag deleted or weakened assertions (`skip`, broadened snapshots, mocked-away logic under test).
- Flag breaking changes to public API response shapes, status codes, or shared types without updating callers.

## 6. Concurrency & Race Conditions `[WARN]`

- Flag check-then-act patterns on shared state or DB rows without locking, optimistic concurrency (`version`), or unique constraints.
- Flag shared mutable module-level state in request handlers.

---

## Output Format

Report findings grouped by severity, with exact `file:line`, why it breaks, and the minimal fix:

```text
[BLOCKING] src/api/orders.ts:48 — Missing tenant ownership check on orderId.
Why: Any authenticated user can read another tenant's order by guessing the ID.
Fix: Scope the query with `WHERE id = $1 AND tenant_id = $2` using `req.auth.tenantId`.
```

If no `[BLOCKING]` or `[WARN]` issues exist, reply with `PASS` and list what was verified.
