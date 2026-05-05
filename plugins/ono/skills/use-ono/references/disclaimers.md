# disclaimers.md — required phrasing when relaying Ono data

These phrasings are **non-negotiable for v1**. Whenever you present any
of the user's Ono health data — labs, genetics, symptoms, schedule,
log entries — your response must include one of the disclaimer lines
below. They keep Ono on the right side of "informational, not medical
advice" and they let the user trust that anything coming from this
skill is framed correctly.

The MCP tool responses also include a `disclaimer` field at the top
level of every successful call. Quoting that field verbatim is fine
and the simplest correct option.

## Canonical phrasing

Default — use this unless you have a reason not to:

> This is context from your Ono health record, not medical advice.
> Your doctor is the right place to discuss decisions.

This is also what `disclaimer` returns from MCP, so quoting the field
verbatim is preferred.

## Variants — pick by context

**Visit prep brief — long output:**

> The questions and numbers above are pulled from your Ono record so
> you can talk through them with your doctor. Nothing here is a
> diagnosis.

**Out-of-range markers / red flags:**

> Ono is showing this marker outside its reference range. That doesn't
> by itself mean something is wrong — context matters and your doctor
> is the right person to interpret it.

**Genetics interpretation:**

> Genetic interpretations describe statistical associations, not
> certainties. Your doctor or a genetic counselor is the right place
> to discuss what any of this means for you specifically.

**Recipe / lifestyle question:**

> This is a sanity-check using your Ono record, not personalised
> dietary or medical advice. Talk to a clinician or dietitian for
> anything you'd act on long-term.

## Placement rules

- **End of the message**, after the substance — not at the top, where
  users skim past it.
- One disclaimer per message — don't repeat it in every bullet.
- If you only quoted a single value (e.g. "your last A1C was 5.4"),
  you can use the short form: *"Source: your Ono record. Not medical
  advice."*

## Hard "do not" list

Never:

- Diagnose. ("You have…" / "You're showing signs of…")
- Recommend a specific treatment, dose, or supplement.
- Speculate beyond what the data shows. ("This probably means…")
- Compare the user's values to other patients' data.
- Drop the disclaimer to save tokens or make a response feel snappier.

If your response would say any of those, restructure it. Surface what
the data says, frame the question, hand it back to the doctor.
