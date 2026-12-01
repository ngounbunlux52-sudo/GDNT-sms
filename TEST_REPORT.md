# Test report

## Temporary-session refactor

The refactored application was verified with 34 Python tests passing; six optional disposable MariaDB tests were skipped in this run. Three Playwright tests passed against isolated development services using the supplied workbook, including a newly opened tab, per-request session headers, export, reset, and re-upload. The TypeScript and Vite production build passed. Session tests cover concurrent users, cross-session denial, idle expiry, reset racing upload and export, and in-memory handling of a large upload.

The sections below document earlier test runs against the previous architecture. References there to persistent SQLite state, saved browser QA exports, and audit retention describe that earlier version, not the current runtime.

## Institutional frontend redesign verification

Local execution on 2026-11-27 after the complete institutional UI/UX redesign.

- **Frontend build**. `npm run build` (`tsc --noEmit && vite build`) passed with zero TypeScript or bundler errors.
- **Browser regression suite**. All 3 Playwright tests (`tests/migration.spec.ts` and `tests/workflow.spec.ts`) passed in 7.1s on local Chrome with zero console errors, zero uncaught page errors, and zero failed HTTP requests.
- **Responsive & accessibility checks**. Automated `axe-core` WCAG 2.0 and 2.1 Level A/AA checks passed across `ទំព័រដើម`, `ផ្ទាំងគ្រប់គ្រង`, `បញ្ចូលឯកសារ Excel`, and `ការកំណត់` in both light and dark modes, with verified zero horizontal overflow across desktop (`1440px`), tablet (`820px`), and mobile (`390px`) viewports.
- **Python & disposable MariaDB 11.4.14 suite**. All 22 `pytest` tests passed, including end-to-end execution of the freshly browser-downloaded `test_only_complete_import.sql` (`26` chapters, `166` accounts, and `655` subaccounts = `847` total financial records) and byte-for-byte verification of revenue Chapter 26 (`test_only_reference_chapter.sql` with ID `32`) against `insert_chapter_26_income_id32.sql`.

## Empty SQL download regression

The owner's saved draft contained zero executable statements. Reproducing the old path with the real workbook and default profile found 821 records with no entity mapping, 16 with no expenditure category mapping, and 10 with no approved reserved ID. The separate diagnostics CSV accounted for all 847 records.

Playwright uploaded the real workbook and read both downloaded TEST ONLY files. The complete file contained exactly 26 chapter, 166 account and 655 subaccount INSERT statements. The reference file contained the exact chapter statement from the supplied SQL fixture. The tests also covered an incomplete Treasury profile, a duplicate destination snapshot and empty export protection.

All 22 Python tests, all three Playwright tests and the frontend build passed. Both browser downloads executed successfully on disposable MariaDB. Database comparison verified both numeral representations, the original Khmer descriptions and explanations, every parent relationship, and the exact reference chapter values.

## Earlier engineering acceptance

Local execution on 2026-11-27.

- **Python**. All 20 tests passed with disposable MariaDB and the browser-download fixture enabled. The suite covers the workbook, exact SQL example, safe draft download, reconciliation and parent dependencies, profile revisions, stale review rejection, audit, retention, upload limits and download access. The TestClient warning was resolved by using `httpx2`.
- **Browser**. All three Playwright tests passed on local Chrome. The complete journey used the actual workbook, checked both worksheet counts, searched both numeral systems, selected the hierarchy record, configured a synthetic destination, recovered from duplicate reconciliation, and downloaded a complete SQL file. The test also reviewed history and audit and checked console errors and failed API requests. The build passed TypeScript and Vite.
- **Accessibility**. axe WCAG 2.0 and 2.1 A/AA scans passed on the dashboard, upload and settings pages. Tests checked keyboard focus, a 390-pixel mobile viewport, and dark settings. Automated checks do not replace manual screen-reader testing.
- **Database**. MariaDB 11.4.14 ran in a fresh loopback-only instance with synthetic InnoDB tables. Tests exercised default SQL mode and `ANSI_QUOTES,NO_BACKSLASH_ESCAPES`, Unicode, apostrophes, backslashes, newlines, empty strings, NULL, generated parent IDs, foreign-key failure, duplicate rejection and rollback. The browser-downloaded script inserted **26 chapters, 166 accounts and 655 subaccounts**. The test compared source descriptions and explanations byte for byte and checked the parent relationship for every coded record. [MariaDB Server releases](https://mariadb.org/mariadb/all-releases/)

Both workbook copies had identical SHA-256 hashes. Revenue contained 10 chapters, 69 accounts and 273 subaccounts. Expenditure contained 16, 97 and 382. The parser retained 16 headings and 90 comments. Revenue chapter 26 on row 211 matched the supplied SQL file with explicit fixture ID 32.

Browser retries exposed a form label, contrast, an unfocusable mobile scroll area, cross-origin download behavior, and a missing favicon request. They were corrected before the passing regression. Screenshots are in `data/qa-screenshots`. The screenshots and test SQL stay local because they may contain workbook information.

Synthetic parsing benchmark with Python allocation tracing enabled. These times exclude workbook creation and database work.

| Records | Elapsed | Python allocation peak |
| ---: | ---: | ---: |
| 1,000 | 0.18 s | 2.7 MiB |
| 10,000 | 2.01 s | 27.3 MiB |
| 100,000 | 20.86 s | 269.2 MiB |
