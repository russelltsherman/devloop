# Issue tracker: Local Markdown

Issues and specs for this repo live as markdown files in `.devloop/features/`.

## Conventions

- One feature per directory: `.devloop/features/<feature-slug>/`
- The spec is `.devloop/features/<feature-slug>/SPEC.md`
- Implementation issues are one file per ticket at `.devloop/features/<feature-slug>/tickets/<NN>-<slug>.md`, numbered from `01`, never a single combined tickets file
- Each ticket file opens with YAML front matter holding its metadata (see [Ticket front matter](#ticket-front-matter)); the body follows
- Comments and conversation history append to the bottom of the file under a `## Comments` heading

## Ticket front matter

Implementation tickets, discovery items and fog all start with a YAML front matter block. Agents read it to find the frontier, so keep it valid YAML and edit fields in place rather than adding status lines to the body.

```yaml
---
status: open
author: Jane Doe
labels: [ready-for-agent]
blocked_by: ["01", "03"]
created: 2026-12-03
---
```

| Field        | Value                                                                                                                                                               |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `status`     | One of the statuses below.                                                                                                                                          |
| `author`     | The user's name as the agent's steering files (CLAUDE.md, AGENTS.md and what they import) give it. If they don't name the user, ask once rather than guessing.      |
| `labels`     | YAML list of ticket label strings (see `ticket-labels.md` for the role strings); `[]` when none. Implementation tickets only.                                        |
| `type`       | Discovery items only: `research`, `alignment`, `prototype`, `architecture`, `ui-design` or `task`. Fog has no `type`.                                               |
| `blocked_by` | YAML list of the blocking tickets' numbers in the same directory, quoted and zero-padded to match filenames (`["01", "03"]`); `[]` when none. Discovery items use paths instead (see below). |
| `created`    | The date the ticket was written, `YYYY-MM-DD`.                                                                                                                      |

The number and title live only in the filename and the `#` heading, never in the front matter too, so they cannot drift apart.

### Statuses

Both kinds of ticket share one lifecycle:

| Status    | Meaning                                                                                       |
| --------- | --------------------------------------------------------------------------------------------- |
| `open`    | Not started. Every new ticket starts here.                                                    |
| `claimed` | A session has taken it. Set and save this before doing any work, so parallel sessions skip it. |
| `done`    | Finished: acceptance criteria met, or (discovery item) the answer is recorded.               |
| `wontfix` | Will not be actioned, including discovery items ruled out of scope.                           |

A ticket is **unblocked** when every ticket in its `blocked_by` is `done`. A `wontfix` blocker does not unblock it: the dependent ticket stays off the frontier until someone rewires or drops the edge, because work that depended on something never built usually needs rethinking.

Triage (`needs-triage`, `ready-for-agent`, …) is recorded in `labels`, not in `status`.

## When a skill says "publish to the issue tracker"

Create a new file under `.devloop/features/<feature-slug>/` (creating the directory if needed).

## When a skill says "fetch the relevant ticket"

Read the file at the referenced path. The user will normally pass the path or the issue number directly.

## When a skill says "close" a ticket

Set its `status` to `done` (or `wontfix` if it will not be actioned) and save.

## Discovery operations

Used by `/devloop:discover`. Each discovery lives in its feature's folder under `.devloop/features/`, beside its brief; the discovery, each item and each fog patch is a file. A child discovery is a feature of its own: its folder sits beside its parent's, not inside it, and its `discovery.md` names its parent:

```
.devloop/features/<slug>/
  INTENT.md                 # the brief, written by intent (a stub child discovery has none until it is chartered)
  discovery.md              # the discovery body
  items/NN-<slug>.md
  fog/NN-<slug>.md
```

- **Ensure labels**: nothing to create. An item's `type` field stands in for its `discover:<type>` label, and the folders stand in for `discover:discovery` and `discover:fog`.
- **Discovery**: `discovery.md`, holding the body from the template. Front matter: `status` (`open`), `created`, and for a child discovery `parent` (the parent's folder name).
- **Item**: `items/NN-<slug>.md` in its discovery's folder, numbered from `01` within that folder. Front matter: `status`, `author`, `type`, `blocked_by`, `created`; no `labels`. `type` is `research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task`.
- **Fog**: `fog/NN-<slug>.md` in its discovery's folder. Front matter: `status`, `author`, `created`. Never claimed.
- **Blocking**: `blocked_by` lists blockers as paths relative to `.devloop/features/` (`["notes-tool/items/03-auth-model.md", "notes-web/items/01-routing.md"]`), since a blocker can sit under another discovery. An item is unblocked when every file it lists has `status: done`.
- **Move fog to a child discovery**: move the file into the child's `fog/` (`.devloop/features/<child-slug>/fog/`), renumber it to the next free number there, and update every `blocked_by` and link that named its old path.
- **Frontier query**: scan the discovery's `items/` for files whose `status` is `open` and that are unblocked; lowest number first. `fog/` is never on the frontier, and child discoveries are folders of their own, so they are never scanned as part of it.
- **Claim**: set `status: claimed` and save before any work.
- **Resolve**: append the answer under an `## Answer` heading, set `status: done`, then append a context pointer (gist + link) to the discovery's Decisions so far.
- **Graduate fog**: create the items it became, append links to them under an `## Answer` heading in the fog file, and set its `status: done`.
- **Rule out of scope**: set `status: wontfix` and add the one-line entry to the discovery's Out of scope section.
- **Arrive**: append the handoff surface under an `## Arrival` heading in `discovery.md`, and set its `status: done`.
