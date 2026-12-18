---
name: intent
description: Capture what you want and why before any design starts. A short interview writes .devloop/features/<slug>/INTENT.md, a standalone brief (goal, success criteria, scope, constraints, open questions) that another agent can design and plan from. Before the file is written, a subagent reviews the draft with intent-review, for up to two rounds. Works for any kind of project; asks about outcomes, not solutions.
argument-hint: "[what you want to do, in a sentence or two]"
disable-model-invocation: true
---

# Intent: capture what the operator wants

You are running a short interview. Its product is `INTENT.md`: a brief that a **different agent, with none of this conversation**, will read before it designs and plans the work. The brief has to stand alone.

Split the work this way:
- **The operator owns the intent.** Goals, priorities, scope and constraints come from them. You make each answer cheap by proposing one, but nothing goes into the file until they accept it.
- **You own clarity.** Find the gaps, vague words and contradictions, and turn them into concrete questions.

## Stay on what and why, not how

This skill captures **what** the operator wants and **why**. It does not design anything. Choosing an approach is the next agent's job, and doing it here would anchor that agent on choices nobody examined.

- Don't ask design questions (architecture, tools, libraries, file layouts, versions).
- If the operator **volunteers** a how ("it has to be Postgres", "use the existing Makefile"), record it under **Decisions already made**, with their reason if they gave one. Don't argue it and don't expand on it.
- If they start designing in earnest, tell them that's the next step's job, and capture anything they've decided.

## Start

1. **Know where the brief goes.** It is written to `.devloop/features/<slug>/INTENT.md` at the project root (the root of the current git repository, or the current directory outside one), unless the operator names another directory. The slug comes from the brief's title, so it is chosen when drafting (see [Draft INTENT.md](#draft-intentmd)). Until the operator approves it, the brief lives in a **draft file**, `INTENT.draft.md`, in the same folder.
   **Check for a leftover draft.** If any `.devloop/features/*/INTENT.draft.md` exists (or `INTENT.draft.md` in the directory the operator named), an earlier session stopped before approval. List each one with its title and ask: resume it, or start a new brief. To resume, take that draft as the operator's earlier work, skip the interview and go to [Review the draft](#review-the-draft-at-most-two-rounds); its folder's `INTENT-review-*.md` files are this draft's earlier rounds. To start new, leave the old draft where it is unless the operator asks you to remove it.
2. **Take the opening brief.** It is `$ARGUMENTS`, or whatever the operator has already said. If there is none, ask one open question: *"What do you want to do, and what prompted it?"* Then wait.
3. **Read only what the brief points at.** If it names a repo, file or document that decides what the intent is, read that. Don't survey the codebase to orient yourself: implementation detail isn't intent, and the next agent will explore anyway.
4. **Restate the destination**, so the operator can correct a misreading before it spreads. Write it as one line of exactly two sentences, starting `**My reading:**`, and send it above the first round's questions. Nothing else goes between it and the round.

## Interview in short rounds

This is a brief, not a requirements spec. There is no target number of questions: a small tool may need a handful, and a large product with several groups of people, sub-products or hard constraints may need many more.

**Stop when the brief is complete**, not when a count is reached: every topic below has an accepted answer or is explicitly left open, and no contradiction is unresolved. Stopping early leaves the next agent a thin brief; that is the failure this skill exists to prevent.

**Watch for drift instead of counting.** If your questions start asking how something should work rather than what is wanted and why, the interview has drifted into design. Drop that line of questioning, record what the operator has already decided, and leave the rest to the next agent.

**Run the rounds with the alignment skill.** Before the first round, call the Skill tool for "devloop:alignment". It governs how questions are presented: the round format, at most three numbered questions per round, a recommended answer under each that "yes" accepts (so the operator can reply "yes to all except 3"), and waiting for the operator's answers. This skill narrows it in four ways:

- **The tree is the topics below, not a design.** Every question is about what the operator wants or why; the "Stay on what and why" rules above override alignment's design tree. Give the reason for each recommended answer in that question's context, as a statement, as alignment's format requires. Nothing goes under the recommendation.
- **Look up only facts the operator would otherwise be asked**, such as whether a deploy script already exists. Never explore how to build it.
- **Shared understanding means the brief is ready to draft.** When the operator confirms it, go to **Draft INTENT.md**. That confirmation isn't a separate step.
- **alignment runs the interview only.** Once you draft, it no longer applies. Review findings follow **Review the draft**: keep the draft file up to date, put to the operator only the findings that step sends to them, and add no questions of your own.

Cover these topics. Goal and Why come first, because the rest depend on them. Skip any the brief already answers:

1. **Goal**: the outcome in one or two sentences. What exists or is true when this is done?
2. **Why**: the problem or motivation behind it.
3. **Stakes** (only when needed): what happens if nobody does this? Ask it only when the Why answer leaves unclear what's at risk or how urgent it is, and then as its own question, not folded into Why. Often Why already implies it; then don't ask. Its answer goes in the brief's Why section.
4. **Who**: who uses it, runs it, or is affected. Just the operator is a valid answer.
5. **Success criteria**: how the operator will know it worked. Push for things that can be observed or checked. "Fast" is not a criterion; "the nightly report finishes before 06:00" is.
6. **Scope**: what is in, and just as important, what is explicitly **out**. Out-of-scope items stop the next agent from gold-plating.
7. **Constraints**: hard limits the operator imposes or lives under, such as deadline, budget, compliance, conditions it must work under (offline, air-gapped, data kept in one region), and things that must not change. A tool, library, platform or approach they must or can't use is a how, not a constraint, and that includes where it runs ("on our existing AWS account", "in the shared cluster"): record it under **Decisions already made**, with their reason, so intent-review doesn't flag it as a design leak.
8. **Open questions**: what the operator doesn't know yet, or wants the next agent to work out.

Rules of the round:
- **Suggestions are proposals, not facts.** A suggested answer the operator didn't accept never goes into the file. Don't invent requirements to make the brief look complete. A short, true brief is better than a long, guessed one.
- **Sharpen vague answers with a scenario.** For example: "if it's down for a day, who notices, and what do they do?"
- **Challenge contradictions.** If an answer conflicts with something already said, quote both and ask which one wins. Don't quietly reconcile them.
- **Notice when it's really several things.** If the brief has independent goals that could be done separately, say so. Ask whether to capture one intent, or one with the others listed under Open questions.

## Draft INTENT.md

When every topic has an accepted answer, or the operator has explicitly left it open, and the operator has confirmed the shared understanding, draft the brief. Follow the structure and writing rules in `${CLAUDE_SKILL_DIR}/templates/INTENT-TEMPLATE.md`, and read that file before drafting. The draft goes to the draft file, never straight to `INTENT.md`, and is not pasted into the conversation: the operator reads it in the file.

**Choose the slug.** The feature's slug is the kebab-case of the title after `Intent: `: lowercase, every run of characters other than letters and digits replaced by one hyphen, no leading or trailing hyphen. `# Intent: devloop CLI scaffold` gives `devloop-cli-scaffold`. The brief's **target** is `.devloop/features/<slug>/INTENT.md`, its **draft file** is `.devloop/features/<slug>/INTENT.draft.md`, and its review files go in that folder's `reviews/`.

If `.devloop/features/<slug>/` already exists, tell the operator what is in it, summarizing any `INTENT.md` there in two or three lines, and ask: write this brief there (replacing the existing `INTENT.md`, if any), or use another slug (suggest one). If they choose to write there and `reviews/` already holds `INTENT-review-*.md` files, say that intent-review will count those as this draft's earlier rounds, so fewer automated rounds are left and an old `keep` can exempt a line that appears in both briefs, and ask whether to move them aside first. Wait for the answers before writing the draft file.

**Write the draft file**, creating the folders if needed, and tell the operator in one line that you wrote the draft and its path. Then review it.

## Review the draft (at most two rounds)

You wrote the draft with the whole interview in your head, so you can't see the lines that only make sense because of it. A subagent with none of this conversation reads the draft the way the next agent will. Run the review before the operator approves the draft, so the draft they approve is the reviewed one.

Each round:

1. **Spawn a subagent** with a fresh context, not a fork, because the point is that it hasn't seen the interview. Its prompt:
   - read `${CLAUDE_SKILL_DIR}/../intent-review/SKILL.md` and follow it;
   - the target is `<the brief's target path>`; the brief isn't there yet: review the draft file at `<the draft file's path>` as if it were the target;
   - the intent skill is invoking it, not the operator;
   - reply with the review file's path, the result line, and each finding (ID, check, quoted line, recommended action).

   Pass only those instructions. Don't add a summary of the interview: that would put back the context the review is meant to be without.
2. **Sort each finding** by whether fixing it changes what the brief says the operator wants:
   - **Fix it yourself** when the fix leaves the intent as it is: rewording a line, moving a how into **Decisions already made** when the operator stated it, or removing a detail that another line already records. The reviewer writes no wording, so writing the replacement is your job.
   - **Ask the operator** when the fix would change the Goal, Why, Who, a success criterion or what is in or out of scope, or when it needs a fact only the operator has (C4, a how they may not have decided, or "ask the operator"). Show the finding's ID, check, quoted line and recommended action, and either suggest a replacement worded so "yes" accepts it, or ask the reviewer's question as written. The operator can accept the suggestion, rewrite it, or rule **keep**: the line stays as it is, and later rounds exempt it.

   If you can't tell which kind a finding is, ask. Change only lines that have findings, unless the operator asks for more. Make every change in the draft file. When you fixed findings yourself, list each one in your next message (its ID, the old line and the new line), so the operator sees what changed without having to rule on it.
3. **Record the outcome** in the review file. On each finding's `Operator:` line, write `fixed` for a fix you made yourself or the operator accepted, `keep`, or the operator's own words. The reviewer reads these lines next round, and a `keep` only exempts a line if it is written there. Only the operator can rule `keep`: never write it for a finding you didn't put to them.
4. **Decide whether to go again:**
   - Round result PASS, or every finding kept: the review is done.
   - Any line changed in your first round: run a second round on the revised draft.
   - After your second round: stop reviewing, even if findings are open. Show any that are left, and the operator decides whether the brief is written with them as they are.

   The operator can still run `/devloop:intent-review` on the written file whenever they like; a review they ask for directly has no round cap.

## Write INTENT.md

When the review is done, ask the operator once to approve the draft, worded so that "yes" writes the brief. In the same message, say that the draft file is up to date and give its path, the review result, and any fixes you made yourself since your last message. Don't paste the draft. Don't ask separately for corrections.

If the operator asks for changes anyway, make only those in the draft file, list the changed lines, and ask again. Tell them those lines weren't reviewed, and that they can run `/devloop:intent-review` on the written file.

Only after this approval, move the draft file to its target, `INTENT.md` in the same folder, replacing any `INTENT.md` the operator agreed to replace when you chose the slug. No draft file is left behind.

## Finish

- Give the path of the file you wrote and the paths of the review files, with any findings still open and any lines changed after the review.
- If the session ends before approval, the draft file stays where it is, and the next `/devloop:intent` offers to resume it.
- Don't start designing or building. This skill ends at the brief.
