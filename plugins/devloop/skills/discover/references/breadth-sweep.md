# Breadth sweep

Big efforts fail quietly when a whole concern never gets mentioned. The brief stays on what and why by design, so system concerns are absent from it. The sweep raises each concern with the user so none is skipped by accident. It starts with the people who use the product, because what they do shapes the system: a state exists because someone has to approve something.

- **People and their activities**: who uses this, and what do they do at each point they touch it? Start from the brief's **Who**.
- identity / auth
- data model
- API contract
- client platforms
- **Interaction design / UX**: how each activity is carried out in each client, and how much visual design is in scope
- offline / sync
- deployment / infra
- observability
- testing strategy
- release / versioning
- security / compliance

It is a **prompt list, not a quota**. Each concern lands in exactly one place:

- **Applies, and the question is sharp**: an item.
- **Applies, but still dim**: fog.
- **Ruled irrelevant**: one line in the discovery's Out of scope, with the reason.

Activities are usually sharp early and feed the system decisions, so they come first. Interaction design usually waits on those decisions, so it typically lands as fog first and later graduates into `prototype` or `ui-design` items. Record it as fog even then: unrecorded, it is the concern most likely to vanish.

Add concerns the list misses when the work calls for them. When sweeping a child discovery, limit the sweep to its area; the parent already holds the cross-cutting concerns.
