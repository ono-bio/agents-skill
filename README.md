# Ono Skill — Agents Skill bundle for Ono Health

A portable Agent Skills bundle that teaches MCP-compatible agents (Claude
Desktop, Claude mobile, ChatGPT, Perplexity, Cursor, Codex, custom MCP
clients) **how** to use Ono's [MCP server](https://ono.bio/agents) — when
to call which tool, how to combine them for visit prep and daily check-ins,
and what disclaimers to attach to anything that quotes your health data
back to you.

The skill itself does not move data. Your agent still authenticates via
OAuth 2.1 against `https://ono.bio` and reads from the MCP server scoped
to whatever you grant on the consent screen. This bundle just makes the
agent better at using the tools that authentication unlocks.

> **Privacy:** the skill never accesses your health data. It only ships
> instructions to your agent. All data flows go agent → Ono MCP, gated by
> the scopes you grant in-app.

---

## Install

You can install three ways. Pick the one that matches your agent.

### 1. Claude Code plugin (recommended for Claude Code users)

```bash
# In your Claude Code session:
/plugin install ono-bio/agents-skill
```

This pulls the `plugins/ono/` directory and registers the `use-ono` skill.

### 2. `npx` installer (Claude Desktop, Cursor, Codex CLI, others)

```bash
npx @ono-bio/agents-skill install
```

The installer auto-detects Claude Desktop, Cursor, and Codex CLI in
common locations on macOS and Linux, then copies
`plugins/ono/skills/use-ono/` into the agent's skills directory. It
prints what it did so you can roll it back manually if needed.

### 3. Manual

```bash
git clone https://github.com/ono-bio/agents-skill.git
cp -r agents-skill/plugins/ono/skills/use-ono ~/.<your-agent>/skills/
```

The exact destination depends on your agent — check the agent's docs for
"skills directory" or "agent skills". The skill is a plain directory of
markdown files; if your agent reads `SKILL.md` from a folder, this works.

---

## What's in the bundle

```
plugins/ono/
├── .claude-plugin/plugin.json     # Claude Code plugin manifest
└── skills/use-ono/
    ├── SKILL.md                   # router: intent → reference
    └── references/
        ├── connect.md             # first-time auth + scope picker
        ├── prep-visit.md          # the canonical visit-prep workflow
        ├── daily-check.md         # short daily summary using get_context
        └── disclaimers.md         # required phrasing — non-negotiable
```

`SKILL.md` is a router. It does not do work itself — it tells the agent
which reference file to load for a given intent. References are
self-contained, action-oriented playbooks.

---

## Authorization & scopes

After install, your agent prompts you to authorize Ono. The OAuth 2.1
consent screen lists the scopes the agent is asking for; you can toggle
each one independently. v1 is read-only:

| Scope            | Covers                                            | Sensitivity |
| ---------------- | ------------------------------------------------- | ----------- |
| `bio.read`       | Demographics, conditions, medications, goals      | Medium      |
| `metrics.read`   | Lab results, screening metrics, trends            | Medium      |
| `genetics.read`  | Genetic interpretations (gated by in-app consent) | High        |
| `log.read`       | Symptom and visit-journal entries                 | Medium      |
| `schedule.read`  | Health planner, vaccination + screening schedule  | Low         |

Revoke any time at `https://ono.bio/settings/agents`.

---

## Troubleshooting

- **Agent asks for the MCP URL** → `https://ono.bio/mcp`. The OAuth
  metadata document is at `https://ono.bio/.well-known/oauth-authorization-server`.
- **`genetics.read` is greyed out on the consent screen** → you haven't
  granted in-app genetic consent yet. Open
  `https://ono.bio/settings/consent` first, then re-authorize.
- **Headless / cloud agent without a browser** → use the device flow:
  the agent calls `POST /api/oauth/device_authorization`, shows you a
  short code, and you enter it at `https://ono.bio/device`.
- **Need to see what an agent did** → every tool call lands in the
  audit log at `https://ono.bio/settings/agents/{token}/audit`. Export
  as CSV for full history.

## License

[MIT](./LICENSE).
