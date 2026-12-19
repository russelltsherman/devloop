# discover

The one entry point for planning any piece of work, from a one-line change to an entirely new application. It sizes the work, captures what is wanted as a brief with `intent`, itemizes everything that must be discovered or decided before a spec can be written, drives those items one session at a time, and hands each part of the work off to `spec`.

## Why it exists

discover makes one size call per piece of work, handles one-session changes without a tracker, splits large work into child discoveries to any depth, and tracks every line of the brief to an owner so nothing the brief says is lost on the way to the spec.

## When to use it

- You have an idea, small or large, and want to get from it to a spec.
- You have an `INTENT.md` and want to plan from it.
- You are continuing a discovery on the tracker: working its next item, or chartering a child discovery.

It ends at the hand-off to `spec`. For turning a spec into tickets, use `tickets`.

## How to run it

```
/devloop:discover <an idea | path to an INTENT.md | a discovery issue reference> [item reference]
```

Claude never runs it on its own; only you can start it. `design-architecture` recommends it for designs too big for one session.

## What it does

1. **Sizes the work** from the opening brief: one session, one discovery, or a split into child discoveries. It gives its evidence and waits for you to confirm.
2. **One session**: runs `intent`, settles the decisions with `alignment` and `domain-modeling` in the same session, and hands off to `spec`. No tracker is needed.
3. **One discovery or a split**: checks the tracker, runs `intent`, walks a breadth sweep of concerns with you, creates the discovery, its items and fog on the tracker, checks that every brief line has an owner, and starts research in the background.
4. **Works the discovery** on later runs: claims the next unblocked item and resolves it with the skill its type names, one item per session (research excepted).
5. **Arrives** when a leaf discovery has nothing open: re-checks coverage and premises, traces everything the spec must state exactly to a decision, and hands off to `spec`.

## What it produces

- `.devloop/features/<slug>/INTENT.md`: the brief, written by `intent`. A split gives each child discovery its own feature folder and brief, written when the child is chartered, and records the split in the parent brief.
- On the tracker (charted work only): a `discover:discovery` issue, child items labelled `discover:<type>`, fog labelled `discover:fog`, and child discoveries, linked by parent and native blocking.
- Resolution comments on items, and a handoff-surface comment on each discovery that arrives.

## Key terms

- **Discovery**: a tracker issue that indexes one area of work. A child discovery is a discovery under another one.
- **Item**: a question to resolve, typed `research`, `alignment`, `prototype`, `architecture`, `ui-design` or `task`.
- **Fog**: something you can tell is coming but can't yet state precisely.
- **Brief ID**: a stable ID (`SC-1`, `IN-2`, `C-3` ...) on a brief line. Every ID has exactly one owner.
- **Coverage**: every brief ID a discovery owns has exactly one owner beneath it.
- **Leaf**: a discovery with no child discoveries. Each leaf hands off its own spec, from its own brief.

## What it doesn't do

- It doesn't build anything, and nothing overrides that. Task items exist only to unblock decisions.
- It doesn't write the spec. It hands off to `spec`.

## Rules worth knowing

- **The size call comes first, and you confirm it.** No brief, issue or file exists before you do.
- **One item per session**, except research, so each decision gets a fresh session.
- **A split makes features.** Each area of a split is a feature of its own, with its own folder and brief. Shared decisions reach a child through its brief's Decisions already made.
- **The spec works from the brief alone.** When a leaf arrives, every decision the spec needs is added to its brief, and the handoff is `/devloop:spec <the leaf's INTENT.md path>`.
- **Existing brief lines change only by amendment.** A decision that conflicts with a brief line stops the session until you choose: amend the brief in place, or reverse the decision.
- **Architecture and UI design items may span sessions.** They close when their skill's run finishes.

## Files

- `SKILL.md`: the modes and steps.
- `references/items.md`: item types, the skill each one hands to, and architecture overflow.
- `references/breadth-sweep.md`: the concern checklist walked when charting.
- `references/ownership.md`: brief IDs, owners, the coverage check, and amending the brief.
- `references/arrival.md`: the checks before a discovery hands off.
- `templates/DISCOVERY-TEMPLATE.md`, `templates/ITEM-TEMPLATE.md`, `templates/FOG-TEMPLATE.md`: issue bodies.
- `agents/openai.yaml`: display metadata.

## Requirements and dependencies

- **An issue tracker with a Discovery operations section** in `docs/agents/issue-tracker.md`, set up by `init`. Needed only for charted work; the one-session path runs without it.
- **intent**: writes the brief. Its template must give brief lines stable IDs.
- **alignment**, **domain-modeling**, **research**, **prototype**, **design-architecture**, **design-uiux**: resolve items by type.
- **spec**: the next step after arrival.

## Tests

Evals in `evals/discover/` (plugin root): `tiny-change-proposes-one-session` (a one-line change gets a one-session size call and nothing is created), `one-area-proposes-charting` (one-area work too big for a session gets one discovery, no split), `multi-area-proposes-split` (several independent areas get a split with a stated reason), `no-tracker-tiny-change-proceeds` (no tracker doesn't block the one-session path). Each checks only the first reply, since an eval case is a single prompt. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/discover --runs 1 --scaffold --no-publish
```
