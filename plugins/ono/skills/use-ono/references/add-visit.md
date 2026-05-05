# add-visit.md — add an upcoming appointment to the user's calendar

Use this reference when the user asks you to put a future medical visit
on their Ono planner — "I have a hepatology appointment on Thursday,
add it", "block off May 14 for the dermatology follow-up".

The tool is `add_planned_visit` and it requires the **`schedule.write`**
scope.

## Pattern — confirm-then-write

Same as `log-symptom.md`: dry-run is optional, explicit confirmation
is not.

1. **Restate the visit.** "I'm about to add 'Hepatology follow-up' on
   2026-03-12, with a 1-day reminder. Save it?"
2. **Wait for confirmation.** Yes / no, not a maybe.
3. **Call without `dry_run`.** Response is
   `{ id, title, event_date, calendar_summary }`. Quote
   `calendar_summary` back to the user as the receipt.

If the user wants to inspect what would be created without committing,
pass `dry_run: true` first — the response includes a `would_create`
block with the same shape.

## Schema cheat-sheet

| Field                   | Type    | Notes                                                |
| ----------------------- | ------- | ---------------------------------------------------- |
| `title`                 | string  | **Required.** ≤ 255 chars. e.g. "Hepatology follow-up". |
| `date`                  | string  | **Required.** ISO date (YYYY-MM-DD), today or later. |
| `notes`                 | string  | Optional. Agenda items, prep reminders.              |
| `reminder_days_before`  | int     | 0–60. 0 disables. Defaults to none.                  |
| `dry_run`               | boolean | Validate without writing.                            |

## What this tool does *not* do

- It does not capture provider name, specialty, or location. Those
  belong on the post-visit `visit_journals` record (separate API,
  different scope). If the user volunteers them, ask whether to put
  them in `notes` instead.
- It does not handle recurring visits. One call = one event. If the
  user wants a quarterly follow-up, ask whether to create just the
  next one, and remind them they can re-run the flow when they
  schedule the one after.
- It does not write to a third-party calendar (Google / iCal). The
  event is internal to Ono. If the user wants Google sync, point them
  at `https://ono.bio/settings/integrations`.

## After writing

Quote `calendar_summary` and the disclaimer:

> Added — "2026-03-12 — Hepatology follow-up". I set a reminder for 1
> day before. This is observational health context from your Ono
> record, not medical advice.
