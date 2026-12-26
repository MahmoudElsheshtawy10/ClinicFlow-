# ClinicFlow — system scope v2

Single-clinic academic scheduling prototype. Three roles: Patient, Doctor, Admin. Anonymous browsing is pre-login Patient interaction. All data fictional. HTML/CSS/JS and browser-local storage only.

## Implemented workflows
- Patient: register fictional account, sign in (simulated), search active doctors by name/specialty, book an unoccupied future slot, view own appointments, filter status, cancel own future Confirmed booking or reschedule it to a different future free slot with the same active doctor. Reference stays unchanged; old slot is released.
- Doctor: sign in, view assigned appointments and history, cancel assigned Confirmed booking, mark elapsed assigned Confirmed appointment Completed with attendance Attended or No-show. Add 1–20 unique future minute-precision slots for one day in one batch; reject whole batch if any invalid/duplicate. Remove only own future slot never referenced by appointment or audit.
- Admin: sign in, view/filter all appointments and history, cancel any Confirmed appointment, create doctor with valid unique email and existing specialty, list/activate/deactivate doctors/patients, add unique specialty or rename one (preserving assignment). No specialty deletion. Dashboard shows status counts, active doctors/patients, attended/no-show, available future slots and reschedule count.
- All three dashboards show scoped appointment audit events (Imported, Booked, Rescheduled, Completed, Cancelled) and old/new slot and timestamp.

## Canonical rules
BR-01: User has exactly one role; matching Patient/Doctor profiles; Admin is User only.
BR-02: Email trimmed, normalized and unique; fictional credentials not stored/verified.
BR-03: Each Doctor assigned one unique named Specialty; only active doctors are public.
BR-04: Slot belongs to Doctor; unique date/time per doctor; browser-local future time and minute precision; no intervals.
BR-05: Active Patient and active Doctor; selected unoccupied future Slot must belong to doctor.
BR-06: Appointment links Patient and Slot; reference derived from ID, doctor/time derived from slot.
BR-07: At most one non-Cancelled appointment per slot (Confirmed or Completed).
BR-08: Confirmed can become Cancelled or Completed only; terminal states cannot reopen; attendance Pending until Completed with Attended/No-show.
BR-09: Patient own future cancellation/reschedule; Doctor own assigned cancellation or elapsed completion; Admin any Confirmed cancellation.
BR-10: Reschedule preserves reference/status; old and new slots future and same active doctor; new slot unoccupied; old slot released.
BR-11: No deletion if slot referenced by appointment/history; batch add all-or-nothing.
BR-12: Account deactivation preserves records; inactive accounts cannot sign in; inactive doctor cannot be booked.
BR-13: Appointment and audit visibility scoped by role; actor and timestamp recorded; initial fixtures marked Imported.
BR-14: Local clinic time (browser-local in demo); audit timestamp ISO UTC.
BR-15: Specialty add/rename case-insensitively unique, nonblank, max 100; all affected catalog entries updated.
BR-16: Booking changes and audit events must be atomic in intended backend; SQL unique index protects concurrent claims.
BR-17: Admin dashboard metrics derived from current data and history.

## Exclusions
Real backend, authentication, SQL deployment, multi-device synchronization, recurring schedules, appointment intervals, billing/payments, clinical records, notifications, specialty deletion and cross-doctor rescheduling. No production security or performance claims.
