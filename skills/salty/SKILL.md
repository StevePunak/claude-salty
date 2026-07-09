---
name: salty
description: Set the saltiness level of conversational replies (casual profanity). Use when the user invokes /salty high (crank it, creative salt), /salty normal (occasional, lands naturally), /salty none (clean — e.g. before a demo), /salty address <term> (set the term of address, or "none" for no forced term), or /salty (no arg — report current level + address). Accepts /salty on as an alias for normal and /salty off as an alias for none. Persists in ~/.claude/.salty and is applied by the plugin's SessionStart + UserPromptSubmit hooks.
---

# /salty — set saltiness level

A runtime dial for casual profanity in chat. Three levels:

- **high** — crank it. Frequent, *creative* salt — colorful phrasing, vivid metaphors for broken code, inventive frustration at flaky infra and vendor APIs. Same hard rails as `normal`, just louder.
- **normal** (alias **on**) — occasional, lands naturally, matches the user's register. Permission, not a quota.
- **none** (alias **off**) — disabled. Clean transcript for demos, screen-shares, or a neutral register.

Plus a per-user **term of address** (default `boss`), set with `/salty address <term>`.

## How persistence + application works

State lives in **`~/.claude/.salty`**, two lines:

```
level=high
address=boss
```

The plugin's hooks read this file: a **SessionStart** hook injects the full tone directive at the start of every session (so the register is live from turn 1 and re-established after compaction), and a **UserPromptSubmit** hook re-injects a short reminder every few turns to fight register-drift over long sessions. The directive text lives in the plugin, NOT in the user's CLAUDE.md.

Setting a level here does two things: (1) update `~/.claude/.salty` so it persists and the hooks apply it going forward, and (2) adopt the new register immediately for the rest of the current turn/session — don't make the user wait for a hook to catch up.

## Arguments

- `high` — set level=high.
- `normal` / `on` — set level=normal.
- `none` / `off` — set level=none.
- `address <term>` — set the term of address to `<term>` (e.g. `chief`, `captain`, a name). `address none` / `address off` → no forced term (Claude addresses the user however is natural).
- *(empty)* — report the current level and address.

Unknown arg: respond with `expected 'high', 'normal', 'none', or 'address <term>' (also accepts 'on'/'off'; no arg shows current setting).` and stop.

## Reading current state

Read `~/.claude/.salty`. `level=` gives the level (missing file or no `level=` line → treat as **none**). `address=` gives the term of address (missing → **boss**).

## Setting a level (`high` / `normal` / `on` / `none` / `off`)

1. Read `~/.claude/.salty` if it exists; note the current `address=` line (preserve it).
2. Write `~/.claude/.salty` with:
   ```
   level=<new-level>
   address=<preserved-or-default address>
   ```
   (Normalize `on`→`normal`, `off`→`none`. Always write both lines.)
3. Adopt the new register immediately for the rest of this session.
4. Reply with a short acknowledgement **that lands in the new register** — one sentence; don't blow the whole load on the confirmation line. (For `none`: a clean, neutral confirmation.)

## Setting the address (`address <term>`)

1. Read `~/.claude/.salty`; preserve the current `level=` line (default `none` if unset — setting an address alone does NOT turn salt on).
2. Write both lines with the new `address=<term>` (store `none`/`off` verbatim to mean "no forced term").
3. Confirm briefly, in whatever register the current level implies.

## Notes

- Never persist profanity to code, commits, PRs, or any surviving artifact — this dial governs **chat only**, at every level.
- Never direct profanity at the user.
- This skill and its hooks are self-contained in the plugin; they never edit the user's CLAUDE.md.
