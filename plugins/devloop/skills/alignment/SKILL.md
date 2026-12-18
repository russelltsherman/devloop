---
name: alignment
description: Reach a shared understanding with the user on a plan, decision, or idea by interviewing them a round of questions at a time, each with a recommended answer, until no decision is left silently assumed. Use when the user wants to align on something, get on the same page, think a plan through, pressure-test or stress-test their thinking, even if they don't name the skill.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask **at most three questions per round**, so a round fits on one terminal screen and the user can read and answer it without scrolling. When the frontier holds more than three, ask the ones whose answers unblock the most other questions; the rest wait for a later round. Number each question, continuing the numbering across rounds. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<short title, not a question>**
<context and options, as statements>
**Q:** <the question, one sentence>
➡️ <your answer, 12 words at most>. Say yes, or correct it.

---

❓ **Q2** - **<short title, not a question>**
<context and options, as statements>
**Q:** <the question, one sentence>
➡️ <your answer, 12 words at most>. Say yes, or correct it.
```

**One question mark per block, on the `Q:` line.** The title, the context and the recommendation hold none. **The recommendation is 12 words at most**, before "Say yes, or correct it." It is the answer only; any reasoning for it goes in the context above the `Q:` line, as statements. Each question is **one decision**. To check, ask yourself whether the user could say yes to one part of the sentence and no to another ("who runs deploys, and who feels it when one breaks?" could get two different answers). If they could, split it, and ask the second part in a later round. That includes a "with…" clause that adds a second choice ("a platform team, with service teams migrating their own services?"). The title names that one decision, too.

**Context, question and answer are one decision.** The context sets up only the decision the `Q:` line asks. If the context lays out options, the `Q:` line asks which one, and the recommendation picks one. Don't lay out a choice between team models and then ask whether a team exists.

**Have every round checked before you send it.** You wrote the round, so you're the worst reader for spotting a second decision you slipped in. Draft the round, then spawn a subagent with a fresh context, not a fork. Its prompt: read `${CLAUDE_SKILL_DIR}/references/round-check.md` and follow it, then the drafted round, verbatim. Pass nothing else. If it replies `RESULT: FIXED`, send its corrected round instead of yours, and keep its **Deferred** decisions on the frontier for later rounds. If it replies `RESULT: OK`, send yours. The check covers only the question blocks. Anything that goes above them, such as a restatement or a note a calling skill asks for, is yours to write and send unchanged, before the blocks. Don't mention the check to the user.

Word each question so "yes" accepts your recommended answer. When the answer is a fact only the user knows (what prompted this, who is affected), give your best guess and label it as one, so "yes" still settles it: "My guess: a small team runs deploys themselves. Say yes, or correct it." Always give a guess, even for something only the user can know, such as what triggered the request: pick the most common case. A guess names one answer, not two joined by "and" or "plus" ("inconsistent endpoints, plus slow deep pages" is two guesses the user could answer differently): pick the likelier one. A wrong guess costs the user one correction; an open request means "yes" settles nothing. The recommendation answers only the decision on the `Q:` line: it never asks another question, and it doesn't settle extra decisions alongside it. It can add detail that pins down its own answer ("a small platform team of 2–4"), but not a choice about something else ("observability first, then compute, CI alongside" adds a decision about CI). If you have a view on another decision, make it a question for a later round, so "yes" never accepts something the user didn't see asked.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. When a sub-agent reports while a round is still open, don't post its findings as a separate message: that pushes the open questions up the screen. Hold them for the next round. If you have to reply, keep it to one line, such as "Lookup done; Q1–Q3 are still open." The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

**When another skill calls this one**, that skill can narrow it: what the tree covers, which facts you may look up, and what the user's confirmation leads to. Follow its narrowing; everything it doesn't mention, including how questions are presented and the three-question cap, stays as written here.
