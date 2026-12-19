# prototype

Builds throwaway code that answers one design question. The question picks the shape: a single shareable HTML file for "does this logic feel right?", or several radically different UI variants on one route for "what should this look like?".

## Why it exists

Some questions look settled on paper and only feel wrong once you push real cases through them. A cheap, concrete artifact lets you (or a designer, PM or domain expert) react to the idea itself. The skill keeps the prototype honest: one question, clearly marked as throwaway, trivial to run, and kept as a record on a side branch instead of rotting in main.

## When to use it

- Checking whether a state model, business rule or data shape holds up under awkward cases.
- Seeing several structurally different layouts for a page or component before committing to one.
- Resolving a prototype item in a `discover` discovery.

Not for production code: no tests, minimal error handling, no abstractions.

## How to run it

```
/devloop:prototype <the design question>
```

Claude can also run it on its own when you want to sanity-check logic or explore what a UI should look like. `discover` calls it for prototype items.

## What it does

1. **Picks a branch** from your prompt and the surrounding code, asking if you're around. If it can't ask, it picks by context (a backend module means logic; a page or component means UI) and states the assumption at the top of the prototype.
2. **Logic branch** (`LOGIC.md`):
   - writes the question at the top of the demo;
   - puts the logic in one pure module (reducer, state machine, pure functions or a class) with no DOM, so it can be lifted into the real code later;
   - builds one self-contained HTML file in domain language: a readable current-state panel, a free-play button per action, and tabbed guided walkthroughs for the happy path, an edge case and something that should be illegal.
3. **UI branch** (`UI.md`):
   - by default, 3 variants (at most 5), structurally different, not recoloured;
   - preferably on an existing page, gated by a `?variant=` search parameter, keeping its real data; a new throwaway route only when nothing can host them;
   - a floating bottom bar to cycle variants (arrow buttons and `←`/`→` keys), updating the URL, hidden in production builds.
4. **Hands it over**: the file, or the URL with its variant keys.
5. **Captures the result** once the question is answered (rule 6 below).

## What it produces

- Logic: one HTML file placed next to the module it prototypes, named so it is obviously a prototype.
- UI: variant components (`VariantA`, `VariantB`, ...), a shared switcher component, and possibly a throwaway route, following the project's routing convention.
- At the end: the validated decision folded into the real code; the prototype committed to a throwaway branch, out of main, with a pointer to it on the implementation issue; and the answer (the verdict and the question it settled) in the issue or a commit.

## Rules worth knowing

- **Throwaway from day one.** Placed near where it will be used, but named so nobody mistakes it for production.
- **Trivial to run.** One task-runner command for UI; a double-click for a logic demo.
- **No persistence by default.** If the question is about a database, it uses a scratch DB or file clearly named for wiping.
- **Surface the state.** The full relevant state is shown after every action or variant switch.
- **Capture it when done.** Main keeps only the validated decision. The prototype goes to a throwaway branch as a primary source.
- **Rewrite when folding in.** A winning UI variant was written without tests; it is rewritten properly, not promoted as-is.

## Files

- `SKILL.md`: choosing the branch and the rules for both.
- `LOGIC.md`: the logic branch: the pure module, the HTML layout, walkthroughs and anti-patterns.
- `UI.md`: the UI branch: the two placements, variant rules, the switcher and cleanup.
- `agents/openai.yaml`: display name and short description for other agent hosts.

## Requirements and dependencies

- **The project's own task runner, router and component library** for UI prototypes.
- **git**, for the throwaway branch, and an issue to carry the pointer to it.

## Tests

None yet: there is no `evals/prototype/`.
