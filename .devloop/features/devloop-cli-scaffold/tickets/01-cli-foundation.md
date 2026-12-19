---
status: open
author: Russell Sherman
labels: [ready-for-agent]
blocked_by: []
created: 2026-12-18
---

# 01: CLI foundation: build, install and test harness

## What to build

The base of the `devloop` command-line tool, and the one make command that builds and installs it. An operator runs `make cli` from the repository root and gets `devloop` in Go's default install folder, with `dl` beside it as a symbolic link to it. An existing `devloop` or `dl` in the install folder is replaced without a prompt, whatever it is, and re-running the target succeeds with the same result. The tool is a Go module in the `apps/cli` folder, the location the intent brief (`.devloop/features/devloop-cli-scaffold/INTENT.md`) decided, built with Cobra pinned to v1.10.2. Its root command is named `devloop` and carries the description `Deterministic devloop commands for operators and agents`, with no long description and no action of its own. This ticket adds no subcommands; ticket 02 adds `init`, and with it Cobra's `help` and `completion`.

This ticket also sets up the test harness every later ticket uses: once per test run, it runs `make cli` with `GOBIN` set to a fresh temporary folder `T`, which is the run the first criterion describes. Tests of the installed tool, the last two criteria here and every criterion of ticket 02, run the `devloop` and `dl` found in `T`. The second criterion runs the target again into `T`. Each other criterion about the target runs it in temporary folders of its own.

Source: `.devloop/features/devloop-cli-scaffold/SPEC.md` (Implementation Decisions: Language and library, Location, Make target, Install location, `dl`, Re-running the target, Platform; Testing Decisions).

## Acceptance criteria

Every criterion runs `make cli` from the repository root on macOS. Criteria about the target assert only its exit status and the install folder's contents; the spec doesn't fix the target's own output, so it isn't asserted.

- [ ] Given an empty temporary folder `T` and the environment variable `GOBIN=T`, when `make cli` runs, then it exits 0 and `T` holds exactly two entries: `devloop`, an executable regular file, and `dl`, a symbolic link whose stored target is the relative name `devloop`.
- [ ] Given `T` as the previous criterion left it, when `make cli` runs again with `GOBIN=T`, then it exits 0 and `T` holds exactly the same two entries, `devloop` and `dl` as described above.
- [ ] Given a temporary folder `T` holding a regular file `devloop` whose content is `old` and a regular file `dl` whose content is `old`, when `make cli` runs with `GOBIN=T`, then it exits 0 without prompting and `T` holds exactly `devloop`, an executable regular file, and `dl`, a symbolic link whose stored target is the relative name `devloop`.
- [ ] Given a temporary folder `T` holding `devloop` as a symbolic link to the path `/nonexistent/devloop` and `dl` as an empty folder, when `make cli` runs with `GOBIN=T`, then it exits 0 without prompting and `T` holds exactly `devloop`, an executable regular file, and `dl`, a symbolic link whose stored target is the relative name `devloop`.
- [ ] Given the environment variable `GOBIN` unset, `go env GOBIN` printing an empty line, and the environment variable `GOPATH` set to an empty temporary folder `G`, when `make cli` runs, then it exits 0 and `G/bin` holds exactly `devloop` and `dl` as described in the first criterion.
- [ ] Given the environment variable `GOBIN` unset and `go env GOBIN` printing a temporary folder `T` (set through a temporary Go environment file named by `GOENV`, never the user's own), when `make cli` runs, then it exits 0 and `T` holds exactly `devloop` and `dl` as described in the first criterion.
- [ ] Given the tool installed into `T` by the first criterion, when `T/devloop` runs with no arguments, then it exits 0 and stdout is exactly the line `Deterministic devloop commands for operators and agents` followed by one empty line (Cobra v1.10.2's help for a root command with a description, no action and no subcommands; checked against a throwaway prototype).
- [ ] Given the tool installed into `T` by the first criterion, when `T/dl` runs with no arguments, then its stdout, stderr and exit status are byte for byte the same as `T/devloop`'s in the previous criterion.

## Seams

- The installed tool: the `cli` make target run with a temporary `GOBIN` (or `GOPATH`/`GOENV` for the fallback criteria), then the `devloop` and `dl` it leaves there, driven as processes. Catches the build, the install folder choice, the `dl` link, re-run replacement and output that depends on the invoked name. Misses nothing the operator can observe in this ticket; it does not inspect Cobra command structures.

## Test boundaries

- Real: the `make` target, the Go toolchain, the file system in temporary folders, and the installed binaries run as processes.
- Faked: nothing. The user's own install folder and Go environment file are never touched: every criterion points `GOBIN`, `GOPATH` or `GOENV` at temporary locations.

## Constraints

- Cobra is pinned to v1.10.2 (spec, Language and library).
- The existing `install` target in the top-level Makefile, which installs the plugin, stays unchanged (spec, Make target).
- The target neither changes nor checks `PATH` (spec, Install location).
- The tool reads and writes no files and makes no network access; its output never depends on the name it was invoked by (spec, Rules checked in code review).
- Ticket 02 changes the root output this ticket's seventh criterion tests: once `init` exists, `devloop` with no arguments prints the full root help from the spec's Conventions. Ticket 02 updates that criterion's test rather than breaking it.

## Decisions

- Should the `dl` link store the relative name `devloop` or the absolute path of the installed `devloop`? The relative name `devloop` (user's answer in ticket review): it keeps working if the install folder is moved or copied.
