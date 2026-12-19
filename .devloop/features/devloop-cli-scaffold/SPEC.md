# devloop CLI scaffold

## Problem Statement

Devloop steps that are carried out through agent prompts behave inconsistently from run to run. Operators running devloop functions by hand, and agents calling them as part of their work, have no command-line tool that gives the same result every time, and nothing to add such deterministic functions to.

## Solution

A command-line tool, invoked as `devloop` or by its short form `dl`, that offers a help subcommand, a placeholder `init` subcommand that only reports it is not implemented, and the default subcommands of the CLI library (such as `completion`). One make target builds it and installs it on the operator's macOS machine. It does nothing else yet: it is the base that deterministic devloop functions will be added to later.

## User Stories

1. As an operator, I want to build and install the tool with one make command, so that I can start using it without a manual build procedure.
2. As an operator, I want to re-run the install command whenever I like, so that I can pick up a newer build without cleaning up the previous one first.
3. As an operator, I want the tool installed into Go's default install folder, so that it is on my `PATH` wherever my other Go-installed tools already are.
4. As an operator, I want to run the tool as `devloop`, so that its name says what it is.
5. As an operator, I want to run the tool as `dl`, so that I can type less at the terminal.
6. As an agent, I want `devloop help` and `dl help` to print identical output, so that which name I call does not change the result I parse.
7. As an operator, I want `devloop help` to list every available subcommand with a one-line description, so that I can see what the tool offers.
8. As an operator, I want running `devloop` with no subcommand to print the same help, so that I am never left without guidance.
9. As an operator, I want `devloop help init`, `devloop init --help` and `devloop init -h` to describe `init`, so that I can learn about a subcommand before running it.
10. As an operator, I want `devloop init` to say plainly that it is not implemented, so that I do not mistake it for a working command.
11. As an agent, I want `devloop init` to exit with status 1, so that I can tell from the exit status alone that nothing was done.
12. As an agent, I want an unknown subcommand, an unknown flag and `init` to exit with status 1, and every other command to exit with status 0, so that I can rely on one exit-status rule for every command.
13. As an operator, I want an unknown subcommand to be reported on stderr with a pointer to the help, so that a typo is caught and I know where to look.
14. As an operator, I want an unknown flag to be reported on stderr with the usage, so that I can see which flags exist.
15. As an operator, I want `devloop completion <shell>` to print a completion script for bash, zsh, fish or powershell, so that I can get tab completion for `devloop` in my shell.
16. As an operator, I want the tool's messages to stay off stdout when something fails, so that a failure never looks like output I can pipe onward.

## Implementation Decisions

- **Language and library.** The tool is written in Go (intent DM-1) and built with Cobra (DM-5), pinned to Cobra v1.10.2, the version whose output this spec quotes (user's ruling). Cobra's default behaviour is accepted throughout (DM-5): every output this spec quotes is Cobra's own except three texts the user ruled: the root description, the `init` description and the `init` error message `init is not implemented`.
- **Location.** Where the tool lives in this repository is decided in the intent brief, DM-2.
- **Command tree.** The root command is named `devloop` (DM-3). Its description is `Deterministic devloop commands for operators and agents`; it has no separate long description (user's ruling). The root command has no action of its own, so running it with no subcommand prints its help. It has one subcommand of its own, `init` (IN-4, DM-6). Cobra adds `help` because `init` exists (DM-6), and adds `completion` with its `bash`, `fish`, `powershell` and `zsh` subcommands (IN-5). There is no `version` subcommand and no `--version` flag (OUT-1).
- **The name in output.** Every usage line and message names the tool `devloop`, whichever name it was invoked by (DM-3, SC-1). Output never depends on the name the tool was invoked by.
- **`init`.** Its description is `Initialize devloop (not implemented)`. Running it does nothing but fail with the error `init is not implemented` (IN-4; wording is the user's ruling). Extra arguments to `init` are accepted and ignored (Cobra's default, user's ruling).
- **Make target.** A target named `cli` in the repository's top-level Makefile builds and installs the tool in one step (DM-4, IN-3; name is the user's ruling). The existing `install` target, which installs the plugin, is unchanged.
- **Install location.** The target installs `devloop` into Go's default install folder: the folder named by `GOBIN` if it is set, in the environment or in `go env`, otherwise the `bin` folder inside `go env GOPATH` (user's ruling). The target neither changes nor checks `PATH`.
- **`dl`.** The target creates `dl` as a symbolic link beside `devloop`, pointing at it (user's ruling).
- **Re-running the target.** An existing `devloop` or `dl` in the install folder is replaced without a prompt, whatever it is, and re-running the target succeeds with the same result (user's ruling). On the operator's machine, Go's install folder already holds a different `devloop` and `dl`; the `cli` target replaces them (user's ruling).
- **Completion.** The completion scripts register `devloop` only; `dl` gets no tab completion (Cobra's default, user's ruling).
- **Platform.** The build and install must work on macOS (C-1); other operating systems are not required.

## Conventions

- **Streams and message format.** Help and usage requested by the user (`devloop`, `devloop help`, `devloop help <command>`, `--help`, `-h`) and completion scripts go to stdout. Every error goes to stderr, in Cobra's default format: a line `Error: <message>`, then, for an unknown flag or a failing `init`, the usage of the command that was run; for an unknown subcommand, the line `Run 'devloop --help' for usage.` instead (DM-5). The exact texts are:

  `devloop`, `devloop help`, `dl help` (stdout, exit 0):

  ```
  Deterministic devloop commands for operators and agents

  Usage:
    devloop [command]

  Available Commands:
    completion  Generate the autocompletion script for the specified shell
    help        Help about any command
    init        Initialize devloop (not implemented)

  Flags:
    -h, --help   help for devloop

  Use "devloop [command] --help" for more information about a command.
  ```

  `devloop init` (stderr, exit 1; the usage block is followed by one empty line):

  ```
  Error: init is not implemented
  Usage:
    devloop init [flags]

  Flags:
    -h, --help   help for init
  ```

  `devloop help init`, `devloop init --help`, `devloop init -h` (stdout, exit 0):

  ```
  Initialize devloop (not implemented)

  Usage:
    devloop init [flags]

  Flags:
    -h, --help   help for init
  ```

  `devloop bogus` (stderr, exit 1):

  ```
  Error: unknown command "bogus" for "devloop"
  Run 'devloop --help' for usage.
  ```

  `devloop --bogus` (stderr, exit 1): the line `Error: unknown flag: --bogus`, then the root usage, from `Usage:` to the last line of the root help above, followed by one empty line.

- **Exit status.** 0 on success; 1 whenever a command fails: an unknown subcommand, an unknown flag, or `init` (user's ruling). `devloop help bogus` exits 0, though it prints to stderr (Cobra's default, kept by the user's ruling):

  ```
  Unknown help topic [`bogus`]
  Usage:
    devloop [command]

  Available Commands:
    completion  Generate the autocompletion script for the specified shell
    help        Help about any command
    init        Initialize devloop (not implemented)

  Use "devloop [command] --help" for more information about a command.
  ```
- **Precedence.** When an unknown subcommand and an unknown flag are both given, the unknown subcommand is reported, except that the word right after an unknown flag written without `=` is taken as that flag's value, not as a subcommand (Cobra's default, DM-5). So `devloop bogus --bogus`, `devloop --bogus=1 bogus` and `devloop --bogus x bogus` print the unknown-command error for `bogus`; `devloop --bogus bogus` prints the unknown-flag error for `--bogus` with the root usage. All exit 1. An unknown flag on `init` is reported instead of running `init`: `devloop init --bogus` prints `Error: unknown flag: --bogus` and `init`'s usage to stderr, the usage followed by one empty line, and exits 1 (Cobra's default, DM-5).
- **Paths, identifiers and OS errors in messages.** None: the tool reads no files and reports no OS errors.
- **Input handling.** Cobra's default (DM-5). Arguments after `init` are ignored.
- **Rules checked in code review.** The tool reads and writes no files and makes no network access. Its output does not depend on the name it was invoked by.

## Testing Decisions

- **What makes a good test.** Tests assert only what an operator or agent can observe: the exact stdout, stderr and exit status of the installed `devloop` and `dl`, and the files the make target leaves in the install folder. They do not inspect Cobra command structures.
- **One seam: the installed tool.** Once per test run, the tests run the `cli` make target with `GOBIN` set to a fresh temporary folder, then run the `devloop` and `dl` found there. This one seam covers the build, the install, the `dl` link, the name in output and the exit status, and checks SC-1 directly. Nothing is installed outside the temporary folder.
- **What is tested.** Every text and exit status listed under Conventions, run as `devloop`; `devloop help` and `dl help` byte for byte equal (SC-1); `dl` is a symbolic link to `devloop` in the install folder; running the target a second time into the same folder succeeds and leaves the same two entries; `devloop completion zsh` exits 0 and its output contains `compdef _devloop devloop`.
- **Prior art.** None: this is the first Go code in the repository.
- **Shared mechanics.** The temporary install folder is the only fixture. No time control is needed.

## Out of Scope

- Any devloop function other than help and the CLI library's default subcommands; `init` is only a placeholder (OUT-1).
- A `version` subcommand or flag (OUT-1).
- Release packaging or distribution to other machines (OUT-2).
- Continuous integration for this tool (OUT-3).
- Building or installing on operating systems other than macOS (C-1).
- An uninstall target.
- Tab completion for the name `dl`.

## Further Notes

- Source document: the intent brief for this feature, `.devloop/features/devloop-cli-scaffold/INTENT.md`, which records the location decision (DM-2) cited above.
- The quoted outputs were checked against a throwaway prototype built with Cobra v1.10.2 on macOS before drafting.
