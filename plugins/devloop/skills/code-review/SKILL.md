---
name: code-review
description: "Review changes along four axes, Spec, Standards, Simplicity and Security, each in its own parallel sub-agent, reported side by side. Reviews either the changes since a fixed point (commit, branch, tag, or merge-base) or the uncommitted work in the working tree. Use when the user wants to review a branch, a PR, work-in-progress changes, asks to \"review since X\", or when a ticket's work needs a second opinion before it is committed."
---

Four-axis review of a change:

- **Spec**: does the code faithfully implement the originating ticket / issue / spec?
- **Standards**: does the code conform to this repo's documented coding standards?
- **Simplicity**: is this the simplest code that does what the spec asks?
- **Security**: does the change open a way to misuse the system?

Each axis runs as a **parallel sub-agent** so they don't pollute each other's context, then this skill aggregates their findings. Start every sub-agent with a fresh context window.

The issue tracker should have been provided to you. If not, tell the user to run `/devloop:init`.

## Process

### 1. Pin the change

Two kinds of change can be reviewed:

- **Since a fixed point**: whatever the user named (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.); if they named nothing and there is no uncommitted work, ask. The diff is `git diff <fixed-point>...HEAD` (three-dot, so the comparison is against the merge-base), and the commits are `git log <fixed-point>..HEAD --oneline`. Confirm the fixed point resolves (`git rev-parse <fixed-point>`).
- **Working tree**: uncommitted work, typically a ticket's work before its commit. The diff is `git diff HEAD`, plus every untracked file from `git ls-files --others --exclude-standard`, which reviewers read whole because `git diff` doesn't show them.

Confirm the change is non-empty before going further. A bad ref or empty change should fail here, not inside four parallel sub-agents.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. The ticket being built, when the review is a ticket's pre-commit second opinion.
2. Issue references in the commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.), fetched via the workflow in the tracker doc.
3. A path the user passed as an argument.
4. A spec or ticket file under `docs/`, `specs/`, or `.devloop/tracker/` matching the branch name or feature.
5. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent skips and reports "no spec available".

If the tickets carry a `## Build record` with rejected review findings, collect them: each axis's sub-agent gets the rejections that fall on its axis and judges whether each stated reason holds.

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list. If the repo documents nothing, the **Standards** sub-agent skips and reports "no documented standards".

### 4. Spawn the sub-agents in parallel

Issue all four sub-agent calls together, in the foreground, and aggregate the reports they return. Every prompt includes the diff command (and commit list, or the untracked files for a working-tree review), plus the rejected findings for its axis from step 2, with: "For each rejected finding, say whether its reason holds, and why." Every finding quotes the hunk it is about.

**Spec sub-agent**: the path or fetched contents of the spec. Brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

**Standards sub-agent**: the standards-source files from step 3. Brief: "Report, per file/hunk where relevant, every place the diff violates a documented standard: cite the standard (file + the rule). Skip anything tooling enforces. Under 400 words."

**Simplicity sub-agent**: the spec, plus the smell baseline below pasted in full (the sub-agent has no other access to it). Brief: "Report where the diff is more complex than the spec requires: code, abstraction, configuration or indirection the spec doesn't need, and any baseline smell you spot: name it and quote the hunk. Every finding here is a judgement call; a documented repo standard overrides the baseline. Under 400 words."

**Security sub-agent**: the spec. Brief: "Report every way the change lets input, a caller or the environment make the system do something it shouldn't: injection (shell, SQL, HTML, path), missing escaping or validation at a trust boundary, secrets in code or logs, weakened authentication or authorisation, unsafe file or permission handling, risky new dependencies. For each finding, give the concrete path: what input, through which hunk, to what effect. A finding without a concrete path is not a finding. Under 400 words."

If an axis has nothing to review (no spec, no documented standards), skip its sub-agent and note it in the final report.

#### Smell baseline

A fixed set of Fowler code smells (_Refactoring_, ch.3) that the **Simplicity** axis applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 5. Aggregate

Present the reports under `## Spec`, `## Standards`, `## Simplicity` and `## Security` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the axes are deliberately separate (see _Why separate axes_).

End with a one-line summary: total findings per axis, and the worst issue _within each axis_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

## Why separate axes

A change can pass one axis and fail another:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks the project's conventions → **Spec pass, Standards fail.**
- Code that is correct and conventional but builds a framework for one call site → **Simplicity fail.**
- Code that is correct, conventional and simple but writes user text into HTML unescaped → **Security fail.**

Reporting them separately stops one axis from masking another.
