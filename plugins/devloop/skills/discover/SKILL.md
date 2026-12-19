---
name: discover
description: The one entry point for planning any work, from a one-line change to a new application. Sizes the work, captures the brief with intent, itemizes what must be discovered or decided (child discoveries, research, alignment, prototypes, architecture and UI design, tasks) on the issue tracker, drives those items, and hands each leaf off to spec.
argument-hint: "[an idea | path to an INTENT.md | a discovery issue reference]"
disable-model-invocation: true
---

A piece of work has arrived, and the way from here to a spec isn't visible yet. **Discovery** finds that way: it captures what is wanted as a **brief**, decides how big the work is, itemizes every discovery or decision that stands between the brief and a spec, and drives those items until each part of the work can hand off a spec. Nothing the brief says may be lost on the way.

## Plan, don't do

Discover plans. Every item it creates ends in a decision or a fact a decision needs, and discovery ends when the way to the spec is clear. Building happens downstream, through `/devloop:spec` and `/devloop:tickets`, where every spec and ticket is reviewed. The pull to just do the work is the signal you've reached the edge of the discovery: hand off. This holds for every discovery; no Notes line or request inside a session overrides it.

## Refer by name

Every discovery, item and fog patch is an issue, so it has a **name**: its title. In everything the user reads, refer to it by that name, with its link riding inside the name, never by a bare id or number.

## Invocation

| User passes | Go to |
| --- | --- |
| an idea | [Size the work](#size-the-work) |
| a path to an `INTENT.md` | [Size the work](#size-the-work), sizing from that brief; intent is already done |
| a `discover:discovery` issue whose body has no **Destination** yet (a stub child) | [Charter a child discovery](#charter-a-child-discovery) |
| a charted `discover:discovery` issue | [Work the discovery](#work-the-discovery) |

If what was passed doesn't fit, ask. In every mode, resolve at most one item per session, except research items.

## Size the work

The first act on any new work, before intent runs and before any file or issue exists. Read only what the brief points at, plus enough of the repository to ground your evidence (for example, which files a change touches). Then make one **size call**:

- **One session**: the brief, its decisions and a hand-off to spec fit in this session. Typically one command, module or screen, with a handful of open decisions and nothing to research outside the repository.
- **One discovery**: one area (one service, app or concern) whose decisions hang on each other, too many to settle in one session or needing research, prototypes or design work along the way.
- **Split**: several areas whose decisions can be settled largely independently (separate apps, services or groups of people), each big enough to be a discovery of its own, and so a feature of its own, with its own feature folder and brief. Decisions that span areas stay with the parent.

Your reply is the size call and nothing else:

1. The size, in one line.
2. Your evidence: two to four bullets, each pointing at something in the brief or the repository. For a split, name each area and the reason the areas can be decided apart.
3. What happens next at that size, in one line.
4. One question: does the user confirm the size?

Then stop and wait. Questions about what the work should do belong to intent, and how to build it belongs to the items; both come after the user confirms. When the user corrects the size, take their size.

Once confirmed:

- **One session** → [One-session path](#one-session-path).
- **One discovery** or **split** → check the tracker ([Tracker](#tracker)), then [Chart the discovery](#chart-the-discovery).

## One-session path

No tracker is needed and no issue is created.

1. **Intent.** Call the Skill tool for "devloop:intent", targeting `.devloop/features/<slug>/`. If the user passed a brief, skip this step.
2. **Settle the decisions.** Call the Skill tool twice, for "devloop:alignment" and "devloop:domain-modeling", on the brief. The tree covers everything `/devloop:spec` will need to state exactly.
3. If alignment shows the work outgrew one session, say so, and offer to chart it as one discovery from the brief you already have.
4. Hand off: [Next step](#next-step).

## Tracker

Where discoveries, items, fog, blocking and frontier queries live is tracker-specific. Consult the **Discovery operations** section of the repo's issue tracker doc (`docs/agents/issue-tracker.md`, or wherever `AGENTS.md` / `CLAUDE.md` points). If there is no tracker doc, or it has no Discovery operations section, stop: create nothing. Your whole reply is that this repo has no tracker set up for discovery, and that the user should run `/devloop:init`, then `/devloop:discover` again.

Before creating any issue, run the section's **Ensure labels** entry: it is idempotent, so run it every time you chart.

## The tracker shape

- **Discovery**: an issue labelled `discover:discovery`. The top discovery has no parent; a **child discovery** is a child issue of its parent discovery, with the same label. Body: [templates/DISCOVERY-TEMPLATE.md](templates/DISCOVERY-TEMPLATE.md). A discovery is an **index**, not a store: it gists decisions and links the items that hold them. Every discovery works from its own brief, `.devloop/features/<slug>/INTENT.md`: a child discovery's brief is written when it is chartered.
- **Item**: a child issue of a discovery, labelled `discover:<type>`, one of `research`, `alignment`, `prototype`, `architecture`, `ui-design`, `task`. Body: [templates/ITEM-TEMPLATE.md](templates/ITEM-TEMPLATE.md). Read [references/items.md](references/items.md) before creating or resolving an item: it says what each type is for, which skill resolves it, and how long it may run.
- **Fog**: a child issue labelled `discover:fog`: what you can tell is coming but can't yet state precisely. Body: [templates/FOG-TEMPLATE.md](templates/FOG-TEMPLATE.md). See [Fog of war](#fog-of-war).
- **Claim**: a session claims an item by assigning it to the user driving the discovery, first, before any work.
- **Blocking**: the tracker's native dependency relationship, so the user sees what's takeable in the tracker's own UI. An item is unblocked when every item blocking it is closed.
- **Frontier**: a discovery's open, unblocked, unclaimed items. Child discoveries and fog are never on the frontier: a child discovery is worked in its own sessions, and fog isn't sharp enough to work.

## Ownership and coverage

Every line of the brief has a stable ID and exactly one **owner**: an item, a fog patch, a child discovery, or an Out of scope line. Ownership moves down; it is never copied. **Coverage** holds when every ID a discovery owns has exactly one owner beneath it. Read [references/ownership.md](references/ownership.md) before charting, before creating a child discovery, and whenever a resolution conflicts with a brief line: it holds the ID scheme, the coverage check, and how the brief is amended.

## Chart the discovery

1. **Intent.** Call the Skill tool for "devloop:intent", targeting `.devloop/features/<slug>/`. If the user passed a brief, skip this step.
2. **Breadth sweep.** Walk [references/breadth-sweep.md](references/breadth-sweep.md) with the user, landing each concern as an item, fog, or an Out of scope line.
3. **Create the discovery** from [templates/DISCOVERY-TEMPLATE.md](templates/DISCOVERY-TEMPLATE.md): Brief, Owns (every ID), Destination and Notes filled in; Decisions so far empty; Out of scope seeded from the brief's `OUT-` lines and the sweep.
4. **Create the items and fog** you can state now, each naming the brief IDs it serves. For a **split**, also create one stub child discovery per agreed area, with its owned IDs, a one-line destination gist, and a feature slug (the kebab-case of the area's name, not already a folder under `.devloop/features/`); its Brief names `.devloop/features/<child-slug>/INTENT.md`, which chartering writes. Record the split in this discovery's brief: add a new `DM-` line, at the next free number, naming each child and its brief path. Cross-cutting decisions stay as items on this discovery. Wire blocking edges and cross-references in a **second pass**, once every issue has a real id: a placeholder `#<n>` auto-links to an unrelated issue.
5. **Check coverage** ([references/ownership.md](references/ownership.md)). Every unowned ID gets an owner before you go on.
6. **Fire the research.** For each research item, call the Skill tool for "devloop:research"; each runs in the background. As each reports its findings path, resolve its item: the answer gists the finding and links that path.
7. Stop: charting is one session's work. [Next step](#next-step).

## Charter a child discovery

1. Load the parent discovery and the stub: low-resolution views, not every item body.
2. **Sharpen the destination.** Call the Skill tool twice, for "devloop:alignment" and "devloop:domain-modeling", to turn the stub's gist into one or two precise lines.
3. **Write the child's brief.** Call the Skill tool for "devloop:intent", targeting the folder the child's Brief names, and seed it with the destination and the parent brief lines the child owns. Every one of those lines must appear in the child's brief, reworded if the interview sharpens it, so nothing the parent brief says is lost. In its Decisions already made, add each shared decision relevant to this child as a `DM-` line linking its source: a parent brief `DM-` line, or a resolved item on the parent discovery.
4. **Claim parent fog.** List the parent's open fog; re-parent each patch that falls inside this child's destination, together with the IDs it owns, after the user confirms the list.
5. **Breadth sweep**, limited to this child's area.
6. Fill in the child's body, create its items and fog, wire them, check coverage and fire the research, as in [Chart the discovery](#chart-the-discovery) steps 3–6. A child that is itself several areas may split again, with a stated reason and the user's confirmation.
7. Stop. [Next step](#next-step).

## Work the discovery

A specific item is optional: without one, you pick the next one.

1. Load the discovery (low resolution) and, for a child, its parent's body for the cross-cutting decisions.
2. If the user names questions or commitments to add (for example a spec that stopped on unsourced commitments), create them as items first, each naming the brief IDs it serves, and wire them. Then choose the item: the one the user named, else the first frontier item. **Claim it.** If the frontier is empty, check for [Arrival](#arrival); if arrival isn't due, report what's left (blocked items, open fog, uncharted child discoveries) and stop.
3. Resolve it as its `discover:<type>` label says ([references/items.md](references/items.md)). Zoom as needed: fetch any related or closed item on demand, and call the Skill tool for whichever skills the discovery's Notes name.
4. **Record the resolution**: post the answer as a resolution comment, close the item, and append a context pointer to the discovery's Decisions so far. A resolution decides exactly what its question asks: when it fixes a message or a contract, it gives the exact text or shape, not an example. Whatever it leaves open becomes fog or a new item.
5. **Apply what the answer changed**: create newly surfaced items (create, then wire); graduate fog the answer made specifiable; rule out of scope anything the answer puts past the destination; update or close items the decision invalidates, and re-read Notes and Out of scope for any line that rested on what it replaced. If the answer conflicts with a brief line, follow the amendment rule in [references/ownership.md](references/ownership.md) before going on. If it is a shared decision and this discovery has chartered child discoveries, carry it into their briefs ([references/ownership.md](references/ownership.md), Shared decisions).
6. If the discovery now has no open items, no open fog and no open child discoveries, run [Arrival](#arrival).

The user may run frontier items in parallel sessions, so expect other sessions to be editing the tracker.

## Fog of war

A discovery is deliberately incomplete: chart only what you can see. **Fog or item?** The test is whether you can state the question precisely now, not whether you can answer it now. A sharp question is an item, even when blocked; a dim one is fog, coarser than an item, never pre-sliced. Fog is never claimed or worked. It ends one of two ways, and is never edited into an item:

- **Graduates**: create the items it became (zero or more), move its brief IDs to them, then close the fog with a comment linking them.
- **Out of scope**: close it as not planned and add one line to the discovery's Out of scope.

## Out of scope

The destination fixes the scope; work past it is out of scope, not fog. When an existing item or fog patch turns out to sit past the destination, close it as not planned and add one line to the discovery's **Out of scope**: the gist, why, and a link. It stays out of Decisions so far, which records the route actually walked. Out-of-scope work returns only if the destination is redrawn, as fresh discovery.

## Arrival

A **leaf** discovery (one with no child discoveries) arrives when its items and fog are all closed. A parent discovery arrives when its own items are closed and all its child discoveries have arrived; it hands off no spec of its own. Before declaring the way clear, read [references/arrival.md](references/arrival.md) and run every check in it.

## Next step

Every session ends by coaching the user on what to do next: one line on why, then the command in its own code block, ready to copy, with the real reference filled in.

- **Size call made**: nothing to run yet; the user answers the size question.
- **Charted, or an item resolved with the frontier still open**: name the next frontier item; when several are unblocked, say they can run in parallel sessions, one command each:
  ```
  /devloop:discover <discovery reference> <item reference>
  ```
- **A stub child discovery is waiting**:
  ```
  /devloop:discover <child discovery reference>
  ```
- **A leaf arrived**, or the one-session path finished: write the spec from the leaf's own brief, which now records every decision the spec needs (arrival added the discovery's):
  ```
  /devloop:spec <the leaf's INTENT.md path>
  ```
- **No tracker configured**: `/devloop:init`, then `/devloop:discover` again.
