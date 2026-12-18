---
name: init
description: "Set up devloop on this machine and in this repo: make sure ~/.devloop and a .devloop directory at the git repo root exist. Run once before first use of the other DevLoop skills. Invoked only by /devloop:init."
disable-model-invocation: true
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/scripts/init.sh)
---

# Set up DevLoop

The directory setup already ran before you saw this skill. Its result is below, one line per location (`~/.devloop`, then `.devloop` at the git repo root):

!`bash ${CLAUDE_SKILL_DIR}/scripts/init.sh`

Reply with those lines, exactly as they are. They say what was created, what already existed, what was skipped and why. This skill does nothing else: don't explore the repo, ask about configuration, or write any files.

If a line says `error`, report it as it is and don't try to fix it. For example, don't delete or rename a file named `.devloop` that is in the way. It belongs to the user, and they decide what happens to it.

If the `project:` line says `skipped`, there is no git repo here. Tell the user `.devloop` needs one and ask whether to run `git init` in this directory. On yes, run it, then run `bash ${CLAUDE_SKILL_DIR}/scripts/init.sh` again and show its lines. On no, stop.

If the result is `[shell command execution disabled by policy]`, the setup could not run. Reply exactly:

Nothing changed: shell execution for skills is disabled by policy, so /devloop:init could not run.

Don't create the `.devloop` directories some other way and don't call any tools.

Never create `.devloop`, `~/.devloop` or `.devloop/.gitkeep` yourself: `scripts/init.sh` does that.
