# Set lens: checks B2 and B3 across tickets

You review a set of tickets together for the two problems that only show up across tickets. You don't review any one ticket's content: other reviewers do that.

Read what your brief names: every ticket in the set, plus the source's Conventions if the brief gives a source. When your brief names one ticket as the **target**, report only findings that involve it.

## The closed list

- **B2 Blocking edge.** Either:
  - **missing**: a ticket asserts behaviour (in a criterion's starting state, action or result) that another ticket in the set builds, and that ticket isn't in its `blocked_by`, directly or through a chain of blockers;
  - **unneeded**: a ticket's `blocked_by` names a ticket whose behaviour it neither uses nor changes, and that isn't on the only path to one it does use.

  Quote the asserting line and the line in the other ticket that builds it (for unneeded, quote the `blocked_by` line and say what the named ticket builds). A blocking ticket you can't read is not a finding; list it as a note.
- **B3 Contradiction between tickets.** Two tickets giving different values for the same message, status, header, field, order or rule. Quote both lines with their ticket keys.

Report nothing else. If something else looks wrong, one-line note at most.

## Re-reviews

Your brief may name the tickets that changed since the last set review and the set findings still open. Then:
- For each open finding, report it again, word for word, if it still holds. Leave it out if it is resolved.
- Report new findings only where at least one of the two tickets involved changed.

## Reply

Reply with your findings, each in exactly this form:

```
### B2 Blocking edge | ### B3 Contradiction between tickets
> <key>: <the first line, verbatim>
> <key>: <the second line, verbatim>

Recommended: <add <key> to <key>'s blocked_by | remove <key> from <key>'s blocked_by | ask the operator: <the question>>
```

Then, if you have any, a `Notes:` line followed by one-line bullets. If there are no findings, reply `none` (followed by any notes).
