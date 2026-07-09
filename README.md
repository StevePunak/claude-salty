# claude-salty

A runtime **saltiness dial** for [Claude Code](https://claude.com/claude-code) — lets you crank the casual profanity in Claude's *conversational* replies up, down, or off with a slash command, and keeps that register from quietly drying out over a long session.

> Chat only. It never touches code, commits, PR descriptions, logs, or any other persisted artifact — at any level.

## What you get

- **`/salty high`** — crank it: frequent, *creative* salt. Vivid metaphors for broken code, inventive frustration at flaky infra and vendor APIs.
- **`/salty normal`** (or `/salty on`) — occasional, lands naturally, matches your register. Permission, not a quota.
- **`/salty none`** (or `/salty off`) — clean transcript for demos and screen-shares.
- **`/salty address <term>`** — set how Claude addresses you (`boss`, `chief`, `captain`, your name…). `/salty address none` for no forced term.
- **`/salty`** — report the current level + address.
- **Anti-drift hooks** — a `SessionStart` hook establishes the register from turn 1, and a `UserPromptSubmit` hook re-injects a short reminder every few turns. Without this, the tone reliably decays toward sanitized engineering-blog prose over a long session (worst during recaps, diagnostics, and post-mortems).

## Install

```bash
# add this repo as a plugin marketplace
/plugin marketplace add StevePunak/claude-salty

# then install the plugin
/plugin install salty@claude-salty
```

(Or add it in `~/.claude/settings.json` under `enabledPlugins` / `extraKnownMarketplaces`.)

Nothing else to configure — the skill and hooks are self-contained. Your first `/salty high` creates `~/.claude/.salty` and you're off.

## How it works

- State lives in **`~/.claude/.salty`** (`level=` and `address=`), written by the `/salty` skill.
- The plugin's hooks read that file and inject the tone directive (bundled in the plugin, **not** your `CLAUDE.md`). `level=none` → the hooks stay silent, so demos are clean.
- The re-inject cadence is every **5** turns — change `N=5` at the top of `hooks/salty.sh` to taste.

## Why the re-inject hook exists

A static tone instruction sits far from the model's attention; over a long session a growing pile of technical output out-competes it and the voice regresses to the mean (sterile). Re-injecting on a cadence fights recency-drift with recency. The hook respects your level, so it goes quiet the moment you `/salty none`.

## License

MIT — see [LICENSE](LICENSE).
