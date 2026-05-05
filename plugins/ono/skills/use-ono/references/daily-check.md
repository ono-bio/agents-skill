# daily-check.md — workflow: short daily summary

Use this reference when the user asks something open-ended about
their current state:

- "How am I doing?"
- "Anything I should pay attention to today?"
- "Quick health check."

The goal is a tight 3–5 line summary, not a deep dive. If the user
wants depth they'll ask follow-ups.

## Required scope

Any read scope. This workflow leans on `get_context`, which checks
each scope individually and returns whatever the token is allowed
to see.

## Steps

### 1. Single tool call

```
tools/call get_context { budget: 1500 }
```

Use `budget = 1500` (≈375 words of structured JSON). That's enough
for a small bio + a handful of priority markers + recent log + the
next planner item, while staying fast.

If the token has only one read scope, `get_context` will return just
that slice. Acknowledge the gap in your summary so the user knows
why something they expected is missing.

### 2. Walk the response and pick the lead

Pick **one** lead — the most useful single statement you can make
about the user today, in priority order:

1. Any marker with `signal = critical_high|critical_low` — surface that.
2. A marker trending toward the boundary in the last 3 points.
3. A symptom logged in the last 48 hours.
4. An upcoming visit / screening in the next 14 days.
5. Otherwise: a one-sentence baseline ("nothing critical to flag").

Then add 2–3 supporting bullets, max.

### 3. Write the summary

```
[Lead sentence — single most useful observation]

- [Supporting bullet 1]
- [Supporting bullet 2]
- [Supporting bullet 3 — optional]

[Disclaimer line — verbatim from the disclaimer reference]
```

Do **not** include a long marker dump. If the user asks "what about
my lipids", run `get_metrics { category: 'lipids' }` to go deeper.

## Example — short

User: *"How am I doing?"*

Agent (after one `get_context` call):

```
Your liver enzymes are still trending up — ALT is now 52 U/L
(ref 7–55), the highest of your last six readings.

- GGT remains out of range at 64 U/L (ref 9–48), unchanged from
  last month.
- You logged right upper-quadrant discomfort on April 12 — that
  pairs with the trend above.
- You have a hepatology appointment on Thursday; this is good to
  raise there.

This is context from your Ono health record, not medical advice.
Your doctor is the right place to discuss decisions.
```

## When to *not* use this workflow

If the user asks about a specific marker or area ("how's my
cholesterol?", "what was my last A1C?"), skip `get_context` and call
`get_metrics` directly with a `category` filter. Daily-check is for
the open-ended morning-coffee question.
