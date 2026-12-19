# Ownership, coverage and amendment

## Brief IDs

The brief (`.devloop/features/<slug>/INTENT.md`) gives every line in Success criteria, Scope, Constraints, Decisions already made and Open questions a stable ID (`SC-n`, `IN-n`, `OUT-n`, `C-n`, `DM-n`, `OQ-n`). The scheme and its rules live in the intent skill's template, `../../intent/templates/INTENT-TEMPLATE.md` (relative to this file), under **Stable line IDs**. A brief written before that rule existed has no IDs: add them, in the template's scheme, before the first coverage check, and tell the user.

## Owners

Each ID has exactly one owner at any time:

- an **item** (open or closed) whose Serves line names it;
- a **fog** patch whose Serves line names it;
- a **child discovery** whose Owns line names it;
- an **Out of scope** line on the discovery that names it.

Two kinds are settled at the discovery whose brief holds them, without an item: `DM-` lines (already decided; Decisions so far may gist them) and `OUT-` lines (seeded into Out of scope at charting).

Ownership **moves**: when fog graduates, an item overflows, or a child discovery is created or claims parent fog, the IDs move to the new owner and leave the old one. A child discovery's Owns line names the parent brief IDs it took on at the split. When the child is chartered it gets its own brief, which restates every one of those lines and gives them IDs of its own; from then on the child's coverage is checked against its own brief.

Success criteria matter most: each `SC-` line must trace to the items that will make it checkable.

## The coverage check

Run it after charting (or chartering), whenever the brief is amended, and at arrival. For the discovery being checked:

1. List every ID in the discovery's own brief. A stub child discovery has no brief yet and is not checked; its Owns line is checked from its parent's side.
2. For each ID, find its owners among the discovery's children (items, fog, child discoveries) and its Out of scope lines.
3. **Unowned** IDs: create the item or fog that owns them, or, with the user's agreement, rule them out of scope.
4. **Doubly owned** IDs: keep one owner and remove the ID from the other's Serves or Owns line.

Coverage holds when every ID has exactly one owner. Report the result to the user in one line, with any IDs you had to fix.

## Amending the brief

When a resolution conflicts with a brief line, stop before recording it. Quote both and ask the user which wins:

- **Amend the brief**: edit the line in INTENT.md in place, keeping its ID (git holds the history), then rerun the coverage check.
- **Reverse the decision**: the resolution changes to fit the brief.

Never reconcile the two silently.

## Shared decisions

A decision resolved on a discovery that has chartered child discoveries may matter to them. For each child it is relevant to, add it to that child's brief as a new `DM-` line, at the next free number, linking the item that holds it, then rerun the coverage check on that child. Children chartered later get it when they are chartered.
