# intent

Captures what you want and why, before any design starts. A short interview produces `INTENT.md` in its own feature folder, `.devloop/features/<slug>/`, a standalone brief that another agent can design and plan from.

## Why it exists

Agents that start designing from a vague request fill the gaps with guesses, and those guesses then shape everything after. This skill separates the two jobs. First you settle the **what** and **why**: the goal, the success criteria, what's in and out of scope, and the constraints. Only then does design (the **how**) start, as a separate step, from a brief that makes sense without this conversation.

## When to use it

- At the start of any non-trivial piece of work, of any kind (code, infrastructure, documents, a process).
- When you have an idea but haven't pinned down what "done" looks like.
- Before handing work to a design or planning step.

Skip it for a change small enough that the request already says everything.

## How to run it

```
/devloop:intent [what you want to do, in a sentence or two]
```

The description is optional; without it, the interview starts by asking what you want to do and why. Claude can also run it on its own when you ask to capture what you want, and `discover` runs it once you confirm the size of the work.

## What it does

1. **Interview, in short rounds** run by the `alignment` skill: at most three numbered questions per round, so a round fits on one screen. Each question comes with a recommended answer, so you can reply "yes to all except 2". It covers:
   - goal and why
   - what happens if nobody does it, only when the why leaves that unclear
   - who it affects
   - checkable success criteria
   - scope in and out
   - constraints
   - open questions

   It asks about outcomes only. If you volunteer a design choice, it's recorded as already decided and not debated.
2. **Draft** the brief from `templates/INTENT-TEMPLATE.md`, and pick the feature's slug from its title (`# Intent: devloop CLI scaffold` gives `devloop-cli-scaffold`). If `.devloop/features/<slug>/` already exists, it shows you what's there and you choose: write there, or use another slug.
3. **Review** the draft. A fresh subagent that never saw the interview runs `intent-review`, for up to two rounds. Claude fixes a finding itself when the fix leaves the intent as it is, such as rewording a line, and lists each such fix (old and new line). It asks you only when a fix would change the goal, why, who, a success criterion or the scope, or needs a fact only you have. You can accept its suggestion, rewrite it, or rule keep.
4. **Write** `INTENT.md` once you confirm.
5. **Finish**: gives the path of `INTENT.md` and any findings still open, then stops. It doesn't start design or building.

## What it produces

- `.devloop/features/<slug>/INTENT.md` at the repo root, or a directory you name, with its review files in that folder's `reviews/`. `/devloop:spec` later writes `SPEC.md` into the same folder. Its sections are Goal, Why, Who, Success criteria, Scope, Constraints, Decisions already made, and Open questions.

## What it doesn't do

- Design, choose tools or architecture, or plan the work.
- Add anything you didn't accept. Suggested answers you declined never reach the file.

## Files

- `SKILL.md`: the interview topics, the rules for suggestions, the review loop and what it reports when it finishes.
- `templates/INTENT-TEMPLATE.md`: the template the brief is drafted from.
- `agents/openai.yaml`: display name, short description, and a policy that stops other agent hosts invoking it implicitly.

## Requirements and dependencies

- **`alignment`**: runs the interview rounds.
- **`intent-review`**: the reviewer it runs on the draft. You can also run it yourself on an existing `INTENT.md`.
## Tests

Evals in `evals/intent/` (plugin root): `vague-request-first-round` (a vague request gets a first round of one to three outcome questions, each with a suggested answer, and nothing is written) and `complete-brief-reaches-review` (with every topic answered up front, it drafts the brief, runs `intent-review` in a fresh subagent, and asks you to rule or confirm before writing `INTENT.md`). From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/intent --runs 1 --scaffold --no-publish --allow-tools Write
```
