# connect.md — first-time connection + troubleshooting

Use this reference when:

- The user says "How do I link Ono?" / "I want to connect Ono".
- An MCP call returns `error.code: -32001 (invalid_token)` or
  `-32002 (insufficient_scope)`.
- The user mentions seeing the consent screen and isn't sure what to do.

## Walkthrough — Authorization Code + PKCE flow

This is the path for desktop and mobile agents that can open a browser.

1. Confirm the MCP endpoint with the user. It is **`https://ono.bio/mcp`**.
2. The agent should advertise its OAuth needs. Most MCP-compatible
   clients pop the consent screen automatically once the bearer token
   is missing or 401s. If yours doesn't, the manual URL is
   `https://ono.bio/oauth/authorize?response_type=code&client_id=…&redirect_uri=…&scope=bio.read+metrics.read+log.read+schedule.read&code_challenge=…&code_challenge_method=S256`.
3. The user picks scopes on the consent screen:
   - **`bio.read`** — demographics, conditions, medications, goals.
   - **`metrics.read`** — lab values, trends, signals.
   - **`genetics.read`** — interpretations only. Greyed out until the
     user grants in-app genetic consent at
     `https://ono.bio/settings/consent`.
   - **`log.read`** — symptom log + visit journal.
   - **`schedule.read`** — planner, upcoming visits, vaccinations.
3. The user picks an access duration (default 90 days; choices are
   1d / 7d / 30d / 90d / no expiry). They can revoke any time at
   `https://ono.bio/settings/agents`.
4. Once approved, the OAuth handshake completes, the agent stores the
   bearer + refresh token, and MCP requests start succeeding.

## Walkthrough — Device flow (RFC 8628)

For headless / cloud agents that can't open a local browser.

1. Agent calls `POST https://ono.bio/api/oauth/device_authorization`
   with `client_id` + space-separated `scope`. Receives
   `{ device_code, user_code, verification_uri, expires_in: 600, interval: 5 }`.
2. Agent shows the user: *"Visit https://ono.bio/device and enter
   `XXXX-XXXX`."* The code is 8 Crockford-base32 characters; ambiguous
   `0/O/1/I/L/U` are excluded.
3. User opens that URL on any device, signs in if needed, enters the
   code, lands on the standard consent screen (same UI as the browser
   flow), and approves.
4. Agent polls `POST https://ono.bio/api/oauth/token` with
   `grant_type=urn:ietf:params:oauth:grant-type:device_code`. Responses
   follow RFC 8628: `authorization_pending` → `slow_down` if you poll
   too fast → `expired_token` after 10 minutes → finally an access +
   refresh token pair.

## Common errors

| Symptom                                | Likely cause                                  | Fix                                                                |
| -------------------------------------- | --------------------------------------------- | ------------------------------------------------------------------ |
| `invalid_token` 401 on every call      | Token revoked or expired                      | Re-authorize. The user can check `https://ono.bio/settings/agents`. |
| `insufficient_scope` on `get_genetics` | Token has `genetics.read` but no in-app consent | Send the user to `https://ono.bio/settings/consent` to grant a category. |
| `insufficient_scope` on a tool         | Scope was deselected on consent screen        | Re-run the OAuth flow and check the missing scope.                 |
| `rate_limited` 429                     | Burst over 120 req/min or 600 req/hour        | Honour the `retry_after_seconds` in the error body and back off.   |
| Device flow polls forever              | User hasn't entered the code                  | Remind the user; codes expire after 10 minutes.                    |
| `slow_down` on device polling          | Polling faster than the agreed interval       | Bump your interval by 5 seconds and retry.                         |

## How to phrase scope explanations to the user

Lead with what the agent will *do* with the scope, not the technical
name. Example:

> Ono is asking which parts of your record I can read. I'll need at
> least **labs & trends** to answer questions about your bloodwork,
> and **symptom log** if you want me to spot patterns across your
> recent entries. **Genetics** is opt-in — only check it if you're
> comfortable with me reading interpretations the lab generated.

Never imply scopes are mandatory. The user can grant any subset and
re-authorize later.
