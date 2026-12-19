---
name: tickets
description: Break a plan, spec, or the current conversation into tracer-bullet tickets with blocking edges, review the drafts with ticket-review (a blind reviewer, an informed reviewer and a set check, against a closed list) and settle the findings with the user, then publish them to the configured tracker.
disable-model-invocation: true
---

# Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

The issue tracker and ticket label vocabulary should have been provided to you. If they haven't, stop: draft and publish nothing, and tell the user to run `/devloop:init`, then `/devloop:tickets` again.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

**Pre-flight.** Tickets assert exact behaviour, so they can only be cut from a source that has already decided it. Before slicing, check the source for undecided behaviour: assumed or provisional defaults not confirmed by the user, behaviour left for "the implementation" or "the implementer" to choose, a message or error case named without its exact result, or cross-cutting rules the tickets will need (message format, which error wins) that neither the source's Conventions nor an ADR states. Each of these would come back from every ticket that touches it. If you find any, stop: draft nothing, show the user what you found, quoting the source, and recommend settling it upstream (`/devloop:spec` again for a spec, `/devloop:alignment` for a conversation). A source with none goes on to step 2.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first
- Each subproject that doesn't exist yet gets at least one **foundation ticket** that establishes its scaffold (project setup, build, configuration, test harness), and a new piece of infrastructure that must be set up before any behaviour can use it (a database to provision, a migration framework, a message queue) gets one too. Every later slice in that subproject is blocked by it. Storage the first slice can simply create as it runs, such as a single file the code reads and writes, is not infrastructure: build it inside the first slice that needs it. A foundation ticket is verifiable on its own (a command runs, a health check passes, the test harness runs one passing test) but need not be demoable. Don't fold scaffolding into the first vertical slice: it buries the slice's behaviour under setup work.

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

Check that each slice starts **red**: with all its blockers done, its first acceptance criterion must still fail. Name what the blockers leave undone that makes it fail. If nothing is left undone, the slice overlaps its blockers: merge it or move the overlapping behaviour. Check the edges the other way too: a ticket that asserts behaviour another ticket builds is blocked by that ticket. When a later ticket changes behaviour an earlier ticket's criteria test, say so in both tickets, so the later one updates the earlier one's tests rather than breaking them.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence, chain each batch on the one before, and have them all block a final integrate-and-verify ticket; say in each batch that green is promised only at that ticket.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work
- **What starts it red**: what its blockers leave undone that makes its first criterion fail

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 5. Write each ticket in full

Read `${CLAUDE_SKILL_DIR}/templates/TICKET-TEMPLATE.md`, then write every approved ticket's body in full, each as a draft file at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.draft.md` at the repo root, whatever the configured tracker: the `# <NN>: <Ticket title>` heading and the body, with no header. The drafts stay there until step 7 publishes them; the reviewers in step 6 read them there. A ticket is **ready** when an implementer with a fresh context window can build it test-first without asking anyone about anything the operator or another program would observe: worked-example acceptance criteria, seams, test boundaries, constraints. Everything else is the implementer's call, recorded in the ticket's Build record. Fill each section from the source and the conversation, and run TICKET-TEMPLATE's writer's checklist over every criterion before calling a draft done. Where you can't fill one without guessing, leave the gap visible for review to catch rather than papering over it.

### 6. Review the drafts (at most three rounds)

You wrote these tickets with the whole conversation in context, so they read as complete to you. A fresh reader is the test. `ticket-review` runs it with two reviewers per ticket, kept apart: a **blind** one that reads the ticket cold against a closed list of form checks (C1–C7), and an **informed** one that reads it against the source (B1 can't pass, B3 contradiction, B4 undecided behaviour, D drafting gap). A **set** check reads all the tickets together for blocking edges (B2) and contradictions between them. Every finding comes from that closed list. Anything else is the implementer's call, and reviewers list it as a note at most.

Each ticket's **key** is `<feature-slug>-<NN>`: the feature slug that step 7 files local tickets under, and the ticket's two-digit number in dependency order from the approved breakdown.

**Before the first round, check for old review files**: `TICKET-*-review-*.md` and `TICKETSET-review-*.md` in `.devloop/features/<feature-slug>/reviews/` at the repo root. ticket-review treats any it finds as these drafts' history, though they may belong to earlier tickets with the same keys. Tell the user and ask whether to move them aside first. If they choose to keep them, that's their call: the files stay and count as previous rounds. Say what that means before going on: round numbers carry over, so one old file leaves that ticket two automated rounds, two leave one, and three or more leave none, and an old `keep` can exempt a line that appears verbatim in both tickets.

**How to start a review.** For each ticket under review, start a fresh subagent, not a fork, so it hasn't seen the conversation. Its prompt:
- read `${CLAUDE_SKILL_DIR}/../ticket-review/SKILL.md` and follow it;
- the tickets skill is invoking it, not the user;
- mode `ticket`; the draft file's path and its key;
- the source (the spec's path, the issue reference or the plan's path);
- from the second round on, whether you changed the source (its Conventions included) since this ticket's last round;
- reply with the review file's path, the result line, each finding (ID, check, quoted lines, evidence, recommended action) and the notes.

For the **set check**, start one more such subagent with mode `set`, every draft file with its key and its blocking edges from the approved breakdown (drafts have no header to hold them), the feature slug and the source, and from the second round on, the keys of the tickets changed since the last set round.

Pass only those inputs. Don't add a summary of the conversation: that would put back the context the review is meant to be without. ticket-review keeps the source away from its blind reviewer itself.

If a subagent reports that the automated rounds are used up (because old review files were kept), stop reviewing that ticket: tell the user, show its findings still open from this session, and treat it as held below once they've ruled on them. If it reports that it can't start subagents because the concurrent subagent limit was reached, start it again once others have finished. If it can't start them for any other reason, stop the review and show the user its message verbatim.

Run at most 5 of these review subagents at a time, in every round; the set check counts as one. Each starts two reviewers of its own, so 5 keeps a round at about 15 subagents, well under Claude Code's limit on concurrent subagents (64 by default; a refused start isn't queued). When one finishes, start the next.

1. **Review the riskiest ticket first.** Pick the ticket with the most behaviour to pin down (usually the one with the most error cases or the widest interface) and review it alone. If it comes back with 3 or more **B4** findings (behaviour the operator or another program would observe that the source doesn't decide), the source is undecided, and every other ticket would repeat them: stop reviewing, show the user the B4 findings, and recommend settling them upstream as in step 1's pre-flight. Otherwise its findings join the first round below.
2. **Review the rest.** Start a review for every other ticket and the set check, at most 5 at a time.
3. **Fix drafting gaps yourself.** For each **D** finding, change the draft to say what the quoted source line decides. It needs no one's answer. Write `fixed` on its `Operator:` line.
4. **Read the notes.** Promote a note that is really a finding (a blocking edge, a contradiction, behaviour the operator or another program sees), and tell the user you did. Ignore the rest: they're the implementer's call.
5. **Prepare a suggested ruling for each C1–C7, B1, B2 and B3 finding**, worded so that "yes" accepts it:
   - **fix**: suggest a replacement line, or for B2 the change to `blocked_by`. The reviewers write no wording, so proposing it is your job. Take any missing value from the source and cite the source line, or for B1 from the quoted output.
   - **keep**: the line stays as it is, and later rounds exempt it.

   A B2 changes blocking edges the user approved in step 4, so always show it, even when the fix is obvious. Change nothing in the drafts until the user rules, apart from the drafting gaps fixed in item 3.
6. **Put the rulings to the user**, every ticket's together in one round, grouped by ticket. Merge findings that need the same fix in several tickets into one item that lists each ticket.
7. **Settle B4 findings with the user.** Many tickets touch the same rule, so the same B4 comes back from several reviewers. First merge duplicates across tickets into one question that lists every ticket it affects. A question shared by several tickets is a cross-cutting rule: its answer also goes into the spec's Conventions, so later tickets and implementers find it in one place. Take the merged cross-cutting questions first, then the rest, one ticket at a time. Call the Skill tool twice, for "devloop:alignment" and "devloop:domain-modeling", and settle each one. The user answers; neither you nor the reviewers answer for them. Write each answer into every ticket it affects: the question and answer under **Decisions**, and the substance where it belongs (a sharpened criterion, a named seam, a test boundary). Terms and decisions that outlive the ticket go to `GLOSSARY.md` or an ADR, as domain-modeling directs.
8. **Send planning gaps upstream.** A B4 the user can't settle now, because it needs research, a prototype or an upstream decision first, is a **planning gap**. Don't settle it through alignment: it belongs in the spec, a `devloop:research` note or a discovery (`/devloop:discover`). Record the open question under **Decisions**, tell the user where it needs to go, and stop reviewing that ticket.
9. **Record the rulings** in each review file. On each finding's `Operator:` line, write `keep`, `fixed`, or the user's own words. The reviewers read these lines next round, and a `keep` only exempts a line if it is written there. Change only lines that have findings or answers, unless the user asks for more.
10. **Decide whether to go again**, ticket by ticket:
    - Round result PASS, or every finding kept: that ticket's review is done. It is **ready**.
    - Any line changed: review it again in the next round, and run the set check again on the changed tickets.
    - After the third round (the first review and two re-reviews): stop, even if findings are open. The ticket is **held**: record each open finding under **Decisions**. Open set findings after the set check's third round go under **Decisions** in each ticket they name, and those tickets are held too.

    The round limit is fixed, not a judgement call: don't start a fourth round, even for one small finding. ticket-review numbers rounds by the review files on disk and refuses a fourth from you. The user can still run `/devloop:ticket-review` on a published ticket whenever they like; a review they ask for directly has no round cap.

Done when every ticket is **ready**, **blocked on a planning gap**, or **held** after its third round, with its open findings recorded under Decisions. Held tickets are published `needs-info`, like those blocked on a planning gap.

### 7. Publish the tickets to the configured tracker

Publish the reviewed tickets from their draft files; no `.draft.md` file is left once they are published. **How** depends on the configured tracker; the tickets are the same either way, only the shape of the blocking edges changes. Label each **ready** ticket `ready-for-agent`, and each ticket blocked on a planning gap or **held** after review `needs-info`, unless instructed otherwise; implementers take only `ready-for-agent` tickets.

- **Local files** → each draft becomes its ticket: add the local header to the top of `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.draft.md` and rename it to `<NN>-<slug>.md` in the same folder, numbered from `01` in dependency order (blockers first). Each file's front matter `blocked_by` list holds the numbers of the tickets it depends on, and its `labels` list holds the ticket's label. One ticket per file, never a single combined file.
- **GitHub or GitLab** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers, using the issue header, then delete its draft file. Use the platform's native blocking relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. If the source was an existing issue, link each ticket to it from the ticket's side, as you create the ticket (on GitHub, `gh issue create --parent <parent>`), never by editing the parent; where the tracker has no sub-issues, put `Part of #<parent>` at the top of the ticket body.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do NOT close the parent issue or edit its body, title or labels. Linking the tickets to it as sub-issues is expected.

## Next step

Every exit ends by coaching the user on what to do next: one line on why, then the command in its own code block, ready to copy, with real references filled in (the spec's path or issue number, the gaps in words) rather than placeholders.

- **Published, every ticket `ready-for-agent`**: say the tickets are published and ready for implementation. The tickets carry everything, so a fresh session can build them. If a ticket is edited after publishing, it can be checked again first, with no round cap:
  ```
  /devloop:ticket-review <the ticket's path or issue reference>
  ```
- **Published, some tickets `needs-info`**: Implementers take only `ready-for-agent` tickets, so those tickets and everything they block are held back; say which. For a held ticket, list its open questions; a run of them on one rule usually means the source never decided it, so point back to `/devloop:spec`. For each planning gap, give the command that settles it: `/devloop:research <the question>` for a fact, `/devloop:prototype <the question>` for a look or a behaviour, `/devloop:alignment <the question>` for a decision. Once a gap is settled and its answer is written into the ticket, the user relabels it from `needs-info` to `ready-for-agent`: in the tracker, or in the `labels` list of a local ticket's front matter.
- **Stopped at pre-flight or after the first review**: the source is undecided. Name the gaps in the command, and run alignment in this same session so the answers are in context for the spec:
  ```
  /devloop:alignment <the undecided behaviour, in a few words>
  ```
  then rewrite the spec and slice again:
  ```
  /devloop:spec
  ```
  ```
  /devloop:tickets <the new spec's path or issue reference>
  ```
- **No tracker configured**: `/devloop:init`, then `/devloop:tickets` again.
