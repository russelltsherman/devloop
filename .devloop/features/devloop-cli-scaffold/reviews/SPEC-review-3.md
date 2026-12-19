# Review 3 of spec .devloop/features/devloop-cli-scaffold/SPEC.md (draft from spec)

Result: 1 finding

## Findings

### R3-01 · C2 Not exact
> - **Precedence.** An unknown flag on `init` is reported instead of running `init`: `devloop init --bogus` prints `Error: unknown flag: --bogus` and `init`'s usage to stderr, the usage followed by one empty line, and exits 1 (Cobra's default, DM-5).

Recommended: ask the operator: when an unknown subcommand and an unknown flag are given together (for example `devloop bogus --bogus`), which error is reported: `Error: unknown command "bogus" for "devloop"` followed by `Run 'devloop --help' for usage.`, or `Error: unknown flag: --bogus` followed by the root usage?

Operator: fixed

## Prior findings

- R1-01: resolved
- R1-02: resolved
- R1-03: resolved
- R2-01: resolved
