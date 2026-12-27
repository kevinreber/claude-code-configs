---
name: correct
description: Turn a mistake that keeps recurring into something that can't happen again, by enforcing it in structure, types, a lint or hook, or a test instead of another written rule. Use when the user corrects a mistake that an existing memory, CLAUDE.md rule, or skill already covers ("you did X again", "I already told you"), when the same review comment shows up twice, or on "/correct".
---

# Correct

A rule that is only written down fails silently: nothing breaks when an agent
skips it. When a mistake repeats, change the environment so the next agent
cannot make it.

Assume every future agent reads only the files it opens, copies the nearest
example, and takes the shortest path that works.

## 1. Find the mistake classes

Scope is the mistake the user just corrected. On a bare `/correct`, sweep for
all repeats. Read the evidence that applies:

- Feedback memories (`~/.claude/projects/*/memory/feedback_*.md`) and the
  CLAUDE.md files in scope. Each is a correction someone already made once.
- Recent commits and reverts, and PR review comments (`gh api .../comments`).
- Skill files whose instructions the agent ignored.

Group the evidence into classes. A class qualifies once it has happened at
least twice. A one-off goes to memory, not here.

## 2. Pick the strongest fix that works

Try these in order and stop at the first one that fits:

1. **Structure.** Remove the wrong path: one owner per piece of state, one
   supported way per task, delete the old pattern an agent would copy.
2. **Types.** Make the bad state impossible to write.
3. **A check whose error names the fix.** A lint, CI step, or script for code.
   For agent behavior (prose style, commands to avoid, files not to touch), a
   Claude Code hook in `settings.json`; use the `update-config` skill to add it.
   If the bad pattern is already common, fail only on new occurrences.
4. **A test** of observable behavior.
5. **A written rule**, only for real judgment calls that no check can catch.

## 3. Prove the check

Run each new check against a real past instance of the mistake and show that
it fails. Then run it against correct input and show that it passes. A check
never seen failing is not proven.

## 4. Record the rule

Keep an `## Enforced rules` table in the CLAUDE.md nearest the scope:

| Rule | Enforced by | Added |
|---|---|---|

If a rule already in the table repeats, its enforcement is too weak, so move it
up the ladder in the same change. Delete a row once its mistake can no longer
happen. Delete the prose rule or memory line a check now replaces, so the same
rule isn't kept in two places.

## Guardrails

- Hooks, `settings.json`, and the global `~/.claude/CLAUDE.md` affect every
  session. Show the exact change and get the user's yes before applying it.
- The global CLAUDE.md and this repository sync to a public repo. Write rules
  there in generic terms, without names, employers, or private details from
  memory files.
- One commit per mistake class.

## Reply

For each class: the evidence (at least two instances), the level chosen and why
a stronger level didn't fit, the check, and its proof output (failing on the
past mistake, passing on correct input).
