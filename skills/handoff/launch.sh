#!/usr/bin/env bash
# Open a new agent session beside the caller in Herdr and send it a handoff file.
# Usage: launch.sh <handoff-file> [agent-kind]
# Exit codes: 0 sent, 2 bad input, 3 not inside Herdr, 4 Herdr step failed.
set -euo pipefail

file=${1:-}
kind=${2:-}

[ "${HERDR_ENV:-}" = 1 ] && [ -n "${HERDR_PANE_ID:-}" ] || { echo "not inside a Herdr pane" >&2; exit 3; }
[ -s "$file" ] || { echo "handoff file missing or empty: $file" >&2; exit 2; }
command -v jq >/dev/null || { echo "jq is required" >&2; exit 2; }

self=$(herdr agent get "$HERDR_PANE_ID") || { echo "could not read the calling pane from Herdr" >&2; exit 4; }
[ -n "$kind" ] || kind=$(jq -r '.result.agent.agent // empty' <<<"$self")
[ -n "$kind" ] || { echo "could not detect the agent kind; pass one (claude, copilot, codex, ...)" >&2; exit 2; }
cwd=$(jq -r '.result.agent.cwd // empty' <<<"$self")
[ -d "$cwd" ] || cwd=$PWD

# Character cells are about twice as tall as they are wide, so a split is only
# usable when the result keeps roughly 80 columns or 20 rows.
read -r width height < <(herdr pane layout --pane "$HERDR_PANE_ID" |
  jq -r --arg p "$HERDR_PANE_ID" '.result.layout.panes[] | select(.pane_id == $p) | "\(.rect.width) \(.rect.height)"')

if [ "${width:-0}" -ge 160 ]; then
  where="pane to the right"
  pane=$(herdr pane split --current --direction right --cwd "$cwd" --no-focus | jq -r '.result.pane.pane_id')
elif [ "${height:-0}" -ge 40 ]; then
  where="pane below"
  pane=$(herdr pane split --current --direction down --cwd "$cwd" --no-focus | jq -r '.result.pane.pane_id')
else
  where="new tab"
  pane=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$cwd" --label handoff --no-focus | jq -r '.result.root_pane.pane_id')
fi
[ -n "$pane" ] && [ "$pane" != null ] || { echo "Herdr did not return a new pane" >&2; exit 4; }

name="handoff-$(date +%H%M%S)"
if ! herdr agent start "$name" --kind "$kind" --pane "$pane" --timeout 60000 >/dev/null; then
  echo "opened $where ($pane) but $kind did not become ready; it may be waiting on a startup prompt there" >&2
  exit 4
fi

prompt="You are picking up work from an earlier session that ran low on context. The handoff below is everything you know about it; a copy is saved at $file. Start by restating the goal and the next step in two or three sentences, then continue the work.

$(cat "$file")"

if ! herdr agent prompt "$name" "$prompt" --wait --until working --timeout 20000 >/dev/null; then
  echo "started $kind in $where ($pane) but could not confirm it began working; check that pane" >&2
  exit 4
fi

echo "sent handoff to $kind as '$name' in $where ($pane)"
