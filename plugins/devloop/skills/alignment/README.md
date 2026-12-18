# alignment

Interviews you, a few questions at a time, until you and the agent share an understanding of a plan, decision or idea, with nothing left silently assumed.

## Why it exists

An agent that acts on a half-understood request fills the gaps with its own guesses, and you find out which ones were wrong only after the work is done. This skill moves that discovery up front. Every decision that matters is put to you as a question, with the agent's recommended answer, so settling it usually costs you one word.

## When to use it

- You want to think a plan through, or pressure-test it, before acting on it.
- You and the agent need to get on the same page about a change, a design or a decision.
- Another skill needs decisions from you and runs its interview through this one.

Skip it when the request already says everything the work needs.

## How to run it

```
/devloop:alignment [the plan, decision or idea]
```

Claude can also start it on its own when you ask to align on something or stress-test your thinking.

When another skill calls it, that skill can narrow it: what the questions cover, which facts may be looked up, and what your final confirmation leads to. Everything else, including the round format and the three-question cap, stays the same.

## What it does

1. **The decisions are mapped as a tree.** Each decision branches into the ones that depend on it. The questions that can be asked now, without guessing at answers you haven't given, are the **frontier**.
2. **Rounds of at most three questions**, so a round fits on one terminal screen. When more than three could be asked, the ones that unblock the most other questions go first. Each question is one decision, asked in a single sentence on its own `Q:` line; that line holds the block's only question mark. If you could answer part of the sentence yes and part no, it's split, and the second part waits for a later round. Numbering continues across rounds.
3. **Each question carries a recommended answer**, worded so that "yes" accepts it. You can reply "yes to all except 2". When the answer is a fact only you know, such as what prompted the request, the recommendation is a labelled guess you can accept or correct. The context, the question and the recommendation are all about the same decision. The recommendation is a short answer (12 words at most) that settles only the decision asked (it can pin down its own answer, such as a team's size), so a "yes" never accepts something you didn't see asked; the reasoning sits above the question.
4. **Each round is checked before you see it.** A fresh subagent, which didn't write the round, checks every question against the rules in `references/round-check.md` and fixes what fails. Anything it removes is asked in a later round. This adds a few seconds per round.
5. **Facts are looked up, not asked.** If a question depends on something the agent can find itself (files, tools, configuration), it sends a subagent to look while you answer the rest. The findings come in the next round, not as a separate message, so the open questions stay at the bottom of your screen.
6. **It ends when the frontier is empty** and you confirm that you share an understanding. Nothing is acted on before that.

A round looks like this:

```
❓ **Q1** - **Reason for the move**
<context and options>
**Q:** What's driving the move off ECS?
➡️ My guess: … Say yes, or correct it.

---

❓ **Q2** - **Order of the work**
<context and options>
**Q:** Should the migration come first, with the other changes fitted around it?
➡️ Yes. … Say yes, or correct it.
```

## What it produces

A conversation, not a file. The settled decisions are in the transcript only, and are lost with it. A skill that calls this one decides what happens to them. Run on its own, nothing is recorded: to keep decisions past the session, ask for them to be written down before you end it.

## What it doesn't do

- Answer its own questions, or treat a recommendation you didn't accept as settled.
- Ask you for facts it could look up itself.
- Act on the result before you confirm.

## Files

- `SKILL.md`: the decision tree, round format and rules.
- `references/round-check.md`: the rules the checking subagent applies to each round.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

None.

## Tests

Evals in `evals/alignment/` (plugin root). All check that nothing is written.

- `broad-topic-caps-round`: a topic with many open decisions still gets at most three questions, each with a recommendation, then a stop.
- `vague-request-guesses`: a vague request gets one-decision questions, each with a labelled guess you can accept with yes.

From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/alignment --runs 1 --scaffold --no-publish
```
