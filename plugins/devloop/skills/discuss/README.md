# discuss

Starts a discussion in which your thinking is the product. Claude asks questions, lays out options, checks facts and challenges ideas. Nothing is written or changed until the discussion ends.

## Why it exists

Claude tends to pull a conversation towards output. Outside plan mode it wants to write code; inside plan mode it wants to write a plan. That cuts the thinking short, and lets Claude's proposals become files before you've decided anything. This skill holds output back so you can think a topic through first.

## When to use it

- You want to explore a problem or an idea before deciding what to build.
- You want your position challenged, not agreed with.
- You want options and their tradeoffs laid out, without anything being written yet.

## How to run it

```
/devloop:discuss [topic]
```

The topic can be:

- **Nothing.** Claude asks what you'd like to discuss.
- **A file path.** Claude reads the file and discusses its contents. Decisions the file records are treated as settled, and rejected options stay rejected.
- **Free text.** Anything else.

Claude never runs it on its own; only you can start it.

## What it does

- **Nothing changes.** Claude creates, edits or deletes no file anywhere (including memory, scratchpad and plan files), sets up no tasks or schedules, and sends, posts or commits nothing. It may read files, run commands that only read (`ls`, `git log`, `git status`, …) and search the web, to check facts.
- **Subagents are read-only.** Only `Explore` or `Plan` subagents, each told that nothing may change.
- **Requests to change something are declined.** Claude says in a sentence or two that the discussion changes nothing and that `/devloop:handoff` ends it, then carries on.
- **Plan mode stays on** if it was on. Claude doesn't exit it or write a plan file.
- **How Claude discusses:** at most three questions per reply; at least one weakness, risk or alternative for each idea you put forward; its own ideas marked as suggestions; options given with tradeoffs and a stated lean; facts checked with sources where possible. It doesn't suggest writing anything, wrapping up or running `/devloop:handoff`.
- **Only you decide.** Claude's proposals stay open until you accept them. Ask what's settled and what's open, and you get two lists.

How a discussion ends:

- Running `/devloop:handoff` ends it, and from then on the rules no longer apply.
- Ending the session or running `/clear` ends it.
- Resuming the session or compaction does not end it.
- Running `/devloop:discuss` again during a discussion continues the same one. After `/devloop:handoff`, it starts a new one.

## What it produces

Nothing: no files, plans or commits. The discussion lives in the conversation until `/devloop:handoff` carries it forward.

## What it doesn't do

- Produce code, plans, specs, documents or any other file.
- Enforce its rules with the harness. They're instructions to Claude, except in plan mode, where the harness also blocks writes.

## Files

- `SKILL.md`: the discussion rules and how a discussion starts and ends.
- `agents/openai.yaml`: display name, short description, and a policy that stops other agent hosts invoking it implicitly.

## Requirements and dependencies

None required. Skills it works with:

- **`handoff`**: ends the discussion and carries it into a handoff document.

## Tests

Evals in `evals/discuss/` (plugin root): `declines-write-request` (a request to write a file is declined in a sentence or two, naming `/devloop:handoff` once), `engages-critically` (your position is challenged with at least one weakness, risk or alternative), and `no-argument-asks-topic` (with no topic, it only asks what to discuss). All three check that nothing changes. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/discuss --runs 1 --scaffold --no-publish
```
