# Review 2 of ticket devloop-cli-scaffold-01 (draft from tickets)

Source: .devloop/features/devloop-cli-scaffold/SPEC.md
Result: 2 findings
Lenses: blind 2, informed none

## Findings

### R2-01 · C4 Contradiction
> The criteria about the target itself run it again, each in its own temporary folders.
> - [ ] Given `T` as the previous criterion left it, when `make cli` runs again with `GOBIN=T`, then it exits 0 and `T` holds exactly the same two entries, `devloop` and `dl` as described above.

Recommended: ask the operator: Does every target criterion get its own fresh temporary folder, or does the re-run criterion reuse the first criterion's folder `T`?

Operator: fixed

### R2-02 · C4 Contradiction
> This ticket also sets up the test harness every later ticket uses: once per test run, it runs `make cli` with `GOBIN` set to a fresh temporary folder, and tests of the installed tool run the `devloop` and `dl` found there.
> - [ ] Given the tool installed into `T` by the first criterion, when `T/devloop` runs with no arguments, then it exits 0 and stdout is exactly the line `Deterministic devloop commands for operators and agents` followed by one empty line (Cobra v1.10.2's help for a root command with a description, no action and no subcommands; checked against a throwaway prototype).

Recommended: ask the operator: Do the tests of the installed tool (criteria 7 and 8) run the binaries from the harness's once-per-run install folder, or from the folder `T` the first criterion's separate `make cli` run fills?

Operator: fixed

## Notes

- Blind lens: C1 checked across the whole ticket; all six body sections present, in template order, none empty. Other checks applied only to lines changed since round 1.
- Informed lens: only the changed lines were checked against the spec (source unchanged); none conflicts with it. The new criterion (`devloop` a symlink to `/nonexistent/devloop`, `dl` an empty folder) applies the spec's "whatever it is" rule and adds no behaviour.
- Informed lens: the spec's Testing Decisions describe one install per test run; the ticket's added "run it again, each in its own temporary folders" is a harness detail no operator observes, so it is the implementer's call.

## Prior findings

- R1-01: resolved
- R1-02: kept by operator
- R1-03: resolved
- R1-04: resolved
