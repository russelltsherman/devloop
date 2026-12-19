# Review 1 of ticket devloop-cli-scaffold-02 (draft from tickets)

Source: .devloop/features/devloop-cli-scaffold/SPEC.md
Result: 6 findings
Lenses: blind 7, informed 1

## Findings

### R1-01 · C1 Structure
> Empty section: Decisions

Recommended: ask the operator: Should Decisions hold "None." until ticket review settles something?

Operator: fixed

### R1-02 · C2 Not a worked example
> - [ ] Given the installed tool, when `devloop completion zsh` runs, then it exits 0, stderr is empty, and stdout contains `compdef _devloop devloop`.

Recommended: ask the operator: What is stdout exactly? For example, is it Cobra v1.10.2's zsh completion script for the command `devloop`, the same way the next criterion fixes bash, fish and powershell?

Operator: fixed

### R1-03 · C7 Needs the conversation
> - [ ] Given the installed tool, when `dl help` runs, then it exits 0 and its stdout is byte for byte equal to `devloop help`'s (SC-1).

Recommended: ask the operator: What is "SC-1"? The ticket doesn't define it and there is no GLOSSARY.md.

Operator: fixed

### R1-04 · C7 Needs the conversation
> - Cobra's default behaviour is accepted throughout (DM-5); the only texts this ticket writes are the `init` description and the `init` error message, as the spec rules. The root description comes from ticket 01.

Recommended: ask the operator: What is "DM-5"? The ticket doesn't define it and links no ADR that does.

Operator: fixed

### R1-05 · C7 Needs the conversation
> - No `version` subcommand and no `--version` flag (OUT-1).

Recommended: ask the operator: What is "OUT-1"? The ticket doesn't define it.

Operator: fixed

### R1-06 · D Drafting gap
> Every error goes to stderr in Cobra's default format and exits 1; help, usage and completion scripts go to stdout and exit 0.

Evidence:
> Help and usage requested by the user (`devloop`, `devloop help`, `devloop help <command>`, `--help`, `-h`) and completion scripts go to stdout. Every error goes to stderr, in Cobra's default format: a line `Error: <message>`, then, for an unknown flag or a failing `init`, the usage of the command that was run; ...

(SPEC.md, Conventions, "Streams and message format". The ticket drops "requested by the user", so its line says all usage goes to stdout. That clashes with the spec's error usage on stderr and with `devloop help bogus`, which writes to stderr and exits 0, as the spec's "Exit status" convention says.)

Recommended: fix from the source line above

Operator: fixed

## Notes

- Merge: the blind lens reported two C4 Contradiction findings, each pairing the What to build line quoted in R1-06 with a criterion (`devloop init` usage on stderr with exit 1; `devloop help bogus` on stderr with exit 0). Both quote the same line as the informed lens's D finding, so they were dropped in its favour; fixing R1-06 from the spec resolves both.
- Informed lens, B1 sweep found nothing: a throwaway Cobra v1.10.2 prototype (scratchpad, /private/tmp/claude-501/s/750548511302/scratchpad/proto) matched every criterion's text and exit status, and `devloop` vs `dl` (symlink) gave the same stdout, stderr and exit status for every command, including the four completion shells. E.g. `devloop help bogus` gave `exit=0`, empty stdout, stderr starting ``Unknown help topic [`bogus`]``; `devloop completion zsh | grep -n` gave `2:compdef _devloop devloop`.
- Neither the spec nor the ticket says whether the `help bogus` and `help init` blocks end with a newline after their last line; the prototype ends both with one.
- No GLOSSARY.md or docs/adr exist in the repo, so there was nothing to check against them. Ticket 01's Constraints already name the change to its sixth criterion, matching this ticket's last Constraint.
- The blind lens read only its brief, the snapshot and the template; the snapshot has no front matter, which is expected for a draft.
