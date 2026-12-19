# Ticket template

The tickets skill writes one ticket per slice. A ticket is **ready** when an implementer with a fresh context window can build it test-first from the ticket and the documents it links, without asking anyone about anything the operator or another program would observe. Everything else is the implementer's call, recorded in the Build record. Every section below exists to make that true.

Use the local header when the configured tracker is local files, and the issue header for a real issue tracker. The body is the same for both.

<local-ticket-template>

```markdown
---
status: open
author: <the user's name>
labels: [ready-for-agent]
blocked_by: ["01", "03"]
created: <YYYY-MM-DD>
---

# <NN>: <Ticket title>

<body>
```

The YAML front matter is the ticket's machine-readable metadata; other skills and agents read it to find the frontier, so keep it valid YAML and put nothing but these fields in it:

- `status`: `open` for every new ticket. The full lifecycle is in the tracker doc.
- `author`: the user's name as your steering files (CLAUDE.md, AGENTS.md and what they import) give it. If they don't name the user, ask once rather than guessing.
- `labels`: a YAML list of ticket label strings; `[]` when there are none.
- `blocked_by`: a YAML list of the blocking tickets' numbers, quoted and zero-padded so they match the filenames (`["01", "03"]`); `[]` when the ticket can start immediately.
- `created`: today's date.

The ticket's number and title live only in the filename and the `#` heading, never in the front matter as well, so they cannot drift apart.

</local-ticket-template>

<issue-template>

```markdown
## Parent

The parent issue's title followed by its reference on the tracker.

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

<body>
```

</issue-template>

<body-template>

```markdown
## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

## Acceptance criteria

- [ ] Given <starting state>, when <action>, then <exact observable result>
- [ ] Given …, when …, then …

## Seams

- <public interface the tests drive>: what tests at this seam catch; what they miss.

## Test boundaries

- Real: <dependencies the tests run for real, e.g. a temporary directory, a test database>
- Faked: <system boundaries replaced in tests, and with what>

## Constraints

- <glossary terms this ticket relies on, and links to the ADRs that bind it>

## Decisions

- <each question raised in ticket review, and the user's answer>
```

</body-template>

What each body section must hold:

- **Acceptance criteria** are worked examples: a concrete starting state, a concrete action, and the exact result (output text, exit code, file contents, status). The implementer's tests take their expected values from here, so "shows recent items" is not a criterion; "given 12 notes, `list` prints the 10 newest, newest first" is.
- **Defaults.** Unless a criterion says otherwise: stderr is empty; no request is sent to another service; no file, database row or other stored state changes; and in a UI, the URL, the browser history and every part of the page the criterion doesn't name stay as they were. A criterion states only what differs from these, plus its primary result.
- **Changes an action names: state once, then implied.** An action whose purpose is to create, change or delete something (a `POST`, `PATCH` or `DELETE`, a command such as `add` or `rm`, a UI save or delete) changes stored state, and in a UI sends requests, despite the defaults. For each such action, at least one criterion of the ticket shows that change exactly: the stored state afterwards, through a follow-up read (`GET /api/lists` then returns …), and in a UI the requests recorded. Every other criterion of that action that succeeds implies the same kind of change for its own values and needn't restate it. A criterion of that action that fails implies no change, as the defaults say. Any change beyond the one the action names (a delete that also removes child rows, a refetch, a change elsewhere) is always stated.
- **Primary result**, by the seam the criterion drives: for a command, its stdout and exit code; for a request, the status and the body, and the media type when no shared-context line fixes it; for a function, its return value or the error it throws; for a UI action, what is shown afterwards.
- **Shared context.** A line before the first criterion may fix a starting state, fixture or value that every criterion uses ("Every criterion starts from a freshly migrated database whose only row is …", "Success bodies are `application/json`"). Criteria then don't repeat it.
- **By reference.** A criterion may give an exact value by naming where it is fixed instead of quoting it, when that fixes it exactly: a spec line or table row, another criterion of this ticket, or a named tool's default output for inputs this ticket defines ("commander 15's default help for the commands and options above").
- **Writer's checklist**, run over every criterion before a draft is done:
  - It names the exact action: the command with its arguments, the request, the function call.
  - Its starting state uses literal values: file contents, ids, timestamps, environment. A placeholder like `<created>` becomes a fixed value the test sets, with the clock or source of randomness faked to produce it.
  - It states the whole result: the primary result for its seam, and everything that differs from the defaults (any stderr, any request sent, any state that changes, any URL or history change), each exactly or by an exact reference. The change a create, change or delete names is shown in full by one criterion per action and implied in the rest.
  - Every message and error case follows the source's Conventions; one the Conventions don't cover is a question for review, not a choice to make here.
- **Seams** name the public interfaces the tests drive (a command, an endpoint, an exported function), never files. Carry them down from the spec's testing decisions when it has them. The implementer tests only at these seams.
- **Test boundaries** say which dependencies run for real and which are faked. Fake only at system boundaries (external APIs, time, randomness); say so explicitly for the judgement calls (database, file system).
- **Constraints** link the rules the build must respect. Every value the operator or another program observes (output, message, exit or status code, wire format, file contents) is decided here or in the criteria, never left for the build. An internal interface that later tickets build on is defined by the earliest ticket that builds it, recorded in that ticket's Build record, and followed by the tickets after it. When another ticket changes behaviour this ticket's criteria test, or this ticket changes behaviour an earlier ticket tests, name that ticket and the criterion here, in both tickets.
- **Decisions** hold what the user settled during ticket review, in the user's terms. Written before the ticket is published; the implementer treats it as settled.

In either form, avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Build record

The implementer appends a `## Build record` section while building; the ticket writer never fills it. On local files, append it to the ticket file; on a real tracker, post it as a comment headed `## Build record`. It holds:

- **Calls**: each case the ticket didn't cover that the implementer decided, with the spec rule or ADR it decided under, including any internal interface later tickets will build on: give its shape, so later implementers can follow it.
- **Review**: each pre-commit review round: the findings, and for every finding the implementer rejected, the finding and the reason. A finding rejected again in a later round is recorded again.
