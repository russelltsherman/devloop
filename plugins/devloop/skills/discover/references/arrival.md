# Arrival

An empty frontier means every item charted is resolved, not that the destination is decided: the discovery may never have charted part of it. Before declaring the way clear, run every check below.

1. **Coverage.** Run the coverage check ([ownership.md](ownership.md)). For a leaf, trace each `SC-` line it owns to the decisions that make it checkable.
2. **Re-check the premises.** Read Notes and Out of scope against Decisions so far. Flag every line that cites an ADR, item or assumption a later decision superseded or changed. Each flagged line is either still true, rewritten to say why, or back in scope as fog or an item.
3. **Trace the handoff surface** (leaf only). List what `/devloop:spec` will have to state exactly: each command or interface, its inputs and outputs, its messages and error cases, and the cross-cutting conventions. Trace each to the decision that settles it: a resolved item, an accepted ADR, or a parent discovery's cross-cutting decision. A resolution that leaves the item for "the spec" to settle, or gives its text only as an example, settles nothing: make it an item. When Out of scope hands part of the surface to a sibling discovery, name it, and say which spec has to be written first.
4. **Arrive.** Only when coverage holds, every flagged premise is resolved and every surface item traces to a decision:
   - for a leaf, record each decision that settles a surface item in its brief, since the brief is what the spec works from: a new `DM-` line, at the next free number, for each one not already a brief line, linking the item, ADR or parent decision that holds it;
   - record the handoff surface, each item with the decision that settles it, on the discovery and close it, with the tracker's **Arrive** operation;
   - add a context pointer to the parent discovery's Decisions so far, if there is a parent;
   - tell the user the way is clear and hand them the surface list.

   Otherwise the new items are the frontier; carry on in the next session.

A parent discovery runs checks 1, 2 and 4 when its own items are closed and all its child discoveries have arrived. It hands off no spec: its cross-cutting decisions reach each leaf spec through the Decisions already made in the child briefs.
