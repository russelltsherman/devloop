# Review 1 of spec .devloop/features/devloop-cli-scaffold/SPEC.md (draft from spec)

Result: 3 findings

## Findings

### R1-01 · C4 Contradiction
> 12. As an agent, I want any failure to exit with status 1 and any success with status 0, so that I can rely on one exit-status rule for every command.

> - **Exit status.** 0 on success; 1 whenever a command fails: an unknown subcommand, an unknown flag, or `init` (user's ruling). `devloop help bogus` exits 0, though it prints to stderr (Cobra's default, kept by the user's ruling):

Recommended: ask the operator: is `devloop help bogus` (an unknown help topic) a failure? If it is, story 12's "any failure exits with status 1" and its exit status 0 cannot both hold; which one changes?

Operator: fixed

### R1-02 · C2 Not exact
> - **Precedence.** An unknown flag on `init` is reported instead of running `init`: `devloop init --bogus` prints `Error: unknown flag: --bogus` and `init`'s usage to stderr and exits 1 (Cobra's default, DM-5).

Recommended: ask the operator: is `init`'s usage in the `devloop init --bogus` output followed by one empty line, as the spec states for `devloop init` and `devloop --bogus`, or not?

Operator: fixed

### R1-03 · C5 Behaviour out of place
> - On the operator's machine, Go's install folder already holds a different `devloop` and `dl`; the `cli` target replaces them, as the user ruled.

Recommended: move to Implementation Decisions

Operator: fixed
