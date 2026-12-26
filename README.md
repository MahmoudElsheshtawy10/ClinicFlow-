# ClinicFlow — Online Clinic Appointment Booking System

An academic web prototype for a clinic appointment booking workflow. ClinicFlow demonstrates how patients find doctors and manage appointments, how doctors manage schedules and visit outcomes, and how administrators manage specialties and review system activity.

> **Academic prototype only.** ClinicFlow uses fictional demo data and browser-local storage. It is not a real medical service. There is no deployed backend, API, live authentication, or connected SQL Server database. The SQL Server schema in `dist/documentation/database.sql` is a proposed database design for the Software Engineering deliverables; it has not been deployed or executed against a live SQL Server instance.

## Project team

- **Mahmoud Adel Mahmoud Elsheshtawy** (محمود عادل محمود الششتاوي)
- **Youssef Mohamed Abu Elmaaty** (يوسف محمد ابو المعاطي)
- **Nedal Ahmed Saeed** (نضال احمد سعيد)

## Features in the prototype

### Patient portal
- Browse doctors and medical specialties.
- View available appointment slots.
- Book an appointment.
- Reschedule or cancel an appointment.
- Review appointment history and status.

### Doctor portal
- View assigned appointments.
- Create and manage availability slots, including batch scheduling.
- Mark eligible visits as **Attended** or **No-show**.
- Review appointment history.

### Admin portal
- Review dashboard metrics and appointment activity.
- Add and rename medical specialties.
- Review users, appointments, and appointment history.

### Business rules represented in the demo
- A slot cannot have more than one active booking.
- Cancelled bookings remain in the history.
- Rescheduling checks the destination slot and preserves the appointment history.
- Attendance outcomes are available only for eligible elapsed appointments.
- Demo data is stored per browser using `localStorage`; separate browsers/devices do not share data.

## Technology

- HTML5
- CSS3
- Vanilla JavaScript
- Browser `localStorage` for demo persistence
- SQL Server / T-SQL schema as a **design artifact only**

## Run locally

### Option 1 — Open the page directly

1. Download and extract the repository.
2. Open `dist/index.html` in a modern browser.
3. Choose **Sign in**, then select the Patient, Doctor, or Admin demo portal.
4. Continue as demo.

### Option 2 — Start a local static web server (recommended)

From the repository root, run:

```bash
python -m http.server 8000 --directory dist
```

Then open:

```text
http://localhost:8000
```

No package installation or backend service is required to run the prototype.

## Demo data and reset

The app seeds fictional demo records in browser storage. To reset the demo, clear the site's local storage in browser developer tools or open the site in a private/incognito window. Do not enter real patient or personal information.

## Repository structure

```text
ClinicFlow/
├── README.md
├── .gitignore
├── dist/
│   ├── index.html
│   ├── assets/
│   │   ├── app.js
│   │   └── style.css
│   └── documentation/
│       ├── database.sql
│       ├── system-architecture.md
│       └── system-scope.md
└── tests/
    ├── logic.cjs
    ├── smoke.cjs
    └── test-results.txt
```

## Tests

The repository includes:

- `tests/logic.cjs` — automated checks for core booking and workflow logic.
- `tests/smoke.cjs` — browser smoke-test script (requires Playwright/Chromium to be installed separately).
- `tests/test-results.txt` — recorded results from the available logic checks.

The logic checks previously completed successfully (12 checks). A full browser/Chromium run was not completed in the preparation environment. Run browser smoke tests only after installing the required Playwright browser dependencies.

## Architecture and database status

The current implementation is a static frontend prototype:

```text
Browser UI (HTML/CSS)
        ↓
Vanilla JavaScript business rules
        ↓
Browser localStorage (fictional demo data)
```

The proposed production-style architecture and SQL Server schema are documented separately under `dist/documentation/`. They are intended to support the academic diagrams (Context, Use Case, Sequence, Class, Activity, ERD, and Gantt/CPM); they do not imply that an API or database connection exists in this prototype.

## Important limitations

- No ASP.NET Core / Node.js backend or REST API.
- No live SQL Server connection or database migration has been run.
- No real user authentication, authorization, email/SMS, payments, or medical records.
- Data is local to the current browser profile and is not synchronized across users.
- All people, doctors, appointments, and clinical specialties are fictional demo data.

## Academic schedule

The project documentation uses a proposed seven-day schedule for a three-student team. This is a planning baseline for the Gantt chart and Critical Path Method (CPM), not a claim that the work was actually performed over seven calendar days.
