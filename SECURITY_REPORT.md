# Security notes

The local development services bind to loopback. For hosting, configure explicit trusted hosts and origins, HTTPS, access controls, and a same-origin reverse proxy. The API requires a UUID session header for data routes and a custom header for mutations. The optional shared access code is not per-user authentication. Session IDs are bearer secrets and must not be exposed in logs.

Workbook input is checked for extension, signature, encryption, decompressed size, member count and worksheet area. The HTTP request body is bounded before parsing. The parser reads formulas as cell data and does not run them. Uploaded filenames are display data. Local job and export identifiers are UUIDs and file downloads use fixed filenames.

The SQL planner validates and quotes identifiers, accepts a fixed timestamp expression set, serializes text as UTF-8 and preserves whitespace and special characters using hex literals where needed. Snapshot values and destination IDs are independently checked. Diagnostic output contains SQL comments. Executable SQL is gated by a saved profile revision, reviewed scope and complete dispositions. Schema-only SQL is inspected as text.

Workbook processing, session jobs, saved profile revisions, and SQL artifacts use process memory. There is no application audit log. Reset clears the active session; inactive sessions expire after 30 minutes. The application does not remove legacy SQLite files, source workbooks, or user downloads. Host-level logging, swap, proxy buffers, and backups must be configured separately.

Verification includes upload limits, malformed archives and schema input, origin and host checks, session-scoped downloads, reset and expiry, SQL-mode compatibility and transaction rollback. In-memory sessions are not shared across workers. Configure resource and rate limits at the hosting boundary.

On 2026-11-27 the npm lockfile audit reported zero known vulnerabilities and the Python requirements audit reported no known vulnerabilities.
