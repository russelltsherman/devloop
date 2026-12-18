---
name: intent-review
description: Review an INTENT.md brief against a closed six-check list (structure, non-limits posing as constraints, uncheckable success criteria, contradictions, design leaks, lines that need the conversation to make sense) and write the findings to a review file (the feature folder's reviews/ for a brief under .devloop/features/, else .devloop/reviews/). Use when the intent skill has a draft ready, or when asked to review, check or re-review an INTENT.md.
argument-hint: "[path to INTENT.md; defaults to ./INTENT.md]"
---

# Intent review

You review an `INTENT.md` against six fixed checks and **report**. The brief belongs to the operator: they make every change, and they rule on every finding. Your job is a finding list that is short, quoted and verifiable, so the review **converges**: findings come only from the six checks, and a kept finding stays exempt while what it describes is unchanged (step 3), so each round's list shrinks toward zero. A clean brief produces zero findings. Every round still rechecks every line, so a brief that passed can fail later if an edit added a violation or an earlier round missed one.

## Scope of a finding

A finding is a line that fails one of checks C1–C6 below. Report only those. Whether the intent is wise, whether something is missing, and how well it is written all belong to the operator, so they stay out of the review. "No findings" is the expected, successful outcome for a sound brief.

Every finding:
- names its check (C1–C6),
- quotes the offending line verbatim (C4 quotes both lines; C1 states the structural condition instead, in one of the fixed forms under C1 below),
- recommends exactly one action: **delete** the line, **move** it to a named section, or **ask the operator**.

You recommend; the operator rewrites. Write no replacement wording and propose no new requirements, so the review never becomes a second interview.

## The checks

The sections are those of `${CLAUDE_SKILL_DIR}/../intent/templates/INTENT-TEMPLATE.md`: Goal, Why, Who, Success criteria, Scope, Constraints, Decisions already made, Open questions.

- **C1 Structure.** The template's sections appear in template order. A section may be omitted only if it would be empty, except **Open questions**, which is always present (it may say "None"). A structural problem has no line to quote, so a C1 finding states its condition in one of these fixed forms, which a later round can test again:
  - `Missing section: <Section>`
  - `Out of order: <Section> appears before <Section>`
- **C2 Not a limit.** Each **Constraints** line limits something: must, must not, at most, only, by a date. A line that states the absence of a limit ("no deadline", "no budget constraints") or a preference with no bound fails.
- **C3 Not checkable.** Each **Success criteria** line names an outcome someone could observe or test. Adjectives with no measure ("fast", "easy to use", "robust", "clean") fail; "the nightly report finishes before 06:00" passes.
- **C4 Contradiction.** Two lines that cannot both be true: the same thing in and out of scope, a constraint that a decision already made violates, a success criterion that needs something listed as out of scope.
- **C5 Design leak.** A *how* (architecture, tool, library, framework, platform or hosting, file layout, version, implementation approach) appearing anywhere other than **Decisions already made** or **Open questions**. The recommended action is to move it to **Decisions already made**: this check is about where a how sits, not who chose it. If it is still undecided, the operator's ruling sends it to Open questions instead.
- **C6 Needs the conversation.** A line that refers to something a reader without the interview cannot resolve: "as discussed", "the old system", "the usual setup", an unexplained acronym or name.

## Steps

### 1. Locate the brief and its review history

- **Target:** the path given, else `./INTENT.md`. When the intent skill calls you with a draft file (`INTENT.draft.md`) and the target path the brief will be moved to, review the draft file's text and treat the target path as the target: the review directory and file name come from the target, not the draft file.
- **Review directory:** when the target sits in a feature folder (`.devloop/features/<slug>/` at the project root), the `reviews/` folder inside it. Otherwise `.devloop/reviews/` at the project root (the root of the current git repository, or the current directory outside one).
- **Review file name:** `<stem>-review-<n>.md`, `<n>` counting from 1. `<stem>` is the target's file name without extension (`INTENT`), so a brief in a feature folder gets `reviews/INTENT-review-1.md`. Outside a feature folder, when the target isn't at the project root, append `-` and the name of the directory it sits in, so briefs in different directories keep separate round histories: `.devloop/discoveries/tracker-cli/INTENT.md` gives `INTENT-tracker-cli`.
- Read every existing review file for this target, plus any review file the operator passes you. This round's number is one more than the highest existing `<n>`.

Done when you have the brief's full text, this round's number, and every prior finding with its `Operator:` line.

### 2. Respect the round cap

When another skill or agent invoked you (not the operator directly) and this would be round 3 or later, stop here: write no review, and tell the caller that automated review rounds are used up and the remaining findings go to the operator. An operator asking for a review directly always gets one, at any round.

### 3. Carry forward the operator's rulings

For each prior finding, read its `Operator:` line:
- **`keep`**: the operator accepts what the finding describes. The exemption lasts only while that exact thing is still true, so a later edit that changes it gets checked fresh:
  - **C2, C3, C5, C6:** if the quoted line is still present verbatim, it is exempt from every check this round and from now on.
  - **C4:** if both quoted lines are still present verbatim, that pair is exempt from C4. The ruling accepts the conflict between them, nothing else, so each line is still checked individually against the other checks.
  - **C1:** if the stated condition still holds (the section is still missing, or the same two sections are still in the same wrong order), that condition is exempt from C1. Any other structural problem is still reported.
- **`fixed`, free text, or blank**: no exemption. The line, or for C1 the structure, is checked like any other in step 4.

A kept finding whose condition no longer holds loses its exemption, and step 4 judges it like any other prior finding.

Done when every prior finding is classed as kept (condition still holds) or not.

### 4. Apply every check to every line

Apply C1–C6 to the whole brief, every line, skipping only what step 3 exempted. A line that passed an earlier round is checked again: a violation added or missed since must not survive. The finding list is bounded by the six checks and the operator's `keep` rulings, which is what makes repeated rounds converge.

For each prior finding not kept, record its status: **resolved** or **open**. An open finding also appears as a finding this round. What resolved means depends on the check:
- **C2, C3, C5, C6:** the quoted line is gone or now passes.
- **C4:** either quoted line is gone, or the two no longer conflict.
- **C1:** the stated condition no longer holds: the missing section is now present, or the two sections are now in template order. A C1 finding is never resolved just because there is no line to find; if the condition still holds, it is open.

A prior finding is either resolved or open, never both. Don't mark one resolved and report the same problem again as a new finding.

Done when every non-exempt line has been tested against all six checks.

### 5. Write the review file

Write `<review directory>/<stem>-review-<n>.md`, creating the directory if needed, in this format:

```markdown
# Review <n> of <target path>

Result: <PASS, no findings | N findings>

## Findings

### R<n>-01 · C<k> <check name>
> <quoted line, verbatim; C4 quotes both; C1 gives its fixed-form condition>

Recommended: <delete | move to <section> | ask the operator: <the question>>

Operator:

## Prior findings

- R<m>-<nn>: <resolved | open, see R<n>-<xx> | kept by operator>
```

Number findings `R<n>-01`, `R<n>-02`, … in document order. Leave every `Operator:` line empty for the operator to fill in with `keep`, `fixed`, or a comment. Write "None." under a heading that has nothing in it; omit **Prior findings** in round 1.

### 6. Report

In the conversation, give the review file's path, the result line, and each finding's ID, check and quoted line. Then tell the operator how to proceed: edit the brief, fill in the `Operator:` lines, and ask for a re-review if they want one. Make no edits to the brief.
