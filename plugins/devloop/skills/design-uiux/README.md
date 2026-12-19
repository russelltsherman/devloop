# design-uiux

Takes a product idea from requirements to finished UI in three phases: requirements, then UX discovery, then UI. Claude interviews you, generates the options, compares them and writes everything up; you make every decision. It is adapted from Jad's UX/UI workflow skill at AI Tooltip ([guide](https://aitooltip.com/uxui-skill)).

## Why it exists

Asking an AI for a design straight away gets you its first idea, built on requirements nobody checked. This skill splits the work so the AI does the manual work, not the critical thinking: each phase goes wide before it narrows, every option is laid out with a recommendation, and nothing moves on until you pick. Phases 1 and 2 are the double diamond (find the right problem, then the right solution); phase 3 runs a smaller diamond with the rule of three.

## When to use it

- Starting a new product, app, website or feature from scratch, and you want requirements, UX and UI designed with you.
- Resuming that work: `requirements.md`, `design-brief.md` or `ui-progress.md` already exists.
- Resolving a `ui-design` item in a `discover` discovery.

## How to run it

```
/devloop:design-uiux [what you want to build, or a phase to jump to, such as ui]
```

You can also describe what you want to build, for example "I want to build an app for an independent climbing gym where members book sessions and classes". Claude can also run it on its own when you want to start a new project or design something from scratch, or ask for a "UX/UI workflow", "design workflow", "double diamond" or "requirements to UI". `discover` calls it for `ui-design` items.

## What it does

1. **Finds the design directory**: the repo root, or in a monorepo the subproject that holds the interface (for example `frontend/`). You confirm it before anything is written. When resuming, the directory that already holds workflow files is the one.
2. **Picks where to start**: a phase you named, or the first phase whose input exists (`ui-progress.md` → back into phase 3 at its round, `design-brief.md` → phase 3, `requirements.md` → phase 2, none → phase 1). When resuming, it says what it found and waits for a yes.
3. **Phase 1, requirements**: interviews you in short rounds, each question with options and a recommended answer, then runs a blind-spot round, a coverage check and an assumptions sign-off. It frames the problem for you to confirm, then writes `requirements.md`.
4. **Phase 2, UX discovery**: plays back the problem framing for you to confirm, generates three genuinely different solution concepts and compares them against your requirements. You pick one, and it is mapped into a journey, user flows, a screen inventory and a hero screen, with no visuals yet.
5. **Phase 3, UI**: on a Claude Design canvas, three directions for the hero screen, you pick one, then three variations of it, you pick the winner. Then a critique, a design system, and the rest of the screens. Each round is a row of three on the canvas, with your picks marked.
6. **Between phases**: saves the phase's output, recaps your decisions in 3–5 bullets, and asks whether to start the next phase or stop. The workflow ends when you approve the phase 3 screens.

Each phase opens with a one-line header saying which phase it is and whether it is widening or narrowing. Claude reads only the instruction file for the phase it is in.

## What it produces

All in the design directory:

- `requirements.md` (phase 1).
- `ux-brief.md`, including the rejected concepts and why they lost, and `design-brief.md`, a self-contained handoff for the UI phase (phase 2).
- `ui-progress.md` (phase 3): the canvas link, the design system link, the current round, and every pick with its reason.
- A Claude Design canvas holding every round, and a design system artifact. Without Design artifacts, HTML files instead (`designs/round-1/...`, winners in `designs/final/`) and `design-system.md` plus a token file.

If Claude can't write files, it gives each one as a complete markdown file to download.

## What it doesn't do

- Pick for you. It recommends with reasons, and waits at every checkpoint.
- Show screens, layouts or visuals before phase 3. A new feature raised after phase 1 is noted and offered for `requirements.md`, never slipped in.
- Implement the design in code.

## Rules worth knowing

- **The files are the save points.** Stop after any phase and continue in a new conversation; the skill picks up from the files that exist.
- **A default design system changes round 1.** If you have one set as default, the canvas uses it, so the three directions share its colors and type and differ in layout, density, hierarchy and signature instead. Ask it to design without your system for the full range.

## Files

- `SKILL.md`: ground rules, the design directory, where to start, phase headers, and the stops between phases.
- `phases/1-requirements.md`: the requirements interview and the `requirements.md` template.
- `phases/2-ux-discovery.md`: the three concepts, the journey, flows and screen inventory, and the two briefs.
- `phases/3-ui.md`: the canvas layout, the rule-of-three rounds, the critique, the design system and the remaining screens.
- `LICENSE`: the upstream MIT license. Keep its copyright notice when you change or share the skill.
- `agents/openai.yaml`: display metadata.

## Requirements and dependencies

- **Claude Design canvases** (Design artifacts) for phase 3. Without them, phase 3 builds HTML files to compare side by side, and follows a frontend design skill's guidance if one is available.
- **Write access to the design directory** to save the phase outputs; otherwise it hands them over as downloadable files.

## Tests

None yet: there is no `evals/design-uiux/`.
