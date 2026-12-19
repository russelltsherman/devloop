# Intent: devloop CLI scaffold

## Goal

A command-line tool exists that can be run as `devloop` or by its short form `dl`, offers a help subcommand, a placeholder `init` subcommand that only reports it is not implemented, and the default subcommands of the CLI library chosen in DM-5, such as `completion`, and can be built and installed on the local machine in one step. It is the base that deterministic devloop functions will be added to later.

## Why

Devloop steps that are carried out through agent prompts can behave inconsistently from run to run. Operators and agents need repeatable commands that give the same result every time, and this scaffold is the starting point for them.

## Who

- Operators, running devloop functions by hand.
- Agents, calling devloop functions as part of their work.

## Success criteria

- SC-1: After the tool is built and installed on the local machine, both `devloop help` and `dl help` run and print identical usage output.

## Scope

**In:**
- IN-1: The CLI scaffold, invocable as `devloop` and as `dl`.
- IN-2: A help subcommand.
- IN-3: Building the tool and installing it on the local machine in one step.
- IN-4: A placeholder `init` subcommand that reports it is not implemented.
- IN-5: The default subcommands of the CLI library chosen in DM-5, such as `completion`.

**Out:**
- OUT-1: Any devloop function other than help and the CLI library's default subcommands (IN-5); `init` is only a placeholder.
- OUT-2: Release packaging or distribution to other machines.
- OUT-3: Continuous integration (CI) for this tool.

## Constraints

- C-1: The build and install must work on macOS; other operating systems are not required for now.

## Decisions already made

- DM-1: The tool is written in Go.
- DM-2: It lives in `apps/cli` in this repository.
- DM-3: The base command is named `devloop`, with `dl` as its short form.
- DM-4: Building and installing is done through a make target.
- DM-5: The CLI is built with Cobra, and Cobra's default behaviour is accepted throughout (operator's preference).
- DM-6: The placeholder `init` exists so that Cobra provides its default help command, which Cobra adds only when another subcommand exists.

## Open questions

None.
