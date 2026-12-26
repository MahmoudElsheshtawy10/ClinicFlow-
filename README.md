# ClinicFlow v2 — Academic prototype

Recovered original source revision 3da1d3e, extended for a proposed 7-day / 3-student course project.

## Run
Extract ZIP. Open dist/index.html in a modern browser (recommended: start static server from project root: `python -m http.server 8000 --directory dist`, open http://localhost:8000). Choose Sign in → Patient / Doctor / Admin → Continue as demo. No real passwords needed. For a fresh demo use an incognito window or clear this site's local storage.

Patient: book, reschedule same doctor, cancel, filter and audit. Doctor: schedule batch, mark elapsed visits Attended/No-show, cancel, history. Admin: accounts, specialties add/rename, metrics, history. A fictional elapsed sample booking is available from a fresh seed for testing attendance.

## Structure
dist/index.html, dist/assets/style.css, dist/assets/app.js; dist/documentation/database.sql, system-scope.md, system-architecture.md. tests/smoke.cjs is a Chromium/Playwright smoke test (install Playwright separately, use browser path if needed). SQL Server schema is not deployed, connected or executed. No backend or real authentication. Never enter real personal data. The demo is browser-local; simultaneous clients are not synchronized.
