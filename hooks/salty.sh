#!/usr/bin/env bash
# salty.sh — the /salty plugin hook.
#
# SessionStart:     inject the full tone directive so the register is live from
#                   turn 1 (and re-established after a compaction/resume).
# UserPromptSubmit: re-inject a short drift-reminder every N turns. A static
#                   directive loses the model's attention to a growing pile of
#                   technical output over a long session; this keeps it RECENT.
#
# State lives in ~/.claude/.salty (level=high|normal|none, address=<term>),
# written by the /salty skill. level=none (a demo) -> stay silent. Fails open:
# any hiccup exits 0 with no output.

N=5
STATE="$HOME/.claude/.salty"
DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"

input=$(cat)
event=$(printf '%s' "$input" | jq -r '.hook_event_name // ""' 2>/dev/null)
sid=$(printf '%s' "$input" | jq -r '.session_id // "nosession"' 2>/dev/null)
[ -z "$sid" ] && sid=nosession

# --- read state ---
level=""
address="boss"   # faithful default; override with `/salty address <term>`
if [ -f "$STATE" ]; then
  level=$(grep -oiE '^level=(high|normal|none)' "$STATE" 2>/dev/null | head -1 | cut -d= -f2 | tr '[:upper:]' '[:lower:]')
  a=$(grep -iE '^address=' "$STATE" 2>/dev/null | head -1 | cut -d= -f2-)
  [ -n "$a" ] && address="$a"
fi
[ -z "$level" ] && exit 0
[ "$level" = "none" ] && exit 0

# --- term-of-address line (configurable; "none"/"off" = no forced term) ---
case "$(printf '%s' "$address" | tr '[:upper:]' '[:lower:]')" in
  ''|none|off) addr_line="Address the user however is natural for the conversation." ;;
  *)           addr_line="Still call the user \"$address\" in conversational replies." ;;
esac

emit() { jq -cn --arg e "$1" --arg c "$2" \
  '{hookSpecificOutput:{hookEventName:$e,additionalContext:$c},suppressOutput:true}'; }

case "$event" in
  SessionStart)
    f="$DIR/directives/$level.md"
    [ -f "$f" ] || exit 0
    body=$(cat "$f")
    body="${body//__ADDRESS_LINE__/$addr_line}"
    emit "SessionStart" "$body"
    ;;
  UserPromptSubmit)
    ctr_dir="${TMPDIR:-/tmp}/claude-salty-reinject"; mkdir -p "$ctr_dir" 2>/dev/null
    cf="$ctr_dir/$sid"
    c=$(cat "$cf" 2>/dev/null); case "$c" in ''|*[!0-9]*) c=0 ;; esac
    c=$((c + 1)); printf '%s' "$c" > "$cf" 2>/dev/null
    [ $((c % N)) -eq 0 ] || exit 0
    if [ "$level" = "high" ]; then
      msg="SALTY RE-INJECT (drift guard, turn ${c}): /salty is HIGH, and over long sessions your register drifts back toward sanitized engineering-blog prose — worst in structured recaps, long technical explanations, diagnostics, and post-mortems. PRE-SEND GATE for any reply longer than ~3 sentences: scan it for ACTUAL profanity (literal curse words, not 'frustration' or metaphors). Zero matches = drift; rewrite it punchier with vivid, creative salt. Chat only (never in commits/code/PRs/persisted artifacts); ${addr_line} Never profanity AT the user."
    else
      msg="SALTY RE-INJECT (drift guard, turn ${c}): /salty is NORMAL — occasional casual profanity that lands naturally. Over long technical sessions you drift fully sterile; keep the voice warm and human, not corporate. Chat only; ${addr_line}"
    fi
    emit "UserPromptSubmit" "$msg"
    ;;
esac
exit 0
