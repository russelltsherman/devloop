# code-review

Reviews a change along four separate axes: **Spec**, **Standards**, **Simplicity** and **Security**. Each axis runs in its own parallel subagent, and the four reports are shown side by side. It reviews either the changes since a fixed point (a commit, branch, tag or merge-base) or the uncommitted work in the working tree.

## Why it exists

One reviewer judging everything at once lets a strength on one axis hide a failure on another. Code can follow every standard and still implement the wrong thing, or do exactly what the ticket asked while building a framework for one call site. This skill gives each axis its own fresh-context subagent and never merges or reranks their findings, so one axis can't mask another.

## When to use it

- Reviewing a branch, a PR or work in progress, or "everything since X".
- Getting a second opinion on a ticket's work before it is committed. `implement` does this for every ticket.

Not for cleanups or refactoring on their own. Simplicity findings point at complexity, but the skill only reports; it changes no code.

## How to run it

```
/devloop:code-review [a fixed point: commit, branch, tag, HEAD~5, main] [a spec path]
```

Claude can also run it on its own when you ask for a review, or when a ticket's work needs a second opinion before commit. `implement` calls it twice: on each ticket's working tree before commit, and on the whole stack of ticket branches once every ticket has landed. `tdd` names it as the place refactoring belongs. It expects an issue tracker configured by `/devloop:init`, and tells you to run that if none was provided.

## What it does

1. **Pins the change.** Since a fixed point: `git diff <fixed-point>...HEAD` (three-dot, so against the merge-base) and the commit list. Working tree: `git diff HEAD` plus every untracked file, read whole. A bad ref or an empty change fails here, before any subagent starts.
2. **Finds the spec**, in order: the ticket being built, issue references in commit messages, a path you passed, a matching spec or ticket under `docs/`, `specs/` or `.devloop/tracker/`, then asks you. With no spec, the Spec axis is skipped. It also collects rejected findings from the tickets' `## Build record`, so each axis can judge whether the stated reason for rejecting holds.
3. **Finds the standards**: every file that documents how code should be written, always including `CODING_STANDARDS.md` or `CONTRIBUTING.md` when present. With none, the Standards axis is skipped.
4. **Spawns the four subagents together.** Each gets the diff command, its own brief, a 400-word cap, and the rejected findings for its axis. Every finding quotes the hunk it is about.
5. **Aggregates** the reports under `## Spec`, `## Standards`, `## Simplicity` and `## Security`, then a one-line summary: findings per axis and the worst issue within each axis.

## What it produces

No files. A reply with the four axis reports and the per-axis summary.

## The four axes

- **Spec**: requirements missing or partial, behaviour nobody asked for (scope creep), and requirements implemented wrongly. Each finding quotes the spec line.
- **Standards**: each violation of a documented repo standard, citing the file and the rule. Anything tooling enforces is skipped.
- **Simplicity**: code, abstraction, configuration or indirection the spec doesn't need, plus a fixed baseline of twelve Fowler code smells (_Refactoring_, ch. 3), such as Feature Envy, Speculative Generality and Middle Man. Every finding is a judgement call, and a documented repo standard overrides the baseline.
- **Security**: injection, missing escaping or validation at a trust boundary, secrets in code or logs, weakened authentication or authorisation, unsafe file handling, risky dependencies. A finding needs a concrete path: what input, through which hunk, to what effect.

## What it doesn't do

- Fix anything. It reports; the caller decides.
- Pick one worst issue across axes. That is the reranking the separate axes exist to prevent.

## Rules worth knowing

- **The repo overrides the smell baseline.** When a documented standard endorses something a smell would flag, the smell is suppressed.
- **No concrete path, no security finding.** A general worry without an input and an effect isn't reported.

## Files

- `SKILL.md`: the steps, the four subagent briefs, the smell baseline and why the axes stay separate.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **git.** The diff and commit list come from it.
- **An issue tracker configured by `init`**, for fetching issues referenced in commit messages. Without one, it tells you to run `/devloop:init`.
- **`implement`**: its main caller; it records each round's findings and rejections in the ticket's Build record, which this skill reads back.

## Tests

None yet: there is no `evals/code-review/`.
