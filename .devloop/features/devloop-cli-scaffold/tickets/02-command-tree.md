---
status: open
author: Russell Sherman
labels: [ready-for-agent]
blocked_by: ["01"]
created: 2026-12-18
---

# 02: Command tree: help, init, completion and error handling

## What to build

The tool's full command tree as the spec fixes it. `devloop` gains its one subcommand of its own, the placeholder `init`, described as `Initialize devloop (not implemented)`, which does nothing but fail with `init is not implemented` and exit status 1. Because a subcommand now exists, Cobra adds its default `help` command and its `completion` command with `bash`, `fish`, `powershell` and `zsh` subcommands. Help and usage requested by the user (`devloop`, `devloop help`, `devloop help <command>`, `--help`, `-h`) and completion scripts go to stdout. Every error goes to stderr, in Cobra's default format: a line `Error: <message>`, then, for an unknown flag or a failing `init`, the usage of the command that was run; for an unknown subcommand, the line `Run 'devloop --help' for usage.` instead. Errors exit 1; everything else exits 0, including `devloop help bogus`, which prints to stderr. `devloop` and `dl` behave identically, and every message names the tool `devloop`.

Source: `.devloop/features/devloop-cli-scaffold/SPEC.md` (Implementation Decisions: Command tree, The name in output, `init`, Completion; Conventions; Testing Decisions).

## Acceptance criteria

Every criterion runs the `devloop` (or `dl`) installed by the harness from ticket 01 into a temporary `GOBIN`. "The root help" means the block the spec's Conventions quote under "`devloop`, `devloop help`, `dl help`", from `Deterministic devloop commands for operators and agents` to `Use "devloop [command] --help" for more information about a command.`, each line ending in a newline.

- [ ] Given the installed tool, when `devloop` runs with no arguments, then it exits 0 and stdout is exactly the root help.
- [ ] Given the installed tool, when `devloop help` runs, then it exits 0 and stdout is exactly the root help.
- [ ] Given the installed tool, when `dl help` runs, then it exits 0 and its stdout is byte for byte equal to `devloop help`'s (the intent brief's success criterion: both names print identical help).
- [ ] Given the installed tool, when `devloop init` runs, then it exits 1, stdout is empty, and stderr is exactly the block the spec's Conventions quote under "`devloop init`" (`Error: init is not implemented`, then `init`'s usage), followed by one empty line.
- [ ] Given the installed tool, when `devloop init extra words` runs, then its stdout, stderr and exit status are the same as `devloop init`'s in the previous criterion (extra arguments are ignored).
- [ ] Given the installed tool, when each of `devloop help init`, `devloop init --help` and `devloop init -h` runs, then each exits 0 and stdout is exactly the block the spec's Conventions quote under those three commands, from `Initialize devloop (not implemented)` to `  -h, --help   help for init`.
- [ ] Given the installed tool, when `devloop bogus` runs, then it exits 1, stdout is empty, and stderr is exactly `Error: unknown command "bogus" for "devloop"` then `Run 'devloop --help' for usage.`, each line ending in a newline.
- [ ] Given the installed tool, when `devloop --bogus` runs, then it exits 1, stdout is empty, and stderr is the line `Error: unknown flag: --bogus`, then the root help from `Usage:` to its last line, then one empty line.
- [ ] Given the installed tool, when `devloop help bogus` runs, then it exits 0, stdout is empty, and stderr is exactly the block the spec's Conventions quote under `devloop help bogus`, from ``Unknown help topic [`bogus`]`` to `Use "devloop [command] --help" for more information about a command.`.
- [ ] Given the installed tool, when each of `devloop bogus --bogus`, `devloop --bogus=1 bogus` and `devloop --bogus x bogus` runs, then each exits 1 with stdout empty and stderr exactly the same as `devloop bogus`'s.
- [ ] Given the installed tool, when `devloop --bogus bogus` runs, then its stdout, stderr and exit status are exactly the same as `devloop --bogus`'s.
- [ ] Given the installed tool, when `devloop init --bogus` runs, then it exits 1, stdout is empty, and stderr is the line `Error: unknown flag: --bogus`, then `init`'s usage from `Usage:` to `  -h, --help   help for init`, then one empty line.
- [ ] Given the installed tool, when `devloop completion zsh` runs, then it exits 0, stderr is empty, and stdout is Cobra v1.10.2's zsh completion script for the command `devloop`, which contains `compdef _devloop devloop`.
- [ ] Given the installed tool, when each of `devloop completion bash`, `devloop completion fish` and `devloop completion powershell` runs, then each exits 0 with stderr empty and stdout Cobra v1.10.2's completion script for that shell for the command `devloop`.
- [ ] Given the installed tool, when each command in the criteria above runs as `dl` in place of `devloop`, then its stdout, stderr and exit status are byte for byte the same as the `devloop` form's.

## Seams

- The installed tool: `devloop` and `dl` from the harness's temporary `GOBIN`, run as processes, asserting stdout, stderr and exit status. Catches every text and exit status the spec quotes, and any dependence on the invoked name. Misses the internals of the completion scripts beyond `compdef _devloop devloop`, which are Cobra's own.

## Test boundaries

- Real: the `make cli` target via ticket 01's harness, the file system in a temporary folder, and the installed binaries run as processes.
- Faked: nothing.

## Constraints

- Cobra's default behaviour is accepted throughout (the intent brief's decision to accept Cobra's defaults); the only texts this ticket writes are the `init` description and the `init` error message, as the spec rules. The root description comes from ticket 01.
- No `version` subcommand and no `--version` flag (out of scope in the spec).
- The completion scripts register `devloop` only; `dl` gets no tab completion (spec, Completion).
- The tool reads and writes no files and makes no network access; its output never depends on the name it was invoked by (spec, Rules checked in code review).
- This ticket changes the behaviour ticket 01's seventh criterion tests (`devloop` with no arguments now prints the full root help). Update that test to the root help here rather than leaving it failing.

## Decisions

None.
