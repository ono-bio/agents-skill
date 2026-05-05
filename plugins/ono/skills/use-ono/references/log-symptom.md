# log-symptom.md — append a symptom entry on the user's behalf

Use this reference when the user asks you to record a symptom in their
Ono journal — phrasings include "log this", "add to my journal", "I just
had a headache, save that".

The tool is `add_log` and it requires the **`log.write`** scope. If the
user's token doesn't carry it the call returns `error.code: -32002`;
walk them through re-authorizing at `https://ono.bio/settings/agents`.

## Pattern — confirm-then-write

Writes are not undoable from the agent side. Always confirm with the
user *before* calling `add_log` without `dry_run`. The flow:

1. **Restate the entry.** Read back what you parsed — symptom, severity
   (1–10), body area, duration, notes — and ask "save this?"
2. **Optionally dry-run first.** If you want to surface what Ono will
   store before committing, call `add_log` with `dry_run: true`. The
   response includes a `would_create` block — you can quote that back to
   the user without anything being persisted yet.
3. **Wait for explicit confirmation** ("yes", "save it", "go ahead"). A
   tentative answer ("I think so") is not confirmation — ask again.
4. **Call once.** Drop `dry_run`, send the same payload, get back
   `{ id, symptom, logged_at }`, and tell the user it's saved.

## Schema cheat-sheet

| Field              | Type    | Notes                                                  |
| ------------------ | ------- | ------------------------------------------------------ |
| `symptom`          | string  | **Required.** Short label, e.g. "Headache".            |
| `severity`         | int     | 1–10. Ask if user gave a verbal cue ("mild" → ~3).     |
| `duration_minutes` | int     | Total minutes. Convert "an hour and a half" → 90.      |
| `body_area`        | string  | "left temple", "lower back".                           |
| `notes`            | string  | Free text — anything the user volunteered.             |
| `tags`             | array   | Short tags. Optional.                                  |
| `logged_at`        | string  | ISO 8601. Defaults to "now" if you omit it.            |
| `dry_run`          | boolean | Validate without writing. See pattern above.           |
| `type`             | string  | Fixed to `"symptom"` in v2 — events/measurements ship later. |

## Don'ts

- **Don't infer severity.** If the user didn't quantify, leave it blank
  rather than guessing "probably a 5".
- **Don't bulk-write history.** This tool appends one entry per call.
  If the user asks to backfill a week, walk them through it day-by-day
  and confirm each.
- **Don't surface the entry id to the user as if it were medically
  meaningful.** It's a database row identifier, nothing more.

## After writing

Close the loop with a short confirmation that quotes the disclaimer
(see `disclaimers.md`). Example:

> Saved — "Headache, severity 4, left temple" with today's timestamp.
> This is observational health context from your Ono record, not
> medical advice; flag it to your doctor if it keeps recurring.
