# Best practices for building a TUI (Terminal User Interface) in a Go CLI

Researched 2026-12-18. Primary sources only (library READMEs, source code, doc comments, release metadata, Go standard library docs, no-color.org, clig.dev). No blog posts used as authority.

**Labels used below**
- **[Official]**: stated in the library's own README, docs, doc comments or source.
- **[clig.dev]**: authored guidance from the Command Line Interface Guidelines (https://clig.dev/).
- **[Spec]**: a convention's own page (no-color.org).
- **[Synthesis]**: my inference from the sources; not stated by any owner. Verify before relying on it.

## Versions this note reflects (from GitHub release API, fetched 2026-12-18)

| Library | Latest release | Date | Module path |
|---|---|---|---|
| Bubble Tea | v2.4.1 (v2.0.0 was 2026-02-24) | 2026-12-16 | `charm.land/bubbletea/v2` |
| Bubbles | v2.2.2 | 2026-11-20 | `charm.land/bubbles/v2` |
| Lip Gloss | v2.1.1 | 2026-11-15 | `charm.land/lipgloss/v2` |
| Huh | v2.0.3 | 2026-03-10 | `charm.land/huh/v2` |
| colorprofile | v0.4.3 | 2026-03-09 | `github.com/charmbracelet/colorprofile` |
| tcell | v3.6.0 | 2026-10-11 | `github.com/gdamore/tcell/v3` |
| tview | v0.42.0 (last commit 2026-08-11) | 2025-08-27 | `github.com/rivo/tview` (depends on `tcell/v2 v2.8.1` per its go.mod) |

**v1 vs v2 caution.** Most Bubble Tea material online targets v1 (`github.com/charmbracelet/bubbletea`, `View() string`). In v2: "The module path changed to a vanity domain"; "The `View()` method no longer returns a `string`. It returns a `tea.View` struct"; `tea.KeyMsg` is now an interface and most code should match `tea.KeyPressMsg`; options like `tea.WithAltScreen()` / `tea.WithMouseCellMotion()` "no longer exist. They all moved to View fields" (`view.AltScreen = true`, `view.MouseMode = ...`). [Official] https://github.com/charmbracelet/bubbletea/blob/main/UPGRADE_GUIDE_V2.md ("The Big Idea: Declarative Views", "Removed Program Options").

Similarly, tcell main is v3 ("There are breaking changes relative to versions 1 and 2"; v2 "remains available"; v1 "is unmaintained and should not be used"), while tview still builds on tcell v2. [Official] https://github.com/gdamore/tcell/blob/main/README.md, https://github.com/rivo/tview/blob/master/go.mod

---

## 1. Choosing a library

What each project says about itself:

- **Bubble Tea**: "The fun, functional and stateful way to build terminal apps", built on The Elm Architecture (Model, Init, Update, View). Pairs with Bubbles (components: text inputs, viewports, spinners, lists, tables) and Lip Gloss (styling/layout). [Official] https://github.com/charmbracelet/bubbletea/blob/main/README.md
- **Huh**: forms/prompts; "easy to use in a standalone fashion, can be integrated into a Bubble Tea application, and contains a first-class accessible mode for screen readers." "A `huh.Form` is just a `tea.Model`." [Official] https://github.com/charmbracelet/huh/blob/main/README.md ("What about Bubble Tea?")
- **tview**: "rich widgets for terminal based user interfaces. The widgets provided with this package are useful for data exploration and data entry" (TextView, Table, TreeView, List, Form, Modal, Grid, Flex, Pages, ...). "based on github.com/gdamore/tcell". [Official] https://github.com/rivo/tview/blob/master/doc.go, README.
- **tcell**: "provides a cell based view for text terminals, like XTerm" — a low-level screen/event layer, not a widget toolkit. [Official] https://github.com/gdamore/tcell/blob/main/README.md

**Trade-offs** [Synthesis, from the above]:
- Need prompts/forms inside an otherwise ordinary CLI: Huh (standalone) is the smallest step, and its accessible mode is built in.
- Need a custom interactive app with predictable state handling and testability: Bubble Tea (immutable-ish model, messages, commands).
- Need a dense dashboard of stock widgets (tables, trees, forms, panes) fast: tview. Its model is retained-mode widgets plus callbacks, and "Many functions in this package are not thread-safe" (see section 2b).
- Need full control of cells (games, editors, custom renderers): tcell directly; you own layout, widgets and cleanup.
- Whether Bubble Tea or tview is "better" is contested and preference-driven; neither project's docs compares itself to the other.

---

## 2. Architecture

### 2a. Bubble Tea (Elm architecture)

- Model interface (v2 source): `Init() Cmd`, `Update(Msg) (Model, Cmd)`, `View() View`; "The view is rendered after every Update." [Official] https://github.com/charmbracelet/bubbletea/blob/main/tea.go (`type Model interface`)
- "`Cmd`s are functions that perform some I/O and then return a `Msg`"; "Checking the time, ticking a timer, reading from the disk, and network stuff are all I/O and should be run through commands." "Internally, `Cmd`s run asynchronously in a goroutine." Tip: "do as much stuff as you can in the innermost function, because that's the one that runs asynchronously." Return the Cmd, don't call it. [Official] https://github.com/charmbracelet/bubbletea/blob/main/tutorials/commands/README.md
- Errors: "Wrap the error we received in a message and return it"; "it's often handy to also implement the error interface on the message." [Official] same tutorial.
- `tea.Batch` "performs a bunch of commands concurrently with no ordering guarantees"; `tea.Sequence` "runs the given commands one at a time, in order." `tea.Tick` / `tea.Every` for timers. [Official] https://pkg.go.dev/charm.land/bubbletea/v2
- External goroutines can inject messages with `Program.Send` ("safe to send messages after the program has exited"). [Official] tea.go doc comment.
- **Keep blocking I/O out of Update and View** [Synthesis]: the tutorial does not state this as a rule, but Update runs on the event loop and View runs after every Update, so blocking there freezes input and rendering. Put I/O in Cmds.
- **Composing children** [Official pattern + Synthesis]: Bubbles components and `huh.Form` are themselves models; the parent stores them as fields, forwards messages to the child's `Update`, keeps the returned model, and batches returned Cmds. See the `composable-views` and `views` examples: https://github.com/charmbracelet/bubbletea/tree/main/examples. Route `tea.WindowSizeMsg` to children that need sizing.
- v2 declarative terminal features: set `AltScreen`, `MouseMode`, `WindowTitle` etc. on the returned `tea.View` instead of program options/commands. [Official] UPGRADE_GUIDE_V2.md.

### 2b. tview concurrency

- "If you access your primitives from other goroutines, however, you will need to synchronize execution. The easiest way to do this is to call Application.QueueUpdate or Application.QueueUpdateDraw." TextView's io.Writer is safe from any goroutine. [Official] https://github.com/rivo/tview/blob/master/doc.go ("Concurrency")
- `Application.Draw` "can actually deadlock your application if you call it from the main thread (e.g. in a callback function of a widget)." [Official] application.go doc comment; https://github.com/rivo/tview/wiki/Concurrency

---

## 3. Separate the TUI from domain/CLI logic

- [clig.dev] "Humans come first, machines second." Provide machine-readable output: "Display output as formatted JSON if `--json` is passed"; `--plain` "disables all such manipulation and outputs one record per line." https://clig.dev/ ("Output")
- [Official] Bubble Tea's `WithoutRenderer`: "output and log statements will be plainly sent to stdout ... This can be useful if you want to use the Bubble Tea framework for a non-TUI application, or to provide an additional non-TUI mode to your Bubble Tea programs. For example, your program could behave like a daemon if output is not a TTY." Example: `examples/tui-daemon-combo` uses `if daemonMode || !term.IsTerminal(os.Stdout.Fd()) { opts = append(opts, tea.WithoutRenderer()) }`. https://github.com/charmbracelet/bubbletea/blob/main/options.go, https://github.com/charmbracelet/bubbletea/blob/main/examples/tui-daemon-combo/main.go
- [Synthesis] Put domain operations in packages with no TUI imports (plain functions taking `context.Context`, returning data/errors). The CLI command layer calls them directly for plain/JSON output, and the TUI wraps the same calls in `tea.Cmd`s. Then every command works non-interactively and the domain is testable without a terminal. This layering is community convention, not something any library doc mandates.

---

## 4. Detect non-TTY / piped I/O and fall back

- [clig.dev] "The most simple and straightforward heuristic for whether a particular output stream (stdout or stderr) is being read by a human is whether or not it's a TTY." "Only use prompts or interactive elements if stdin is an interactive terminal (a TTY)." "If stdout is not an interactive terminal, don't display any animations." https://clig.dev/ ("Output", "Interactivity")
- [Official, Go] `golang.org/x/term`: `IsTerminal(fd int) bool` "returns whether the given file descriptor is a terminal"; `MakeRaw` returns the previous state "so that it can be restored"; `Restore` restores it. https://pkg.go.dev/golang.org/x/term
- [Official] Bubble Tea v2 behavior when stdin is not a TTY: it opens the TTY directly for input (`if ttySupported && !term.IsTerminal(os.Stdin.Fd()) { ... OpenTTY() ... }`); upgrade guide: "v2 always opens the TTY for input automatically." So `cat file | yourtool` can still run a TUI reading keys from `/dev/tty`. https://github.com/charmbracelet/bubbletea/blob/main/tea.go (`Run`)
- [Official] `WithInput(nil)` disables input entirely; terminal queries (background color, cursor position, capability probe) are then skipped, and "A model waiting on the reply message of any of those commands will never receive it." options.go.
- [Official] The `pipe` example detects piped stdin with `os.Stdin.Stat()` and `os.ModeNamedPipe`. https://github.com/charmbracelet/bubbletea/blob/main/examples/pipe/main.go
- [Synthesis] Decide mode once at the entry point: interactive only if stdin and stdout are TTYs and no opt-out flag is set; otherwise plain output. If the TUI renders to stderr while stdout carries data, check the stream you actually render to.

---

## 5. Color: NO_COLOR and terminal capabilities

- [Spec] Software that adds color by default "should check for a `NO_COLOR` environment variable" that, "when present and not an empty string (regardless of its value)", disables color. "User-level configuration files and per-instance command-line arguments should override" it. https://no-color.org/
- [clig.dev] Disable color when stdout/stderr is not a TTY, `NO_COLOR` is set and non-empty, `TERM=dumb`, or the user passes `--no-color`. https://clig.dev/ ("Output")
- [Official] colorprofile `Detect` (used by Bubble Tea at startup: `colorprofile.Detect(p.output, p.environ)`) "respects NO_COLOR, CLICOLOR, and CLICOLOR_FORCE"; "TERM=dumb is always treated as NoTTY unless CLICOLOR_FORCE=1 is set"; NO_COLOR "will disable colors but not text decoration, i.e. bold, italic, faint." https://github.com/charmbracelet/colorprofile/blob/main/env.go
- **Conflict found [Synthesis, from source]:** colorprofile parses NO_COLOR with `strconv.ParseBool` (`noColor, _ := strconv.ParseBool(env.get("NO_COLOR"))`). `ParseBool` "accepts 1, t, T, TRUE, true, True, 0, f, F, FALSE, false, False. Any other value returns an error." So `NO_COLOR=yes` or `NO_COLOR=please` is ignored, and `NO_COLOR=0` keeps color. That differs from no-color.org's "regardless of its value". If strict compliance matters, check `os.Getenv("NO_COLOR") != ""` yourself and force the profile with `tea.WithColorProfile(colorprofile.Ascii)` (or `NoTTY`). (I read this in source on main as of 2026-12-18; I did not run it.)
- [Official] tcell checks `os.Getenv("NO_COLOR") != ""` (both v3 `tscreen.go` and the v2 branch's `Colors()`), which matches the spec. tcell also honors `COLORTERM=truecolor`, `TERM=*-truecolor|*-direct`, and `TCELL_TRUECOLOR=disable`; v3 "negotiates terminal capabilities automatically" with env overrides such as `TCELL_NEGOTIATE=disable`, and "Environment variables take precedence." https://github.com/gdamore/tcell/blob/main/README.md
- [Official] Lip Gloss "automatically downsampl[es] colors to the best available profile. If you're using Lip Gloss with Bubble Tea, there's nothing to do. If you're using Lip Gloss standalone, just use `lipgloss.Println` or `lipgloss.Sprint`." For light/dark themes in Bubble Tea, request `tea.RequestBackgroundColor` and handle `tea.BackgroundColorMsg`; standalone use `lipgloss.HasDarkBackground(os.Stdin, os.Stdout)`. The v1-style `compat.AdaptiveColor` is "not recommend[ed] ... for new code." https://github.com/charmbracelet/lipgloss/blob/main/README.md ("Automatically Downsampling Colors", "Advanced Color Usage")
- [Official] `tea.WithColorProfile` forces a profile, "great for testing"; `WithEnvironment` passes a remote session's env (e.g. over SSH). options.go, UPGRADE_GUIDE_V2.md.

---

## 6. Flags to disable interactivity

- [clig.dev] "If `--no-input` is passed, don't prompt or do anything interactive." Also `--no-color`, `--json`, `--plain`. https://clig.dev/
- [Synthesis] Every value a prompt collects should also be settable by flag/env, so scripts never hit a prompt. If a required value is missing and interactivity is off, fail with a clear error naming the flag instead of hanging.

---

## 7. Signals, Ctrl-C, panics and terminal restoration

- [clig.dev] "If a user hits Ctrl-C (the INT signal), exit as soon as possible." "Say something immediately, before you start clean-up." "Add a timeout to any clean-up code so it can't hang forever." https://clig.dev/ ("Signals and control characters")
- [Official] Bubble Tea's signal handler: "In most cases ^C will not send an interrupt because the terminal will be in raw mode and ^C will be captured as a keystroke and sent along to Program.Update as a KeyMsg. When input is not a TTY, however, ^C will be caught here." It listens for SIGINT and SIGTERM. **So your Update must handle `"ctrl+c"` itself**, or the user cannot quit. tea.go (`handleSignals`).
- [Official] `ErrInterrupted` "is returned by Program.Run when the program get a SIGINT signal, or when it receives a InterruptMsg"; `ErrProgramKilled` on kill/context cancel; `ErrProgramPanic` "when the program recovers from a panic." `WithContext`: cancellation exits with `ErrProgramKilled`. https://pkg.go.dev/charm.land/bubbletea/v2
- [Official] Panic catching is on by default. `WithoutCatchPanics`: "If panic catching is disabled the terminal will be in a fairly unusable state after a panic because Bubble Tea will not perform its usual cleanup on exit." Bubble Tea also recovers panics inside Cmd goroutines, Batch/Sequence, and the renderer (source shows `recover()` in each). `WithoutSignalHandler` lets you handle signals yourself. options.go, tea.go.
- [Synthesis] Panics in goroutines **you** start outside Bubble Tea's Cmds are not recovered by Bubble Tea, and Go cannot recover a panic from another goroutine. Prefer Cmds, or `defer recover()` in your own goroutines and `p.Send` an error message.
- [Official] `Program.Kill` "stops the program immediately and restores the former terminal state." `ReleaseTerminal`/`RestoreTerminal` and `tea.ExecProcess` ("runs the given *exec.Cmd in a blocking fashion, effectively pausing the Program") are for handing the terminal to `$EDITOR` etc. tea.go.
- [Official] tview catches panics in `Run`: "We catch panics to clean up because they mess up the terminal", calls `screen.Fini()`, and re-panics. tview application.go.
- [Official] Raw tcell: the tutorial's pattern is `maybePanic := recover(); s.Fini(); if maybePanic != nil { panic(maybePanic) }` in a deferred quit, because "otherwise your application can die without leaving any diagnostic trace." https://github.com/gdamore/tcell/blob/main/TUTORIAL.md
- [Official, Go] `signal.NotifyContext`: after it is called, "Future interrupts received will not trigger the default (exit) behavior until the returned stop function is called." Useful for the non-TUI path. https://pkg.go.dev/os/signal#NotifyContext
- [Synthesis] Avoid `os.Exit` or `log.Fatal` while a TUI owns the terminal: they skip deferred restoration. Return from `Run` first, then exit with a code (130 is the shell convention for SIGINT; that convention comes from shells, not these libraries).

---

## 8. Logging while the TUI owns the screen

- [Official] Bubble Tea: you can't log to stdout because the TUI occupies it. Use `tea.LogToFile("debug.log", "debug")`, "typically guarded by an environment variable such as DEBUG", and `tail -f debug.log` elsewhere. `LogToFileWith` accepts charm's `log` or stdlib `log`. The file opens with mode `0o600`, append. "Don't forget to close the file." README ("Logging"), logging.go.
- [Official] `tea.Println`/`Printf` "prints above the Program. This output is unmanaged by the program and will persist across renders." Useful for inline (non-alt-screen) apps that emit permanent lines. pkg.go.dev.
- [Official] tview: "while an application is running, it fully claims stdin, stdout, and stderr"; suspend (`Application.Suspend`) or stop to use them. application.go.
- [Official] Debugging with Delve needs headless mode: `dlv debug --headless --api-version=2 --listen=127.0.0.1:43000 .` then `dlv connect 127.0.0.1:43000`. Bubble Tea README ("Debugging with Delve").
- [Official example] `tui-daemon-combo` discards `log` output in TUI mode (`log.SetOutput(io.Discard)`) and logs normally in daemon mode.

---

## 9. Accessibility

- [Official] Huh: `form.WithAccessible(true)`; "We recommend setting this through an environment variable or configuration option to allow the user to control accessibility" (example: `os.Getenv("ACCESSIBLE") != ""`). "Accessible forms will drop TUIs in favor of standard prompts, providing better dictation and feedback." Doc comment: it "avoids using the Bubble Tea renderer and instead simply uses basic terminal prompting." Default output is stdout in accessible mode, stderr otherwise. https://github.com/charmbracelet/huh/blob/main/README.md ("Accessibility"), form.go.
- [Official] Bubbles `help`/`key`: help views "automatically generate[] from your keybindings"; `key` allows "users to remap keybindings." https://github.com/charmbracelet/bubbles/blob/main/README.md
- [Synthesis / community convention] Screen readers handle constant full-screen redraws poorly, which is why Huh's accessible mode bypasses the renderer. Offer a plain line-oriented mode (the same path as non-TTY) and expose it via flag/env. Don't convey state by color alone (also implied by NO_COLOR stripping color but keeping bold/italic). `ACCESSIBLE` is Huh's example name, not a standard variable.

---

## 10. Testing

- [Official] `teatest` (`github.com/charmbracelet/x/exp/teatest`, with a `v2` subdirectory importing `charm.land/bubbletea/v2`): `NewTestModel(tb, m, opts...)` runs a real Program with in-memory input/output, `WithoutSignals()`, and a default 80x24 size (`WithInitialTermSize`). API: `Send`, `Type`, `WaitFor` (default 1s, check every 50ms), `FinalModel`, `FinalOutput`, `WithFinalTimeout`, `RequireEqualOutput` (golden files; "Important: this uses the system `diff` tool"; update with `-update`). https://github.com/charmbracelet/x/blob/main/exp/teatest/v2/teatest.go
- **Stability caveat [Official]:** the charmbracelet/x repository "contains experimental packages with no promises of backwards compatibility." https://github.com/charmbracelet/x/blob/main/README.md
- [Synthesis] Test in layers: (1) domain packages with ordinary unit tests; (2) `Update` as a pure function: construct a model, feed messages (e.g. `tea.KeyPressMsg`, your result msgs), assert on the returned model and that a Cmd is or isn't returned; (3) a few teatest end-to-end/golden tests. Golden output contains ANSI sequences and depends on renderer/version details, so it can churn on library upgrades. Pin the color profile (`tea.WithColorProfile`) and size to keep goldens deterministic.
- [Official] tview/tcell: tcell provides simulation screens for tests (see tcell docs; I did not inspect the v3 API for this note, so check pkg.go.dev for the current name).

---

## 11. Performance

- [Official] Renderer frame cap: `WithFPS` "If less than 1, the default value of 60 will be used. If over 120, the FPS will be capped at 120." The v2 renderer "handles optimization automatically" (ANSI compressor option removed). options.go, UPGRADE_GUIDE_V2.md. v2.3.0 release notes mention "faster rendering". https://github.com/charmbracelet/bubbletea/releases
- [Official] View is called after every Update (Model interface doc), so View cost scales with message rate.
- [Official, from source] Bubbles `list` renders only the current page (`m.Paginator.GetSliceBounds(len(items))` in `populatedView`), and its filtering runs inside a `tea.Cmd` (`filterItems` returns `func() tea.Msg`) over all item `FilterValue()`s. https://github.com/charmbracelet/bubbles/blob/main/list/list.go
- **Stale doc found:** the Bubbles README still says the viewport has "A high performance mode ... for applications which make use of the alternate screen buffer," but `viewport.go` on main has no `HighPerformance` symbol (grep found none). Treat that README line as v1-era. https://github.com/charmbracelet/bubbles/blob/main/viewport/viewport.go
- [Official] tview Table supports virtual content via `SetContent(TableContent)` (`GetCell`, `GetRowCount`, `GetColumnCount`), so large tables need not be materialized. https://github.com/rivo/tview/blob/master/table.go
- [Official] tcell: "Reasonable attempts have been made to minimize sending data to terminals, avoiding repeated sequences or drawing the same cell on refresh updates." README ("Performance").
- [Synthesis] Keep View pure and cheap: precompute/cache expensive strings (Lip Gloss styles, wrapped text) in Update when data changes. Window large lists yourself if not using `list`. Throttle high-frequency external events (debounce via `tea.Tick`; there is a `debounce` example) rather than sending a message per byte or line. Don't busy-loop Ticks when idle.

---

## 12. Where guidance conflicts or is contested

1. **NO_COLOR value semantics**: no-color.org says any non-empty value disables color. colorprofile (and so Bubble Tea/Lip Gloss) honors only `ParseBool`-true values. tcell follows the spec.
2. **Ctrl-C**: clig.dev says exit as soon as possible on INT. In raw mode Bubble Tea delivers Ctrl-C as a key, so meeting clig.dev is the app author's job. `WithFilter` can intentionally block quitting with unsaved changes (an official example), which trades against "exit ASAP".
3. **stderr vs stdout for the UI**: Huh renders to stderr by default (stdout in accessible mode). Bubble Tea defaults to stdout. Rendering the UI on stderr keeps stdout clean for data. That is a design choice, not a mandated rule.
4. **Docs lag code**: the viewport README (above) and most third-party tutorials (v1 APIs) are out of date relative to v2 source.
5. **Library choice** (Bubble Tea vs tview) is preference-driven; no primary source compares the two.

---

## Example skeleton (Bubble Tea v2)

Built with `go vet` and `go build` against `charm.land/bubbletea/v2 v2.4.1` and `golang.org/x/term v0.49.0` on Go 1.27.4. **Only the non-interactive path was run** (stdin was not a TTY in the test shell, so `./skel | cat` and `./skel --no-input` both printed `alpha` / `beta` with exit 0). The interactive path compiles but was not run.

```go
package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"os"
	"time"

	tea "charm.land/bubbletea/v2"
	"golang.org/x/term"
)

// ---- domain layer: no TUI imports ----

type Item struct{ Name string }

func ListItems(ctx context.Context) ([]Item, error) {
	select {
	case <-time.After(300 * time.Millisecond): // stand-in for real I/O
		return []Item{{"alpha"}, {"beta"}}, nil
	case <-ctx.Done():
		return nil, ctx.Err()
	}
}

// ---- TUI layer ----

type itemsMsg struct{ items []Item }
type errMsg struct{ err error }

func (e errMsg) Error() string { return e.err.Error() }

func loadItems(ctx context.Context) tea.Cmd {
	return func() tea.Msg { // runs in a goroutine, off the Update path
		items, err := ListItems(ctx)
		if err != nil {
			return errMsg{err}
		}
		return itemsMsg{items}
	}
}

type model struct {
	ctx     context.Context
	items   []Item
	err     error
	loading bool
}

func (m model) Init() tea.Cmd { return loadItems(m.ctx) }

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.KeyPressMsg:
		switch msg.String() {
		case "ctrl+c", "q": // raw mode: ctrl+c arrives as a key, not SIGINT
			return m, tea.Quit
		}
	case itemsMsg:
		m.items, m.loading = msg.items, false
	case errMsg:
		m.err = msg
		return m, tea.Quit
	}
	return m, nil
}

func (m model) View() tea.View {
	if m.loading {
		return tea.NewView("loading...\n")
	}
	s := ""
	for _, it := range m.items {
		s += "  " + it.Name + "\n"
	}
	return tea.NewView(s + "\nq to quit\n")
}

// ---- entry point: choose interactive vs plain ----

func main() {
	noInput := flag.Bool("no-input", false, "never prompt or start the TUI")
	flag.Parse()

	ctx := context.Background()
	interactive := !*noInput &&
		term.IsTerminal(int(os.Stdin.Fd())) &&
		term.IsTerminal(int(os.Stdout.Fd()))

	if !interactive {
		items, err := ListItems(ctx)
		if err != nil {
			fmt.Fprintln(os.Stderr, "error:", err)
			os.Exit(1)
		}
		for _, it := range items {
			fmt.Println(it.Name) // one record per line, no color, no animation
		}
		return
	}

	if os.Getenv("DEBUG") != "" {
		f, err := tea.LogToFile("debug.log", "debug")
		if err != nil {
			fmt.Fprintln(os.Stderr, "fatal:", err)
			os.Exit(1)
		}
		defer f.Close()
	}

	final, err := tea.NewProgram(model{ctx: ctx, loading: true}).Run()
	if err != nil {
		if errors.Is(err, tea.ErrInterrupted) {
			os.Exit(130)
		}
		fmt.Fprintln(os.Stderr, "error:", err)
		os.Exit(1)
	}
	if m, ok := final.(model); ok && m.err != nil {
		fmt.Fprintln(os.Stderr, "error:", m.err)
		os.Exit(1)
	}
}
```

Note on the skeleton: `os.Exit` after `defer f.Close()` skips the deferred close. That is harmless for a log file opened in append mode, but in real code return an exit code from a `run()` function instead.

## Sources

- Bubble Tea README, UPGRADE_GUIDE_V2.md, tea.go, options.go, logging.go, examples/, tutorials/commands: https://github.com/charmbracelet/bubbletea
- Bubble Tea API docs: https://pkg.go.dev/charm.land/bubbletea/v2
- Bubbles README, list/list.go, viewport/viewport.go: https://github.com/charmbracelet/bubbles
- Lip Gloss README: https://github.com/charmbracelet/lipgloss
- Huh README, form.go: https://github.com/charmbracelet/huh
- colorprofile env.go: https://github.com/charmbracelet/colorprofile
- teatest (v1 and v2), x README: https://github.com/charmbracelet/x/tree/main/exp/teatest
- tview doc.go, application.go, table.go, go.mod: https://github.com/rivo/tview
- tcell README, TUTORIAL.md, tscreen.go: https://github.com/gdamore/tcell
- golang.org/x/term: https://pkg.go.dev/golang.org/x/term
- os/signal: https://pkg.go.dev/os/signal ; strconv.ParseBool: https://pkg.go.dev/strconv#ParseBool
- NO_COLOR: https://no-color.org/
- Command Line Interface Guidelines: https://clig.dev/
