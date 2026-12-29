---
name: handoff
description: Hand the current work to a fresh agent session. Writes a self-contained handoff file, then, when running inside Herdr, opens a new session of the same agent beside this one and sends it the handoff so it starts working. Use when the context window is nearly full, on "/handoff", "hand this off", "continue this in a new session", or "start a fresh session with this". Optional arguments are an agent kind (claude, copilot, codex, ...) and a focus note.
---

# Handoff

Move the remaining work to a new session without the user copying and pasting
a prompt. The new session sees only what you write, plus its own CLAUDE.md or
instructions and memory, so the handoff must stand on its own.

## Arguments

`/handoff [agent-kind] [focus note]`

- If the first word is an agent kind that Herdr supports (see `herdr agent
  start --help`), the new session uses that agent. Otherwise it uses the same
  agent as this session.
- Any remaining text is a focus note: put it first under "Next step".

## 1. Write the handoff file

Save it to `${XDG_STATE_HOME:-$HOME/.local/state}/handoffs/YYYY-MM-DD-HHMM-<slug>.md`,
creating the folder if needed. Use this outline and keep it under about 150
lines. Write full sentences and absolute paths, and leave out anything the
next session can read from the repo itself.

```markdown
# Handoff: <task in a few words>

## Goal
What the user wants and why, including constraints they stated.

## Decisions made
Choices already settled, with the reason, so the next session does not
reopen them. Note anything the user explicitly rejected.

## Current state
What is done, what is half done, and what has been verified. List files
changed, branches, and commits. State uncommitted work plainly.

## Next step
The single next action, then the rest of the remaining work in order.

## Watch out for
Failed approaches, gotchas, open questions for the user, and commands that
need care.

## Working directory
<absolute path>
```

Do not include secrets, tokens, or the contents of credential files.

## 2. Launch the new session

If `HERDR_ENV` is `1`, run the launcher that sits next to this file:

```bash
bash <this skill's directory>/launch.sh <handoff-file> [agent-kind]
```

It opens a pane to the right when this pane is wide, a pane below when it is
tall, and otherwise a new tab, all without moving the user's focus. It starts
the agent in this session's working directory, sends the handoff, and waits
until the new session starts working.

If Herdr is not available (exit code 3), skip launching and give the user a
short prompt to paste into a new session: "Read <handoff-file> and continue
the work it describes."

On any other failure, report the launcher's message and the handoff path. Do
not retry by splitting more panes, since each attempt leaves a pane behind.

## 3. Report and stop

Tell the user where the new session opened and where the handoff file is.
Then stop working on the task in this session: both sessions share the same
files, so continuing here would collide with the new one. Leave this session
open so the user can compare the two before closing it.
