# upload-file.md — upload a lab/imaging file on the user's behalf

Use this reference when the user attaches a PDF or image of a lab
result, screening, or genetic export and asks you to send it to Ono —
"Add this to Ono", "Process this lab", "Save this PDF to my record".

The tool is `upload_file` and it requires the **`uploads.write`** scope.
The same scope grants `get_upload_status`, the read-shaped polling tool
described at the bottom of this file.

## Pattern — dry-run **then** real upload

Uploads are the highest-blast-radius write Ono exposes — they enter the
same parsing pipeline as web uploads, count against the user's plan
quota, and trigger downstream processing jobs. Always dry-run first.

1. **Confirm intent.** "I'm about to upload `panel-2026-04.pdf` (212 KB,
   PDF). Ono will run its parser on it and add the extracted markers to
   your dashboard. OK to proceed?"
2. **Dry-run.** Call `upload_file` with `dry_run: true`. The response
   includes `would_create` with the *detected* `detected_type` (e.g.
   `lab` or `genetic`) — Ono classifies based on filename, not on the
   `source_hint` you pass. Surface that back to the user so they know
   how the file will be filed.
3. **Handle plan-limit.** If `dry_run` returns
   `error.code: -32602` with `plan_limit` in `error.data.errors`, tell
   the user they're past their free-plan quota and link them to
   `https://ono.bio/settings/billing`. Do **not** retry without
   `dry_run`.
4. **Real upload.** Drop `dry_run`. The response is
   `{ upload_id, detected_type, status: "processing", status_url }`.
5. **Poll `get_upload_status`.** Parsing takes seconds to ~a minute. See
   "Polling" below.

## Schema cheat-sheet — `upload_file`

| Field            | Type    | Notes                                                            |
| ---------------- | ------- | ---------------------------------------------------------------- |
| `filename`       | string  | **Required.** Original filename — drives type detection.         |
| `content_base64` | string  | **Required.** Base64-encoded bytes. ≤ 20 MB after decoding.      |
| `mime_type`      | string  | **Required.** Declared mime — must be PDF, JPEG, PNG, or text/csv family. |
| `source_hint`    | string  | Advisory only. `lab` / `genetic` / `screening` / `other`. The detected type wins. |
| `dry_run`        | boolean | Validate mime, size, plan, duplicate; persist nothing.           |

### Plan gates

| Detected type | Free plan | Pro plan |
| ------------- | --------- | -------- |
| `lab`         | 1 lifetime | unlimited |
| `genetic`     | 1 lifetime | unlimited |
| `screening`   | unlimited  | unlimited |

A free user past their lab quota will see `plan_limit` in the error
even if they pass `source_hint: other` to try to dodge the limit —
classification is server-side and can't be overridden.

## Polling — `get_upload_status`

After a successful `upload_file`, call `get_upload_status` with the
returned `upload_id`. Same scope (`uploads.write`).

| Response field        | Meaning                                          |
| --------------------- | ------------------------------------------------ |
| `found`               | `false` if the id isn't owned by this user.      |
| `status`              | `processing` / `completed` / `failed`.           |
| `parsed_at`           | ISO timestamp once parsing finishes.             |
| `failure_message`     | Set on `failed` — surface verbatim to the user.  |
| `biomarker_count`     | How many markers were extracted (0 for genetic). |

Poll every 3–5 seconds for up to ~60 seconds. If still `processing`
after that, tell the user "still parsing — I'll let you know when it's
done" and stop polling; don't loop indefinitely.

## Don'ts

- **Don't auto-upload without confirmation.** Even if the user
  attached the file in the same turn, restate what you're about to do
  and wait for "yes".
- **Don't re-upload duplicates.** A 400 with `duplicate` in
  `error.data.errors` means Ono already has the same file (matched by
  SHA-256). Tell the user; don't retry.
- **Don't transmit `content_base64` anywhere else.** That's the
  user's lab data. Decoded, it lives only in Ono's parsing pipeline.

## After upload

When `status: completed`:

> Uploaded — Ono parsed N markers from `panel-2026-04.pdf`. Want me to
> walk through the new values? This is observational health context
> from your Ono record, not medical advice.
