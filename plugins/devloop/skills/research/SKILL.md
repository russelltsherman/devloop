---
name: research
description: Investigate a question against high-trust primary sources and save cited findings as notes in the repo. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
allowed-tools:
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh research)
  - Bash(bash ${CLAUDE_SKILL_DIR}/scripts/save.sh *)
---

## Before starting

The devloop setup check already ran before you saw this skill. Its result:

!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh research`

- `ok <path>`: the repo is set up. `<path>` is its `.devloop/` directory; save the research under it, as below.
- `missing ...`, `not-a-directory ...` or `no-repo ...`: stop. Don't research, and don't create `.devloop/` or fix anything yourself. Reply with the line exactly as printed: it already says what is wrong and what the user should run next. `/devloop:init` has to be run by the user, so telling them is the only way forward.
- `[shell command execution disabled by policy]`, or anything else: the check could not run, so it is unknown whether the repo is set up. Stop and tell the user that the devloop setup check could not run, quoting what appeared above. Don't check for `.devloop/` some other way.

## Research

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings as one Markdown note, citing each claim's source.
3. Save the note with one Bash call to the save script, passing the topic as a lowercase hyphenated slug and the note on stdin. The agent starts with none of this context, so pass it this command exactly, with the script's absolute path:

   ```
   bash ${CLAUDE_SKILL_DIR}/scripts/save.sh <topic-slug> <<'DEVLOOP_RESEARCH_EOF'
   # ...the note...
   DEVLOOP_RESEARCH_EOF
   ```

   Keep the quoted end marker exactly as shown, so nothing in the note is expanded by the shell. The script decides where the note goes (`.devloop/research/<topic-slug>.md` in the repo, a distinct name when that one is taken) and creates nothing else, so the agent writes no file itself. It prints one line, and the agent reports it as printed:
   - `saved <path>`: done; the path is the note.
   - `error: ...`: nothing was written; report the error, including its next step. Save the note no other way.

When the agent finishes, give the user its result line exactly as printed: the `saved <path>` line, or the `error: ...` line with its next step.
