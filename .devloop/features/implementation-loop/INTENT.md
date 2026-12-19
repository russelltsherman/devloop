# Intent: implementation loop

## Goal

Devloop has an implementation loop and a dashboard. The loop takes a feature's tickets labelled `ready-for-agent` and drives each one, without the operator, until its work is merged into the feature's branch or the ticket is handed back to the operator as an escalation. The dashboard gives the operator a heads-up view of the state of every ticket in the system at a moment.

## Why

Today each ticket is driven through implementation by hand, one session at a time, which is slow. The operator wants to stand outside that loop: tickets that devloop's intent, spec and tickets skills have already specified should get built without the operator driving each one.

How the zazencodes factory works is written up in `research/` beside this brief: `zazencodes-factory.md` (pipeline, state, cost, dashboard), `zazencodes-factory-agents.md` (each agent's role) and `ticket-states-comparison.md` (devloop's ticket states next to the factory's stages).

## Who

- The operator: a single person, who starts the loop's runs and is the only reader of the dashboard for now.

## Success criteria

- SC-1: Every ticket the loop takes on ends in one of two states: its work merged into its feature's branch, or escalated to the operator. A run that finishes leaves no ticket in any other state; tickets left mid-flight by a run that stops partway are covered by SC-4.
- SC-2: One dashboard screen shows the current stage of every ticket in the system.
- SC-3: The dashboard shows each ticket's cost.
- SC-4: When a run stops partway (for example the session ends or crashes), a new run resumes each ticket from where it stopped rather than starting it over.
- SC-5: Several unblocked tickets can be in flight at the same time.

## Scope

**In:**
- IN-1: A loop that starts from a ticket labelled `ready-for-agent` and ends with the ticket's work merged into its feature's branch, or with the ticket escalated to the operator.
- IN-3: Answering an escalation: the operator's answer sends the ticket back into the loop, which carries on with it.
- IN-4: Running several unblocked tickets at the same time.
- IN-5: Resuming tickets after a run stops partway.
- IN-6: A view-only dashboard showing every ticket's current stage and its cost, and, for a ticket the loop has held, its documents from each step.

**Out:**
- OUT-1: Writing a spec inside the loop. The ticket, already written by devloop's spec and tickets skills, is the spec.
- OUT-2: Merging a feature branch into main. The operator does that merge; it plays the part that accepting and merging a pull request plays on GitHub.
- OUT-4: Controls on the dashboard, such as starting runs or answering escalations from it.
- OUT-5: Cost totals per feature; cost is shown per ticket only.
- OUT-6: Dashboard readers other than the operator.

## Decisions already made

- DM-1: The loop keeps an intake step even though tickets arrive fully specified, because intake decides each ticket's risk and which reviews it gets, which the rest of the loop needs to work.
- DM-2: The loop works against devloop's local markdown tracker (tickets under `.devloop/features/<feature>/tickets/`), not GitHub.
- DM-3: A feature usually spans several tickets. Each ticket's work lands in its feature's branch, and the feature branch is left for the operator's final merge into main.
- DM-4: The loop and dashboard take inspiration from the zazencodes software factory (<https://github.com/zazencodes/zazencodes-season-3/tree/main/src/software-factory-claude-code-v2>).

## Open questions

- OQ-1: Which of the zazencodes factory's other roles and steps devloop keeps, such as its reviewers and how they are chosen, its approver, and its checks gate.
- OQ-2: How devloop's ticket states (`open`, `claimed`, `done`, `wontfix`) grow to cover a ticket's stages while in flight and its escalation.
- OQ-3: How a ticket's cost is measured. The zazencodes factory reads Claude Code's transcripts, which are not a documented interface.
- OQ-4: Where the loop's deterministic parts live. The in-progress Go command-line tool (CLI), `.devloop/features/devloop-cli-scaffold/`, is one candidate.
