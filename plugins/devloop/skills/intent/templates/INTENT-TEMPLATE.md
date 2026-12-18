# INTENT.md format

The intent skill writes one file, `INTENT.md`, in the target directory. It is read by a different agent with none of the interview, so it has to stand alone.

## Structure

Use these sections in this order. Leave out a section only if it would be empty, and keep **Open questions** even when it says "None".

```markdown
# Intent: <short name>

## Goal

<One or two sentences: the outcome, not the approach.>

## Why

<The problem or motivation. Add what happens if nobody acts only if the operator said so, in their words or as an answer to the Stakes question; never infer it.>

## Who

<Users, operators, people affected.>

## Success criteria

- SC-1: <Observable, checkable outcome>

## Scope

**In:**
- IN-1: <...>

**Out:**
- OUT-1: <...>

## Constraints

- C-1: <Hard limit, and where it comes from if known>

## Decisions already made

- DM-1: <Something the operator volunteered about how, and their reason>

## Open questions

- OQ-1: <What is unknown or deliberately left to the next agent>
```

## Writing rules

- **Only what the operator accepted.** A suggestion they didn't accept never appears, not even softened. Something they left open goes under **Open questions**.
- **Their terms.** Keep the operator's words for domain things. Don't upgrade "a script" to "a service".
- **Mark what isn't verified.** If a constraint rests on a fact nobody checked, say so in the line, so the next agent confirms it before relying on it.
- **Stable line IDs.** Every bullet in Success criteria, Scope (In and Out), Constraints, Decisions already made and Open questions starts with its section's ID, numbered from 1 within the section: `SC-n`, `IN-n`, `OUT-n`, `C-n`, `DM-n`, `OQ-n`. Planning skills name these IDs to track each line to the work that serves it, so an ID is never renumbered or reused: an amended line keeps its ID, and a removed line's ID stays retired. An Open questions section that says "None" has no ID.
- **Plain prose and short bullets.** No implementation plan, task list or estimates: those belong to the next agent.
