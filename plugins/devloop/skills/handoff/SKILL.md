---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up, either in this repo (project handoff) or in ~/.devloop for a session in a different project (user handoff, when the arguments start with "user").
argument-hint: "[user] What will the next session be used for?"
disable-model-invocation: true
allowed-tools:
  - Bash(bash ${CLAUDE_SKILL_DIR}/scripts/save.sh *)
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh handoff)
---

Write a handoff document summarising the current conversation so a fresh agent can continue the work.

## Pick the kind of handoff

- If the arguments start with the word `user`, write a **user handoff**. The next session will run in a different project, so the document goes to the user-level `~/.devloop/handoffs/`.
- Otherwise, write a **project handoff**. The next session will run in this repo, so the document goes to `.devloop/handoffs/` at the repo root.

The rest of the arguments (after `user`, when present) describe what the next session will focus on. If there are any, tailor the document to that focus.

## Check the project setup

The devloop setup check for this repo already ran before you saw this skill. Its result:

!`bash ${CLAUDE_PLUGIN_ROOT}/scripts/require-devloop.sh handoff`

- **Project handoff:** go on only if it says `ok <path>`. If it says `missing ...`, `not-a-directory ...` or `no-repo ...`, stop before writing anything: reply with that line exactly as printed, since it already says what is wrong and what to run next. Don't create `.devloop/` or fix anything yourself; `/devloop:init` has to be run by the user.
- **User handoff:** go on whatever it says. The document goes to `~/.devloop/`, not this repo, so the repo's setup doesn't matter, and the save script checks `~/.devloop/` itself.
- If it says `[shell command execution disabled by policy]` or anything else, the check could not run. For a project handoff, stop and tell the user the setup check could not run, quoting what appeared. Don't check for `.devloop/` some other way.

## Write the document

Include a "suggested skills" section, naming which skills the next agent should call the Skill tool for.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

Use Read, Glob and Grep if you need to look at files. Don't create or edit any file yourself: the save script below writes the document and checks where it goes.

**Project handoff:** reference files by their path relative to the repo root. The next agent works in this same repo.

**User handoff:** the next agent reads the document from a different working directory, where a relative path such as `src/retry.ts` would point into the wrong repo, or at nothing. So write every file and directory reference as a full absolute path with the home directory expanded: `/Users/alex/src/app/src/retry.ts`, not `src/retry.ts` and not `~/src/app/src/retry.ts`. This holds everywhere in the document, including step lists, checklists and passing mentions. If this session ran inside a git repo, state that repo's absolute path near the top of the document, so the next agent knows where the work lives.

## Save it

Save the document with one Bash call to the bundled script, passing the kind of handoff (`project` or `user`), a short kebab-case slug for the file name, and the document on stdin:

```
bash ${CLAUDE_SKILL_DIR}/scripts/save.sh user retry-backoff-billing <<'DEVLOOP_HANDOFF_EOF'
# Handoff: ...
DEVLOOP_HANDOFF_EOF
```

Keep the quoted end marker exactly as shown, so nothing in the document is expanded by the shell.

The script never creates `.devloop/` itself (`/devloop:init` owns it) and writes nothing unless every check passes. What it prints decides what you do next:

- `saved <path>`: done. Tell the user which kind of handoff you wrote and that path. Any `expanded:` lines list relative paths the script turned into absolute ones for you.
- `refused: ...` (user handoff only): some file references in backticks are still relative, listed by line. Rewrite each listed one as a full absolute path (or, if it is not a file at all, take it out of backticks) and run the script again with the corrected document.
- `error: ...`: nothing was written. Tell the user the error as printed, including its next step (for example, to run `/devloop:init` and then the handoff again). Don't try to save the document another way.
