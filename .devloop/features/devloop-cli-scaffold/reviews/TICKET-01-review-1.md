# Review 1 of ticket devloop-cli-scaffold-01 (draft from tickets)

Source: .devloop/features/devloop-cli-scaffold/SPEC.md
Result: 4 findings
Lenses: blind 3, informed 2

## Findings

### R1-01 · C1 Structure
> Empty section: Decisions

Recommended: ask the operator: Should Decisions hold "None." for this fresh draft? The heading is there, but the section has nothing under it.

Operator: fixed

### R1-02 · C3 Code detail
> The tool is a Go module in the `apps/cli` folder, the location the intent brief (`.devloop/features/devloop-cli-scaffold/INTENT.md`) decided, built with Cobra pinned to v1.10.2.

Recommended: delete

Operator: keep

### R1-03 · B4 Undecided behaviour
> then it exits 0 and `T` holds exactly two entries: `devloop`, an executable regular file, and `dl`, a symbolic link whose target is `devloop`.

Evidence:
> No source line decides this. Checked: SPEC.md Implementation Decisions ("`dl`": "The target creates `dl` as a symbolic link beside `devloop`, pointing at it", plus Install location and Re-running the target), Testing Decisions ("`dl` is a symbolic link to `devloop` in the install folder"), and INTENT.md (DM-3, IN-1, IN-3). The ticket's Decisions section is empty. "whose target is `devloop`" reads as the link's stored text being the relative name `devloop`, which `readlink` shows to an operator. The sources only say the link points at `devloop`; none chooses between a relative target and an absolute path. Criteria 2–5 inherit the same wording.

Recommended: ask the operator: Should `dl`'s link target be the relative name `devloop`, or the absolute path of the installed `devloop`? Or should the test only check that `dl` resolves to the installed `devloop`?

Operator: dl stores the relative name `devloop`.

### R1-04 · D Drafting gap
> Running the target again replaces both without a prompt.

Evidence:
> **Re-running the target.** An existing `devloop` or `dl` in the install folder is replaced without a prompt, whatever it is, and re-running the target succeeds with the same result (user's ruling). On the operator's machine, Go's install folder already holds a different `devloop` and `dl`; the `cli` target replaces them (user's ruling).
>
> (SPEC.md, Implementation Decisions, "Re-running the target". The ticket only says the target replaces what it installed itself ("replaces both"). It leaves out "whatever it is", meaning any existing `devloop` or `dl`, of any kind. Criterion 3 covers only regular files. For example, if `dl` is an existing directory, a plain `ln -sf` would create the link inside that directory instead of replacing it.)

Recommended: fix from the source line above

Operator: fixed

## Notes

- Blind lens: "the top-level Makefile" in Constraints names the file the existing `install` target lives in, not a source path, and the INTENT.md and SPEC.md paths point at source documents; neither was reported.
- Informed lens: criterion 6 was run and passes (Cobra v1.10.2, go1.27.4 darwin/arm64, root command with that `Short`, no `Run`): exit 0, stdout `Deterministic devloop commands for operators and agents\n\n`, stderr 0 bytes, identical through a `dl` symlink. Not a B1.
- Informed lens: the harness is described as running `make cli` "once per test run" with a temporary `GOBIN`, but criteria 2–5 need further runs, some with `GOPATH` or `GOENV` instead; the spec's "second time into the same folder" test has the same tension.
- Informed lens: for criterion 4, if the user's Go env file sets `GOBIN`, the test must point `GOENV` at an empty temp file (or `off`); an empty `GOPATH` makes `go install` download Cobra into `G/pkg/mod` (network, read-only files). Implementer's call.
- Informed lens: no `GLOSSARY.md` and no ADRs in the repository; sibling ticket 02 agrees with this ticket's sixth-criterion handoff.
