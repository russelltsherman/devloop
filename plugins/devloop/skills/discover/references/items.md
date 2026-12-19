# Item types

Every item is **HITL** (human in the loop: resolved only through a live exchange with the user, who speaks for themselves) or **AFK** (the agent alone). The agent never stands in for the user's side of a HITL item: an alignment session that answers its own questions has broken it.

| Type | Mode | Resolved by | Length |
| --- | --- | --- | --- |
| `research` | AFK | Skill tool, "devloop:research" | one session |
| `alignment` | HITL | Skill tool, "devloop:alignment" and "devloop:domain-modeling" | one session |
| `prototype` | HITL | Skill tool, "devloop:prototype" | one session |
| `architecture` | HITL | Skill tool, "devloop:design-architecture" | one run of that skill, which may span sessions |
| `ui-design` | HITL | Skill tool, "devloop:design-uiux" | one run of that skill, which may span sessions |
| `task` | HITL or AFK | the agent where it can; otherwise a precise checklist for the user | one session |

- **research**: surface a fact a decision waits on, from documentation, third-party APIs or knowledge outside the working directory. The skill runs in the background and reports a findings path; the answer gists the finding and links that path.
- **alignment**: a decision settled in conversation. The default type.
- **prototype**: when "how should it look" or "how should it behave" is the question. The answer links the prototype as an asset.
- **architecture**: a system design question: requirements, quality goals, building blocks, patterns. design-architecture records its result in `docs/architecture/`; the answer links what it wrote.
- **ui-design**: a product or feature's requirements → UX → UI work. design-uiux writes its own briefs and design system; the answer links them.
- **task**: manual work that must happen before a decision can be made (signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen). The one type that does rather than decides, and it earns its place by unblocking a decision, never by delivering the destination. The answer records what was done and any facts later items depend on.

## Items that span sessions

An `architecture` or `ui-design` item covers one whole run of its skill and closes only when that run finishes. Between sessions it stays open and claimed; the next session resumes the skill from the files it has written.

## Architecture overflow

When design-architecture judges the design too big for one session, it stops expanding. Turn its remaining open decisions into new items under the **same parent discovery**, move the overflowing item's brief IDs to those new items, wire them, and close the overflowing item with a comment linking them and the docs it wrote.
