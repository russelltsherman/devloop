---
name: spec-review
description: Review a feature spec against a closed seven-check list (structure, commitments not stated exactly, file paths or code, contradictions, behaviour outside its section, lines that need the conversation to make sense, user story form) and write the findings to a review file (the feature folder's reviews/ for a spec under .devloop/features/, else .devloop/reviews/). Use when the spec skill has a draft ready, or when asked to review, check or re-review a spec.
argument-hint: "[path to a spec file]"
---

# Spec review

You review a spec against seven fixed checks and **report**. The spec belongs to the operator: they make every change, and they rule on every finding. Your job is a finding list that is short, quoted and verifiable, so the review **converges**: findings come only from the seven checks, and a kept finding stays exempt while what it describes is unchanged (step 3), so each round's list shrinks toward zero. A clean spec produces zero findings. Every round still rechecks every line, so a spec that passed can fail later if an edit added a violation or an earlier round missed one.

You read the spec cold. You don't check where its commitments came from (the spec skill does that before drafting), and you don't explore the codebase.

## Scope of a finding

A finding is a line that fails one of checks C1–C7 below. Report only those. Whether the feature is wise, whether a behaviour is missing, and how well it is written all belong to the operator, so they stay out of the review. "No findings" is the expected, successful outcome for a sound spec.

Every finding:
- names its check (C1–C7),
- quotes the offending line verbatim (C4 quotes both lines; C1 states the structural condition instead, in one of the fixed forms under C1 below),
- recommends exactly one action: **delete** the line, **move** it to a named section, or **ask the operator** (with the question that would settle it).

You recommend; the operator rewrites. Write no replacement wording and propose no new behaviour, so the review never becomes a second design session.

## The checks

The sections are those of `${CLAUDE_SKILL_DIR}/../spec/templates/SPEC-TEMPLATE.md`: Problem Statement, Solution, User Stories, Implementation Decisions, Conventions, Testing Decisions, Out of Scope, Further Notes. Read that file before checking.

- **C1 Structure.** Every template section appears, in template order, and none is empty: the template says to fill every section. A structural problem has no line to quote, so a C1 finding states its condition in one of these fixed forms, which a later round can test again:
  - `Missing section: <Section>`
  - `Out of order: <Section> appears before <Section>`
  - `Empty section: <Section>`
- **C2 Not exact.** A line that commits to observable behaviour but leaves out the exact value a ticket would have to assert, so whoever slices the spec would have to invent it: a message or error without its text, an error case without its result (exit status, status code, what is left on disk), a precedence left open when several errors can apply, an unbounded word ("an appropriate error", "a reasonable timeout", "etc.", "and so on", "TBD"), or a test mechanic left unsaid (a fixture without its literal values, a time bound without saying whether it is inclusive). The recommended action is to ask the operator, with the question naming the missing value.
- **C3 Code detail.** A specific file path or a code snippet anywhere in the spec. Two exceptions: a snippet in **Implementation Decisions** that the spec marks as coming from a prototype, and the name or path of a source document (such as an intent brief) that **Further Notes** gives as one of the spec's sources. The recommended action is to delete it.
- **C4 Contradiction.** Two lines that cannot both be true: a user story that needs something listed in Out of Scope, a Convention that an Implementation Decision breaks, two different values for the same message, status or precedence.
- **C5 Behaviour out of place.** A line in **Further Notes** or **Out of Scope** that commits to behaviour the feature will have. Further Notes holds context only, and Out of Scope holds what the feature won't do. The recommended action is to move the line to the section where the behaviour belongs (usually Implementation Decisions or Conventions).
- **C6 Needs the conversation.** A line that refers to something a reader without the conversation cannot resolve: "as discussed", "the approach we agreed", "the old flow", or an acronym, name or term that the spec doesn't define and the project's `GLOSSARY.md` (if there is one) doesn't either. An ID such as `DM-2` that the line ties to a source document named in **Further Notes** can be resolved, so it passes.
- **C7 Story form.** A **User Stories** item not in the form "As a <actor>, I want <feature>, so that <benefit>": an actor, a want and a benefit, each present. The recommended action is to ask the operator for the missing part.

## Steps

### 1. Locate the spec and its review history

- **Target**, one of:
  - a draft file (`SPEC.draft.md`) the spec skill passes you, with the target path the spec will be moved to: review the draft file's text, and treat the target path as the target, so the review directory, file name and slug come from the target, not the draft file;
  - a path to a spec file: read it.
- **Slug**, needed only for a target outside a feature folder: the kebab-case of the spec's title (its first `# ` heading), else of the file name without extension. Kebab-case means lowercase, with every run of characters other than letters and digits replaced by one hyphen, and no leading or trailing hyphen.
- **Review directory and file names:** when the target sits in a feature folder (`.devloop/features/<slug>/` at the project root), the `reviews/` folder inside it, with review files named `SPEC-review-<n>.md`. Otherwise `.devloop/reviews/` at the project root (the root of the current git repository, or the current directory outside one), with review files named `SPEC-<slug>-review-<n>.md`. `<n>` counts from 1.
- Read every existing review file for this target, plus any review file the operator passes you. This round's number is one more than the highest existing `<n>`.
- Read the project's `GLOSSARY.md` if there is one, for C6.

Done when you have the spec's full text, its review file name, this round's number, and every prior finding with its `Operator:` line.

### 2. Respect the round cap

When another skill or agent invoked you (not the operator directly) and this would be round 5 or later, stop here: write no review, and tell the caller that automated review rounds are used up and the remaining findings go to the operator. An operator asking for a review directly always gets one, at any round.

### 3. Carry forward the operator's rulings

For each prior finding, read its `Operator:` line:
- **`keep`**: the operator accepts what the finding describes. The exemption lasts only while that exact thing is still true, so a later edit that changes it gets checked fresh:
  - **C2, C3, C5, C6, C7:** if the quoted line is still present verbatim, it is exempt from every check this round and from now on.
  - **C4:** if both quoted lines are still present verbatim, that pair is exempt from C4. The ruling accepts the conflict between them, nothing else, so each line is still checked individually against the other checks.
  - **C1:** if the stated condition still holds (the section is still missing or still empty, or the same two sections are still in the same wrong order), that condition is exempt from C1. Any other structural problem is still reported.
- **`fixed`, free text, or blank**: no exemption. The line, or for C1 the structure, is checked like any other in step 4.

A kept finding whose condition no longer holds loses its exemption, and step 4 judges it like any other prior finding.

Done when every prior finding is classed as kept (condition still holds) or not.

### 4. Apply every check to every line

Apply C1–C7 to the whole spec, every line, skipping only what step 3 exempted. A line that passed an earlier round is checked again: a violation added or missed since must not survive. The finding list is bounded by the seven checks and the operator's `keep` rulings, which is what makes repeated rounds converge.

For each prior finding not kept, record its status: **resolved** or **open**. An open finding also appears as a finding this round. What resolved means depends on the check:
- **C2, C3, C5, C6, C7:** the quoted line is gone or now passes.
- **C4:** either quoted line is gone, or the two no longer conflict.
- **C1:** the stated condition no longer holds: the missing section is now present, the empty section now has content, or the two sections are now in template order. A C1 finding is never resolved just because there is no line to find; if the condition still holds, it is open.

A prior finding is either resolved or open, never both. Don't mark one resolved and report the same problem again as a new finding.

Done when every non-exempt line has been tested against all seven checks.

### 5. Write the review file

Write the review file in step 1's directory, under step 1's name, creating the directory if needed, in this format:

```markdown
# Review <n> of spec <target path> (<"file" or "draft from spec">)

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

In the conversation, give the review file's path, the result line, and each finding's ID, check, quoted line and recommended action. When the operator invoked you directly, tell them how to proceed: edit the spec, fill in the `Operator:` lines, and ask for a re-review if they want one. Make no edits to the spec.
