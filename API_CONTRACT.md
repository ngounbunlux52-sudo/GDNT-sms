# Temporary-session API, version 1

The frontend uses the same-origin `/api/v1` path; local development proxies it to `http://127.0.0.1:8000`. Each API request except health and CORS preflight requires an `X-Session-ID` UUID v4. Treat this ID as a bearer secret. Mutations also require `X-SDMS-Request: 1` and a trusted `Origin`. Configure trusted hosts and origins with `SDMS_ALLOWED_HOSTS` and `SDMS_ALLOWED_ORIGINS` for hosting. API responses are not cacheable.

- `GET /health` returns health status.
- `POST /api/auth/login`, `GET /api/auth/status`, and `POST /api/auth/logout` provide `.env`-backed stateless authentication using a signed `HttpOnly`, `SameSite=Lax` session cookie (`sdms_session`) with no persistent `Max-Age`. All `/api/v1/*` routes (except `/health`) and `/api/data/clear` return `401` when unauthenticated. `POST /api/auth/logout` clears the cookie, revokes the token, and purges temporary server session data.
- `POST /jobs` accepts multipart `file` and keeps its analysis in the current session; `GET /jobs` lists that session's jobs and `GET /jobs/{id}` returns the analysis.
- `GET /profiles` lists built-in profiles and the current session's revisions. `PUT /profiles/{id}` saves a temporary revision and `POST /profiles/validate` checks an imported profile.
- `POST /jobs/{id}/draft` accepts `profile`, `ids`, and optional caller-supplied `existing` classifications. It returns statements and skipped records. These classifications are not independently verified.
- `POST /jobs/{id}/diagnostics.csv` accepts the diagnostic body and downloads per-record findings. The legacy `POST /jobs/{id}/draft.sql` returns a plain-text preview when there are candidate statements and a conflict when there are none.
- `POST /jobs/{id}/plan` reconciles workbook records with an imported snapshot against a saved profile revision. The response contains a deterministic review identifier, per-record disposition, parent resolution, and counts.
- `POST /jobs/{id}/exports` takes the reviewed inputs, review identifier and explicit confirmation. A stale or blocked review is rejected. `GET /jobs/{id}/exports` lists immutable generated artifacts.
- Plan and export inputs set `mode` to `treasury` or `test`. The built-in test profile uses `profile_id: "test-only"` and an empty test snapshot if omitted. Mode and profile purpose must match. Zero INSERT plans offer reports only.
- `GET /test-only/schema` downloads the disposable schema. `POST /jobs/{id}/test-only/reference-chapter` takes an explicit integer `id` and downloads the source's revenue chapter 26 statement for that schema.
- `GET /exports/{id}/{kind}` downloads an artifact as `sql`, `manifest`, `report`, or a ZIP `bundle`. `GET /jobs/{id}/validation.json` downloads source validation.
- `POST /mappings` validates reserved-ID CSV or JSON. `POST /schema` inspects a restricted subset of schema-only `CREATE TABLE` statements.
- `DELETE /jobs/{id}`, `DELETE /exports/{id}`, and `DELETE /data/clear` (also aliased at `/api/data/clear`) require `confirmed=true`. Reset clears all data belonging to the current session. Inactive sessions expire after 30 minutes; a backend restart clears all sessions.

If an access code is configured, data routes also require `X-SDMS-Access`. The API does not create an application audit log or persist workbook analysis or exports to disk, and does not connect to the destination database. It cannot control infrastructure logs, swap, proxy buffering, or downloaded files.
