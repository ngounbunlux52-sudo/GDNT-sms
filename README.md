# GDNT Smart Data Migration System

GDNT-SDMS analyzes Khmer financial XLSX workbooks in temporary sessions, compares them with an approved destination snapshot, and prepares reviewed MySQL or MariaDB SQL exports. Treasury production mappings still require administrator verification.

## Windows setup

Install Python 3.12 and run `setup.bat`. It installs dependencies and a project-local Node runtime. Initial setup needs network access. Run `start.bat` to start both loopback services and open http://localhost:5173. API documentation is available at http://localhost:8000/docs. Run `stop.bat` to stop the application.

## Workflow

The interface provides `ទំព័រដើម` (Home), `បញ្ចូលឯកសារ Excel` (Upload), `ពិនិត្យទិន្នន័យ` (Review), `ផ្ទៀងផ្ទាត់ទិន្នន័យ` (Validation), and `បម្លែងទៅជា SQL` (SQL Export).

1. From `ទំព័រដើម` or `បញ្ចូលឯកសារ Excel`, upload an XLSX workbook. Review the analysis summary, interactive preview, hierarchy, and validation findings.
2. Open `បម្លែងទៅជា SQL` and choose the intended mode.

   - **Diagnostics** shows why records are blocked and offers a CSV report and commented previews covered by the selected profile.
   - **TEST ONLY** has a built-in profile for the entire workbook. Download and run `test_only_schema.sql` on a fresh disposable server, review the workbook with the built-in profile, and download `test_only_complete_import.sql`. Test scripts target the separate `sdms_test_only` schema. The reference chapter is a separate test download and asks for an explicit ID.
   - **Verified Treasury** requires an approved Treasury profile and a complete destination snapshot. Follow the steps below.

### Treasury export

1. Review the workbook before approving the destination.
2. In database mapping, select the dialect and map each applicable table, its columns, keys, ID strategy, category values, and timestamp behavior. Compare the selections with an approved schema, confirm each entity mapping, and save a revision. Use the advanced section to import profile JSON or inspect schema-only SQL.
3. On the SQL page, select the saved profile revision and export scope. Import a destination snapshot and any reserved-ID mapping file. Run the review to see duplicates, changed values, and parent-ID resolution. Resolve blockers before confirming the scope.
4. Confirm the reviewed scope and generate the export. Download SQL, the migration manifest, and the row-level CSV. Executable filenames depend on the selected scope. If there are no INSERT statements, download the report. Entries classified as identical need no insert.

An approved snapshot JSON has `complete_for` and `records`. Supply a complete snapshot for each listed entity, including occupied IDs and all mapped non-timestamp columns other than the ID. Each record has `key`, `id` and `values`. A key is `category:level:code`, for example `revenue:chapter:26`. Declare empty coverage only after verifying the corresponding tables are empty. Reserved-ID mappings use the same key in a JSON object or in `key,id` CSV columns. Approved exclusions are a JSON object mapping the same keys to review reasons.

Use an approved snapshot taken for the intended destination. The executable script assumes transactional InnoDB tables, a compatible UTF-8 connection, and a client that terminates on error and closes the connection. Run through a tested database client without a continue-on-error option. The app generates files for offline review and does not apply them to a database.

## Temporary sessions and hosting

Each page load creates a new session UUID in tab-scoped session storage. Workbook data, parsed jobs, profiles, and generated artifacts live only in server memory for that session. Closing or refreshing a tab discards its active frontend state; server data expires after 30 minutes of inactivity, and Reset removes that session's data immediately. An open tab can still display data already held in React memory after server expiry until the tab is refreshed or closed. A server restart also clears all sessions. The server does not write uploaded workbooks, SQL artifacts, or audit records to its application database or filesystem.

Existing files from earlier versions, including `data/app.sqlite`, are not automatically deleted. Source workbooks and files explicitly downloaded by an operator remain where they were saved. The start/stop scripts retain service process IDs for local service management; they do not contain workbook data.

For hosting, serve the built frontend and proxy `/api` to the backend at the same origin. Set `SDMS_ALLOWED_HOSTS` to a comma-separated list of trusted hostnames and `SDMS_ALLOWED_ORIGINS` to exact trusted HTTP(S) origins, including scheme and port when applicable. Use HTTPS, restrict access through the hosting environment, and configure the proxy and infrastructure not to log request bodies or session headers or persist upload buffers. A session UUID is a bearer secret, not an authenticated user account. `SDMS_ACCESS_TOKEN` can add a shared access code but is not per-user authentication. For an alternate development backend, set `SDMS_API_PROXY` to its URL before starting Vite.

Keep a session on one backend process: in-memory sessions are not shared across workers or servers. Configure upstream request limits and resource limits for the deployment. The application cannot control browser downloads, proxy storage, operating-system swap, backups, or host-level logs.

## Tests

Run `.venv\Scripts\python.exe -m pytest -q` from the project root. For browser tests, start both services, add the project virtual environment's Scripts folder to PATH, then run `npx playwright test` from `frontend`. The tests use local Chrome and the supplied workbook.

Set `SDMS_MARIADB_BIN` to the unpacked MariaDB Windows bin folder to enable disposable database tests. See [TEST_REPORT.md](TEST_REPORT.md) and [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md).
