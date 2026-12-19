---
name: spec
description: "Turn an intent brief (INTENT.md) or the current conversation into a feature spec written to SPEC.md in its feature folder (.devloop/features/<slug>/, beside the brief), or revise the SPEC.md already there: commitments taken from their sources, gaps put to the user with recommended answers before drafting, the draft reviewed by a subagent with spec-review, findings fixed without asking unless the fix changes a commitment or conflicts with the intent, then reviewed again until a round passes (at most four rounds) and approved by the user."
argument-hint: "[path to an INTENT.md or other source document]"
---

This skill takes a source document (usually an intent brief), the current conversation and the codebase, and produces a spec in a local file. It **synthesizes**: every behaviour the spec commits to comes from a source, or from a ruling the user gave in this session. It asks the user only to rule or confirm:

1. a **gaps round** before drafting, only if some commitments have no source;
2. a **ruling round** after a review round, only if that round's findings (or, in round 1, gaps found while drafting) need the user (step 5);
3. an **approval round**, only once the review has passed or reached its four-round limit (step 6).

The review keeps going until a round passes, so the draft the user approves is the reviewed one: a fix is never the last step before approval, unless the four-round limit is reached, and then step 6 says so. A spec whose gaps can't be settled in the gaps round goes back upstream instead. Review findings whose fix leaves the spec's commitments and the intent brief as they are, you fix yourself without asking.

**Where the spec goes:** the spec's **target** is `SPEC.md` beside the intent brief the user passed, so a feature's brief, spec and reviews share one folder, `.devloop/features/<slug>/`. With no intent brief passed (only the conversation, or another kind of document), the target is `SPEC.md` in a new feature folder, `.devloop/features/<slug>/` at the project root (the root of the current git repository, or the current directory outside one), whose slug comes from the spec's title and is chosen when drafting (step 4).

**The draft file:** until the user approves it, the spec lives in `SPEC.draft.md` in the target's folder, never in the target itself. The user reads and reviews the draft in that file; it is not pasted into the conversation.

## Process

### 1. Explore

If the user passes a reference (an intent brief, another document, a file), read it in full. Follow its links to the decisions it records, such as ADRs. Those are sources for step 2, just as the conversation is. Read `${CLAUDE_SKILL_DIR}/references/commitments.md`: it says what a source must be.

When the reference is an **intent brief** (the `INTENT.md` that the intent skill writes, with Goal, Why, Who, Success criteria, Scope, Constraints, Decisions already made and Open questions):

- Its Decisions already made (`DM-n`), Scope (`IN-n`, `OUT-n`), Constraints (`C-n`) and Success criteria (`SC-n`) are sources. Cite them by ID.
- Each Open question is a gap for step 2, unless it is about what is wanted or why (below).
- If the Goal, Why or Who is missing or left open, or an Open question asks what is wanted or why rather than how it should behave, stop and write nothing: the brief has to settle that, not the spec (see [Next step](#next-step)).

If the target is already known (beside an intent brief) and exists, this run is a **revision** of that spec. Tell the user which spec it is, and ask what to change unless they already said. A revision runs every step below on the existing spec: its commitments keep the sources they cite, step 2 sources only the commitments the change adds or alters, and the draft starts as a copy of the existing spec (step 4). The existing `SPEC.md` stays as it is until step 7 replaces it.

If the target is known and its draft file exists, an earlier session stopped before approval. Tell the user its title and ask: resume it, or start over. To resume, take that draft as the user's earlier work and go to step 5: its folder's spec review files are this draft's earlier rounds, so don't offer to move them aside. To start over, overwrite the draft file when you draft (step 4).

When this feature relies on another feature's behaviour (its messages, its seams, its storage), that feature's spec is a source only once it is written to its `SPEC.md`. If it is not, stop, and say which spec to write first.

Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching. Read the ADRs' status too: a superseded ADR decides nothing.

### 2. Check sources and rule on gaps

Whoever works from this spec will assert exact behaviour, so each piece of it must be decided before drafting. List every **observable commitment** the spec will make, using the categories in `${CLAUDE_SKILL_DIR}/references/commitments.md`. Give each one its **source**, as that file defines it. A commitment with no source is a **gap**. Mark each gap that sets a **contract** other work will quote: a file format, a message other tools parse, an exit-code scheme, a cross-cutting convention.

- **No gaps**: go on.
- **Gaps**: put them all to the user in one round, before drafting. Group them by command or concern, give each a recommended answer, and say which ones set a contract. Word the round so that "yes" accepts every recommendation, and the user can change any one. Each answer the user accepts or gives is a source from then on, cited as the user's ruling.

Stop instead, and write nothing, when the user's answers leave a gap open ("not sure", "let's think about it") or open new ones. There is no second gaps round. Show what is still open and recommend where to settle it (see [Next step](#next-step)).

Done when every commitment has a source.

**Paths and code stay in their source.** spec-review's C3 keeps file paths and code out of the spec. A decision that is a path or code, such as an intent's "Lives in `apps/cli`", stays in its source document: the spec cites it by ID ("Location: decided in the intent brief, DM-2"), and Further Notes names the source document.

### 3. Sketch the seams

Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

### 4. Draft

Read `${CLAUDE_SKILL_DIR}/templates/SPEC-TEMPLATE.md`, then draft the spec from it, under a `# <feature name>` title line. Every rule a ticket will assert is stated exactly in the spec: the message text, the exit status, the precedence. If a value still feels like something to leave open while you draft, it is a gap that step 2 missed. Write your recommended answer into the draft, and put the gap to the user with that answer, marked as a gap, in round 1's ruling round (step 5).

When there is no intent brief, choose the target now. The feature's **slug** is the kebab-case of the title: lowercase, every run of characters other than letters and digits replaced by one hyphen, no leading or trailing hyphen. The target is `.devloop/features/<slug>/SPEC.md`. If that folder already holds a `SPEC.md`, tell the user and ask: revise that spec (a revision, as in step 1), or use another slug (suggest one), and wait for the answer. If it holds a `SPEC.draft.md`, offer to resume it or start over, as in step 1. If it exists with other files, tell the user what is in it and ask: write the spec there, or use another slug (suggest one), and wait for the answer.

For a revision, the draft is a copy of the existing `SPEC.md` with the requested changes made in it. Change only what the revision asks for and what its new or altered commitments require.

**Write the draft file**, creating the folders if needed, and tell the user in one line that you wrote the draft and its path. Nothing is written to the target until step 7.

**When revising, delete the existing spec's review files** right after writing the draft file: the files named in step 5 for this target. They reviewed the old version, so the revision starts its own round history with a fresh four rounds. Tell the user in one line which files you deleted. A resumed revision draft (step 1) skips this: the review files present then are its own earlier rounds.

### 5. Review the draft (until a round passes, at most four rounds)

You drafted with the whole conversation in context, so the spec reads as complete to you. A subagent with none of this conversation reads the draft the way the person working from it will, and checks it against spec-review's closed list. Every change, yours or the user's, is reviewed by the next round, so keep going until a round passes.

**Before the first round of a new spec, check for old review files** (a revision already deleted its old ones in step 4): the spec review files spec-review will read for this target, which are `reviews/SPEC-review-*.md` in the target's feature folder, or, for a target outside a feature folder (beside an intent brief kept elsewhere), `.devloop/reviews/SPEC-<slug>-review-*.md` at the project root, `<slug>` being the kebab-case of the spec's title. spec-review treats any it finds as this draft's history, though they may belong to an earlier spec with the same name. Tell the user and ask whether to move them aside first. If they choose to keep them, that's their call: the files stay and count as previous rounds. Say what that means before going on: round numbers carry over and spec-review refuses an automated round after round 4, so each old file leaves one round fewer (four or more leave none), and an old `keep` can exempt a line that appears verbatim in both specs.

Each round:

1. **Spawn a subagent** with a fresh context, not a fork, because the point is that it hasn't seen the conversation. Its prompt:
   - read `${CLAUDE_SKILL_DIR}/../spec-review/SKILL.md` and follow it;
   - the target is `<the target path>`; the spec isn't there yet: review the draft file at `<the draft file's path>` as if it were the target;
   - the spec skill is invoking it, not the user;
   - reply with the review file's path, the result line, and each finding (ID, check, quoted line, recommended action).

   Pass only those instructions. Don't add a summary of the conversation or of the sources: that would put back the context the review is meant to be without.

   If the subagent reports that the automated review rounds are used up, stop reviewing and go on to step 6: the review did not converge.
2. **Sort each finding** by whether fixing it changes what the spec commits to, or conflicts with the intent:
   - **Fix it yourself** when the fix leaves every commitment and the intent brief as they are. The reviewer writes no wording, so writing the replacement is your job. That covers:
     - C1: adding or reordering a section, using only material the sources already decide;
     - C2: writing in a missing value that a source settles (including the user's rulings in the gaps round), citing the source;
     - C3: deleting a path or code, and where it records a decision, citing that decision by ID instead;
     - C4: correcting one of the two lines when a source settles which one is right, citing it;
     - C5: moving the line to the section the reviewer names;
     - C6: defining the term, or saying what "as discussed" refers to, from a source or the glossary;
     - C7: completing the story from what the spec already says, such as its actor from the brief's Who and its benefit from the Why.
   - **Ask the user** when the fix would:
     - add, drop or change a commitment that no source settles: a C2 value nobody decided, or a C4 conflict no source resolves. Suggest your recommended value and mark it as a gap, so the user knows they are deciding it, not confirming it;
     - conflict with the intent brief: contradict a `DM-n`, `IN-n`, `OUT-n`, `C-n` or `SC-n` entry, or change who the feature is for, its scope or a success criterion;
     - significantly change the spec: add or drop a user story, a command, an error case or a convention, or rewrite more than the lines the finding quotes.

     Show the finding's ID, check, quoted line and recommended action, with a suggested fix worded so that "yes" accepts it. The user can accept it, rewrite it, or rule **keep**: the line stays as it is, and later rounds exempt it.

   If you can't tell which kind a finding is, ask. Change only lines that have findings, unless the user asks for more. Make every change in the draft file. Keep a list of the fixes you made yourself (ID, old line, new line) for step 6.
3. **Put what needs the user to them**, if anything, in one message for the round: the findings to ask about and, in round 1, any gaps found while drafting (step 4), each with its recommended answer. With nothing to ask, don't ask; go straight on.
4. **Record the outcome** in the review file. On each finding's `Operator:` line, write `fixed` for a fix you made yourself or the user accepted, `keep`, or the user's own words. The reviewer reads these lines next round, and a `keep` only exempts a line if it is written there. Only the user can rule `keep`: never write it for a finding you didn't put to them. If the user's answers open new questions, stop as in step 2 and write nothing.
5. **Decide whether to go again:**
   - Round result PASS, or every finding kept: the review is done.
   - Otherwise, a line changed this round: run another round on the revised draft.
   - If that would be round 5, stop instead: the review did not converge within four rounds, and round 4's changes are unreviewed. Say so in step 6.

   spec-review numbers rounds by the review files on disk and refuses an automated round after round 4, so kept old files leave fewer rounds (see above). The user can still run `/devloop:spec-review` on the written spec whenever they like; a review they ask for directly has no round cap.

### 6. Approve

When the review is done, ask the user once to approve the draft, worded so that "yes" writes the spec. Don't paste the draft. In the same message, show:

- that the draft file is up to date, and its path;
- the review result;
- the seams from step 3;
- each fix you made yourself (ID, old line, new line), so the user sees what changed without having to rule on it.

If the review did not converge (step 5 stopped at the limit, or spec-review refused a round), say so plainly before asking, and list the changes made in the last round as unreviewed, with any findings still open and your suggested fix or keep for each. Then "yes" accepts every suggestion and writes the file with those lines unreviewed.

Leave out what the user already approved in advance. If the user asks for changes, make only those, in the draft file, then go back to step 5 for another round on the changed draft, within the same four-round limit, and come back here. If the limit is already reached, show the changed lines, say they weren't reviewed, and ask again; they can run `/devloop:spec-review` on the written file. Record the rulings in the review file before writing.

### 7. Write

Only after the user approves, move the draft file to the target, replacing the existing spec when revising, so no draft file is left behind. Give the user the spec's path and the paths of the review files, with any findings left open and any lines left unreviewed.

## Next step

If the skill stops after writing the draft file and before step 7, the draft file stays, and running this skill again offers to resume it; say so.

Every exit ends by coaching the user on what to do next: one line on why, then any command in its own code block, ready to copy, with real references filled in (the spec's path, the intent's path, the topic in words) rather than placeholders.

- **Written, no findings open**: the spec is the handoff, so the next step works from it in a fresh session. Give its path; no command is needed.
- **Written with findings open or lines unreviewed, or edited later**: it can be reviewed again, with no round cap:
  ```
  /devloop:spec-review <the spec's path>
  ```
- **Stopped because the intent brief leaves what or why open**: that belongs in the brief. Re-running intent replaces the brief with a fresh interview, so the user may prefer to edit `INTENT.md` by hand and run `/devloop:intent-review` on it. Either way, then:
  ```
  /devloop:spec <the intent's path>
  ```
- **Stopped because gaps are still open after the gaps round or a ruling round**: settle them, then run this skill again. Name the gaps in the command. Run alignment in this same session, so the answers are in context when `/devloop:spec` runs again. alignment records nothing itself: its answers live only in this session's transcript. If they must outlive the session, add them to the intent brief's Decisions already made.
  ```
  /devloop:alignment <the open gaps, in a few words>
  ```
  then
  ```
  /devloop:spec <the intent's path, if there is one>
  ```
- **Waiting on another feature's spec**: write that one first, then this one.
  ```
  /devloop:spec <the other feature's source document>
  ```
