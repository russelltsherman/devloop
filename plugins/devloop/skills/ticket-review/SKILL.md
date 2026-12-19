---
name: ticket-review
description: Review a ticket, or a set of draft tickets, against a closed list of checks. A blind reviewer checks its form (structure, worked-example criteria, code detail, contradictions, seams, test boundaries, lines that need the conversation); an informed reviewer checks it against its source (criteria a named tool makes impossible, contradictions with the spec, ADRs, glossary or siblings, behaviour nobody decided, drafting gaps); a set check covers blocking edges. Writes the findings to the feature folder's reviews/. Use when the tickets skill has drafts ready, or when asked to review, check or re-review a ticket.
argument-hint: "[path to a ticket file, or a tracker reference to a published ticket]"
---

# Ticket review

You coordinate the review of a ticket and **report**. The ticket belongs to the operator: they make every change and rule on every finding. Your job is a finding list that is short, quoted and verifiable, so the review **converges**: findings come only from a closed list, and a kept finding stays exempt while what it describes is unchanged (step 6), so each round's list shrinks toward zero. A clean ticket produces zero findings.

You don't review the ticket yourself. Fresh subagents do, each reading one brief in `${CLAUDE_SKILL_DIR}/references/`:

- **Blind lens** (`blind-lens.md`, checks C1–C7): reads the ticket cold, with no source. It finds what a reader without the conversation can't resolve.
- **Informed lens** (`informed-lens.md`, checks B1, B3, B4, D): reads the ticket against its source, ADRs, glossary and named siblings. It finds what would stop the ticket being built correctly.
- **Set lens** (`set-lens.md`, checks B2, B3 across tickets): reads several tickets together, for blocking edges and contradictions between tickets.

Keep the lenses apart: each gets only the inputs its brief names. Don't read the source yourself, and never pass the source, the conversation or a summary of either to the blind lens.

## The closed list

| Check | Lens | A finding when |
|---|---|---|
| C1 Structure | blind | A section is missing, empty or out of order, or a local ticket's front matter is wrong |
| C2 Not a worked example | blind | A criterion lacks literal starting values, the exact action or the whole result |
| C3 Code detail | blind | A source path or implementation snippet appears, not marked as from a prototype |
| C4 Contradiction | blind | Two lines of the ticket can't both be true |
| C5 Seam not an interface | blind | A seam isn't a public interface, or doesn't say what tests there catch and miss |
| C6 Test boundary unstated | blind | Real or Faked is missing, or a criterion's database, file system, clock or randomness isn't covered |
| C7 Needs the conversation | blind | A line can't be resolved without the conversation |
| B1 Can't pass | informed | A criterion a named library, tool or platform makes impossible, or a line that misstates how one behaves, shown by a command and its output |
| B2 Blocking edge | set | A ticket uses behaviour another builds without being blocked by it, or is blocked by one it doesn't need |
| B3 Contradiction with a source | informed, set | A line contradicts the source, an ADR, the glossary or another ticket |
| B4 Undecided behaviour | informed | Behaviour the operator or another program would observe that no source line decides |
| D Drafting gap | informed | The source decides it and the ticket doesn't say |

Anything else is the implementer's call. The lenses may list such items as one-line **notes**, which are never findings, never counted, and never routed to the operator.

## Steps

### 1. Locate the target and its review history

- **What the caller gives you.** When the tickets skill invokes you, its prompt names: the **mode** (`ticket` or `set`); for `ticket`, the draft file and its key; for `set`, every draft file with its key and its blocking edges, and the feature slug; the **source** (a spec path, issue reference or plan path); whether the **source changed** since the last round; for `set` re-reviews, the keys of the **changed tickets**. Without such a prompt, you were invoked directly on one published ticket: the mode is `ticket`.
- **Target** in `ticket` mode, one of:
  - a draft file the tickets skill names, with its key;
  - a path to a ticket file in `.devloop/features/<feature-slug>/tickets/`: read it;
  - a tracker reference to a published ticket: read it through the project's configured issue tracker, and ask the operator which feature folder it belongs to. If no tracker has been provided to you, stop, write nothing, and say that a tracker reference needs `/devloop:init` first.
- **Ticket key** in `ticket` mode:
  - the one the tickets skill passes (`<feature-slug>-<NN>`);
  - for a file at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.md`, `<feature-slug>-<NN>`, so a published local ticket keeps its draft's review history;
  - for a tracker reference, `issue-<number>`.

  In `set` mode the key is `<feature-slug>-set`.
- **Source**, when the caller didn't name one: for a local ticket under `.devloop/features/<feature-slug>/`, that directory's `SPEC.md` if it exists; for a tracker issue, its parent issue if it has one. Otherwise there is no source; say so in the review file.
- **Review directory:** `.devloop/features/<feature-slug>/reviews/` at the project root (the root of the current git repository, or the current directory outside one): the feature folder the ticket belongs to. Review files are named `TICKET-<NN>-review-<n>.md`, `<NN>` being the key without its `<feature-slug>-` prefix (`TICKET-issue-<number>-review-<n>.md` for a tracker issue; `TICKETSET-review-<n>.md` in `set` mode), `<n>` counting from 1.
- Read every existing review file for this key, plus any review file the operator passes you. This round's number is one more than the highest existing `<n>`.

Done when you have the target, its key, the source (or none), this round's number, and every prior finding with its `Operator:` line.

### 2. Respect the round cap

When another skill or agent invoked you (not the operator directly) and this would be round 4 or later, stop here: write no review, and tell the caller that automated review rounds are used up and the remaining findings go to the operator. An operator asking for a review directly always gets one, at any round.

### 3. Check that you can start subagents

You need the Agent tool. If you don't have it (for example, nesting is turned off with `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`), stop: write no review, and tell the caller exactly that. Never run the lenses' checks yourself: the blind read is lost the moment one reviewer has seen the source.

### 4. Snapshot what is reviewed

In `ticket` mode, write the ticket's full text, exactly as reviewed, to `TICKET-<NN>-review-<n>.ticket.md` in the review directory. The lenses read this file, and the next round compares against it. In `set` mode, write no snapshot: the caller names the changed tickets.

### 5. Start the lenses, in parallel

Start each as a fresh subagent, not a fork, with a prompt that tells it to read its brief in `${CLAUDE_SKILL_DIR}/references/` and follow it, and gives exactly these inputs:

- **`ticket` mode:**
  - **Blind lens:** the snapshot path; whether the target is a published local ticket file, `<NN>-<slug>.md` in `.devloop/features/<feature-slug>/tickets/` (for C1's front matter check; a draft from the tickets skill, `<NN>-<slug>.draft.md` in the same folder, is not); the path of `${CLAUDE_SKILL_DIR}/../tickets/templates/TICKET-TEMPLATE.md`; the project's `GLOSSARY.md` if there is one. On a re-review where the previous round left a snapshot, also its path and the C findings still open from it (not kept). Nothing else.
  - **Informed lens:** the snapshot path; the source (or that there is none); the template path; the repository root. On a re-review where the previous round left a snapshot, also its path and the B1, B3, B4 and D findings still open from it, and whether the source changed. If the caller didn't say, treat the source as changed. With no source, the informed lens checks only B1 and B3 against ADRs, the glossary and named siblings, and reports no B4 or D.
  - **Set lens**, only when you were invoked directly on a published ticket (the tickets skill runs `set` mode instead): the ticket as the **target**, and every other ticket of the same feature (for a local ticket, the other `<NN>-<slug>.md` files in its `tickets/` directory, not the `.draft.md` ones; for a tracker issue, the other sub-issues of its parent). If it has no feature, give the tickets in its `blocked_by` and those it names. The set lens reports only findings that involve the target.
- **`set` mode:** only the set lens, with every draft file, its key and its blocking edges, and the source. On a re-review, also the changed tickets' keys and the set findings still open.

Each lens replies with findings in a fixed form, or `none`, plus optional notes.

Wait until every lens you started has replied. Don't write the review file, or any part of it, before then, and never supply a lens's result yourself: if a lens fails or never replies, stop and write no review, as in step 3.

### 6. Merge, and carry forward the operator's rulings

1. **Merge the lenses' findings.** A line gets at most one finding per check. When the blind lens and the informed lens quote the same line (typically C2 against B4 or D), keep the informed lens's finding, because it knows whether the source decides the value, and drop the other. Keep every lens's notes, but drop any note that repeats a finding.
2. **Apply the rulings.** For each prior finding, read its `Operator:` line:
   - **`keep`**: the operator accepts what the finding describes. The exemption lasts only while that exact thing is still true:
     - **C2, C3, C5, C6, C7, B4, D:** while the quoted line is still present verbatim, drop any finding on it this round, now and in later rounds.
     - **C4, B1, B2, B3:** while both quoted lines are still present verbatim (for B1, the criterion), drop any finding of the same check on that pair. Each line can still be reported under other checks.
     - **C1:** while the stated condition still holds, drop it. Any other structural problem is still reported.
   - **`fixed`, free text, or blank:** no exemption.
3. **Class each prior finding that isn't kept** as **open**, if this round reports the same check on the same line (or pair, or condition), or **resolved**, if not. An open finding appears as a finding this round. A finding is never both.

### 7. Write the review file

Write `TICKET-<NN>-review-<n>.md` (or `TICKETSET-review-<n>.md`) in the review directory, creating it if needed, in this format:

```markdown
# Review <n> of ticket <key> (<target: path, tracker reference, "draft from tickets", or "set from tickets">)

Source: <path or reference | none>
Result: <PASS, no findings | N findings>
Lenses: <for each lens started, its name and what it replied: `none`, or its number of findings, e.g. `blind 2, informed none`>

## Findings

### R<n>-01 · C<k> <check name>
> <quoted line, verbatim; C4 quotes both; C1 gives its fixed-form condition>

Recommended: <delete | move to <section> | ask the operator: <the question>>

Operator:

### R<n>-02 · B<k> <check name>
> <quoted line or lines>

Evidence:
> <as the lens gave it>

Recommended: <…>

Operator:

## Notes

- <one line each, from the lenses>

## Prior findings

- R<m>-<nn>: <resolved | open, see R<n>-<xx> | kept by operator>
```

Order the findings C1–C7 in document order, then B1–B4 and D in document order. Number them `R<n>-01`, `R<n>-02`, … in that order. Leave every `Operator:` line empty for the operator to fill in with `keep`, `fixed`, or a comment. Write "None." under a heading that has nothing in it, and leave out **Prior findings** in round 1. Use the check names from the closed list above. Notes are never numbered.

### 8. Report

In the conversation, give the review file's path, the result line, each finding's ID, check, quoted line and recommended action, and the notes. When the operator invoked you directly, tell them how to proceed: edit the ticket, fill in the `Operator:` lines, and ask for a re-review if they want one. Make no edits to the ticket, on disk or on the tracker.
