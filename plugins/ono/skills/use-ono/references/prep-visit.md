# prep-visit.md — workflow: prep the user for a clinical visit

Use this reference when the user asks anything along the lines of:

- "Prep me for Thursday's hepatologist visit."
- "What should I ask my GP next week?"
- "Help me get ready for my cardiology follow-up."

The output is a structured prep brief: questions to ask, things to
mention, documents to bring. It is **not** a diagnostic summary.

## Required scopes

This workflow uses four tools. If any scope is missing, fall back as
described in the "Graceful degradation" section below.

| Tool            | Scope             | Why it matters here                                  |
| --------------- | ----------------- | ---------------------------------------------------- |
| `get_bio`       | `bio.read`        | Reminds you which conditions + meds are on file      |
| `get_metrics`   | `metrics.read`    | Surfaces relevant trends, especially markers tied to the visit specialty |
| `get_log`       | `log.read`        | Recent symptoms and last visit's action items        |
| `get_schedule`  | `schedule.read`   | Confirms the visit context + flags due screenings    |

## Steps

### 1. Confirm visit context

If the user mentioned a specialty (hepatologist, cardiologist,
endocrinologist, GP, etc.) and a date, you have what you need. If
they only said "my visit", call `get_schedule` first with `window =
upcoming_90d` and ask which one.

### 2. Pull the four slices

Run these in parallel where the agent supports it:

- `get_bio` — no params
- `get_metrics` — pass `category` matching the specialty when you can
  (`liver` for hepatology, `lipids` + `cardiovascular` for cardiology,
  `thyroid` for endocrinology, `kidney` for nephrology). Pass
  `since = today - 6 months` to get a meaningful trend window.
  If you're unsure, omit `category` and take the default top-20
  priority markers.
- `get_log` — `types = ['symptom', 'visit']`, `since = today - 90 days`,
  `limit = 30`.
- `get_schedule` — `window = upcoming_90d`.

### 3. Identify what's worth surfacing

Walk through the response and pick:

- **Markers with `signal = critical_high|critical_low|out_of_range`** —
  these belong in "things to mention".
- **Markers trending toward a boundary** (last 3 trend points moving
  toward the reference range edge) — these belong in "questions to
  ask" framed as *"is this worth watching?"*.
- **Symptoms logged > 3 times in the past 30 days** — pattern worth
  raising with the doctor.
- **Action items from the previous visit journal** that aren't
  resolved — bring them up so the loop closes.
- **Due screenings or vaccinations** in `get_schedule` that overlap
  with the upcoming visit's specialty.

### 4. Produce the brief

Use this structure (do not improvise the headings — the user expects
the same shape every time):

```
## Prep for [specialty] visit on [date]

### Questions to ask
- …

### Things to mention
- …

### Numbers to bring up
- [marker]: latest [value] [unit] (ref [low]–[high]). [signal]. Trend
  over last 6 months: …
- …

### Documents to bring
- …

### Open items from your last [specialty] visit
- …
```

End with the disclaimer (see `disclaimers.md`).

## Graceful degradation when scopes are missing

| Missing scope     | Adjust                                                                |
| ----------------- | --------------------------------------------------------------------- |
| `bio.read`        | Skip the conditions/meds context block. Ask the user what's on their list. |
| `metrics.read`    | Build the brief from `get_log` + `get_schedule` only. Tell the user the lab section is empty because they didn't grant `metrics.read`. |
| `log.read`        | Skip "open items from last visit" + "things to mention". Note this gap. |
| `schedule.read`   | Ask the user when the visit is and what specialty.                    |

## Example — short

User: *"Prep me for Thursday's hepatologist visit."*

Agent (after running the four tools):

```
Prep for hepatology visit on Thursday, May 7

Questions to ask
- ALT has been creeping up over the last three months — at what
  point would you want to investigate?
- I started lisinopril 10 mg in January. Could it be affecting
  liver enzymes?

Things to mention
- One episode of right upper-quadrant discomfort logged on April 12,
  rated 3/5, lasted ~2 hours.

Numbers to bring up
- ALT: latest 52 U/L (ref 7–55). Trend over last 6 months: 38 → 41
  → 47 → 52.
- AST: latest 38 U/L (ref 8–48). Stable.
- GGT: latest 64 U/L (ref 9–48). Out of range — flagged in your
  Ono dashboard last month.

Documents to bring
- Most recent comprehensive metabolic panel (April lab report).

Open items from your last hepatology visit
- "Repeat liver panel in 3 months" — that's this Thursday.
- "Discuss alcohol intake screening" — still open.

This is context from your Ono health record, not medical advice. Your
doctor is the right place to discuss decisions.
```

Keep the brief short. If you've crossed roughly 400 words you're
probably listing every marker instead of the relevant ones.
