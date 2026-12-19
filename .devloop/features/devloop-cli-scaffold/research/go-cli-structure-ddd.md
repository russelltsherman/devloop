# Idiomatic Go CLI project structure with domain-driven design (DDD)

Researched 2026-12-18. Scope: how to lay out a Go command-line interface (CLI) module, and how far domain-driven design (DDD) should shape it.

## Provenance labels

Every claim carries one of these tags:

- **[GO]**: official Go project guidance (go.dev, the Go spec, cmd/go docs, Go wiki Code Review Comments, Go blog, Effective Go, Go team members' statements).
- **[GOOGLE]**: Google's Go Style Guide (google.github.io/styleguide/go). It is not the Go project, but it is published by the language's originating organization. Its own index rates "Best Practices" as neither normative nor canonical, and "Style Decisions" as normative but not canonical ([index](https://google.github.io/styleguide/go/)).
- **[LIB]**: a CLI library's own docs or source (cobra, standard `flag`).
- **[DDD]**: DDD authors' own material (Martin Fowler's bliki, which also quotes Eric Evans; Alistair Cockburn for ports and adapters).
- **[SYNTH]**: my synthesis, or community convention with no primary source. Treat these as recommendations, not as established rules.

## 1. Module and directory layout

### What official Go guidance says

- **[GO]** The simplest command is one directory of `package main` files: "The simplest program can consist of a single Go file where `func main` is defined." ([Organizing a Go module, "Basic command"](https://go.dev/doc/modules/layout))
- **[GO]** Supporting packages go in `internal/`: "Initially, it's recommended placing such packages into a directory named `internal`" and "It's recommended to keep packages in `internal` as much as possible." The stated reason is that "we're free to refactor its API and generally move things around without breaking external users." (same page, "Package or command with supporting packages" and "Multiple packages")
- **[GO]** "each package has its own directory, and can be structured hierarchically." (same page, "Multiple packages")
- **[GO]** `cmd/` is a convention, not a requirement: "A common convention is placing all commands in a repository into a `cmd` directory; while this isn't strictly necessary in a repository that consists only of commands, it's very useful in a mixed repository that has both commands and importable packages". With several binaries, "A top-level `internal` directory can contain shared packages used by all commands." (same page, "Multiple commands" and "Packages and commands in the same repository")
- **[GO]** Self-contained binaries keep their logic in `internal/`: "it's recommended to keep the Go packages implementing the server's logic in the `internal` directory." The page's own server example tree is `internal/auth`, `internal/metrics`, `internal/model`, plus `cmd/api-server/main.go` and `cmd/metrics-analyzer/main.go`. (same page, "Server project")
- **[GO]** The compiler enforces `internal`: "Code in or below a directory named "internal" is importable only by code that shares the same import path above the internal directory." ([cmd/go, "Internal packages"](https://pkg.go.dev/cmd/go#hdr-Internal_packages))
- **[GO]** The layout page never mentions `pkg/`, "domain", or "layer". I searched the page HTML for those strings and got no matches.

### golang-standards/project-layout is not a Go standard

- **[GO]** Russ Cox (Go tech lead at the time) opened [golang-standards/project-layout#117](https://github.com/golang-standards/project-layout/issues/117). He wrote: "the vast majority of packages in the Go ecosystem do not put the importable packages in a pkg subdirectory", "what is described here is just very complex, and Go repos tend to be much simpler", and "It is unfortunate that this is being put forth as "golang-standards" when it really is not."
- The often-quoted "minimal layout is LICENSE, go.mod, README" line comes from a later commenter in that thread (cep21), not from Russ Cox. Don't attribute it to the Go team.
- **[SYNTH]** For a binary-only CLI, skip `pkg/`, `api/`, `configs/`, `build/` and the other project-layout directories unless you have a concrete need.

## 2. Where the CLI command layer sits

- **[LIB]** Cobra's user guide: "typically a Cobra-based application will follow the following organizational structure", meaning `appName/main.go` plus `appName/cmd/*.go`, with the root command in `cmd/root.go`. It also says "typically the main.go file is very bare. It serves one purpose: initializing Cobra." It opens with "While you are welcome to provide your own organization". ([cobra user_guide.md](https://github.com/spf13/cobra/blob/main/site/content/user_guide.md))
- **[LIB]** Cobra's guide gives no explicit advice on keeping business logic out of commands. Its example `Run` body is just `// Do Stuff Here`.
- **Conflict to know about:** cobra's generator layout puts command code in a top-level, importable `cmd/` package (`appName/cmd`). In the Go layout doc, `cmd/<prog>/` holds one `main` package per binary. Both use the name `cmd/` for different things. **[SYNTH]** For a DDD-shaped CLI, keep `main` in `cmd/<app>/main.go` and put cobra command definitions in `internal/cli` (or `internal/cmd`). The command tree then stays non-importable, which is in the spirit of the Go guidance.
- **[GOOGLE]** "You are not required to place each subcommand in a separate package, and it is often not necessary to do so." And: "If your code can be used both as a library and as a binary, it is usually beneficial to separate the CLI code and the library, making the CLI just one more of its clients." ([Best Practices, "Complex command-line interfaces"](https://google.github.io/styleguide/go/best-practices#complex-command-line-interfaces))
- **[GOOGLE]** The same section lists cobra and google/subcommands and recommends subcommands "If you don't have a preference". It also warns: "cobra command functions should use `cmd.Context()` to obtain a context rather than creating their own root context with `context.Background`."
- **[GOOGLE]** "Flags must only be defined in `package main` or equivalent. General-purpose packages should be configured using Go APIs, not by punching through to the command-line interface". ([Style Decisions, "Flags"](https://google.github.io/styleguide/go/decisions#flags))
- **[LIB]** You can build subcommands with the standard library alone: "The FlagSet type allows one to define independent sets of flags, such as to implement subcommands in a command-line interface." ([flag package source doc](https://github.com/golang/go/blob/master/src/flag/flag.go))
- **[LIB]** Cobra supports `RunE func(cmd *Command, args []string) error`; "If you wish to return an error to the caller of a command, `RunE` can be used." (user guide; field in [command.go](https://github.com/spf13/cobra/blob/main/command.go))
- **[SYNTH]** In DDD and ports-and-adapters terms, the CLI layer is a **driving (primary) adapter**. It parses flags and arguments into an application-service call, then renders the result. It holds no business rules. Cockburn's intent statement names this case directly: "Allow an application to equally be driven by users, programs, automated test or batch scripts". **[DDD]** ([Cockburn, Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/))

## 3. Mapping DDD concepts onto Go packages

### The DDD definitions (from the authors)

- **[DDD]** Bounded context: "DDD deals with large models by dividing them into different Bounded Contexts". Also "Different contexts may have completely different models of common concepts" and "you need a different model when the language changes." ([Fowler, BoundedContext](https://martinfowler.com/bliki/BoundedContext.html))
- **[DDD]** Evans' classification: Entity is "Objects that have a distinct identity that runs through time and different representations". Value Object is "Objects that matter only as the combination of their attributes". Service is "A standalone operation within the context of your domain." ([Fowler, EvansClassification](https://martinfowler.com/bliki/EvansClassification.html))
- **[DDD]** "value objects should be immutable." ([Fowler, ValueObject](https://martinfowler.com/bliki/ValueObject.html))
- **[DDD]** Aggregate: "a cluster of domain objects that can be treated as a single unit". Also "Any references from outside the aggregate should only go to the aggregate root" and "Transactions should not cross aggregate boundaries." ([Fowler, DDD_Aggregate](https://martinfowler.com/bliki/DDD_Aggregate.html))
- **[DDD]** Repository: "Mediates between the domain and data mapping layers using a collection-like interface for accessing domain objects." ([Fowler, PoEAA Repository](https://martinfowler.com/eaaCatalog/repository.html))
- **[DDD]** Application layer, as Evans describes it (quoted by Fowler): "This layer is kept thin. It does not contain business rules or knowledge, but only coordinates tasks and delegates work" to domain objects. ([Fowler, AnemicDomainModel](https://martinfowler.com/bliki/AnemicDomainModel.html))
- **[DDD]** Port: "A port identifies a purposeful conversation." Adapter: "For each external device there is an adapter that converts the API definition" to what the device needs. ([Cockburn](https://alistair.cockburn.us/hexagonal-architecture/))
- Source gap: I fetched Evans' own *DDD Reference* PDF ([domainlanguage.com](https://www.domainlanguage.com/ddd/reference/), CC BY 4.0), but couldn't extract text from it (custom font encoding). Every Evans definition above comes through Fowler's bliki, not Evans' text directly. I did not consult Vaughn Vernon's material.

### How the concepts map to Go (synthesis, grounded in the Go rules cited)

| DDD concept | Idiomatic Go mapping | Grounding |
|---|---|---|
| Bounded context | One package (or a small package subtree) under `internal/`, named after the context in the domain's language (`internal/billing`, `internal/inventory`). Go packages already give you a boundary with an exported API and an import graph. | [SYNTH], built on [GO] internal rule and package-naming rules |
| Entity | Exported struct with an identity field. Behavior lives in methods, with unexported fields guarded by constructors (`billing.NewInvoice(...)`). | [SYNTH]; Fowler's anemic-model critique [DDD] |
| Value object | Small struct or named type, passed and returned **by value**, with no setters. Equality via `==` when all fields are comparable. Validate in the constructor. | [SYNTH]; immutability [DDD] |
| Aggregate | The root is the only exported mutable type. Inner types are unexported or immutable. One repository per aggregate root. | [SYNTH]; root and transaction rules [DDD] |
| Repository | An interface **declared in the consuming package** (the domain or application package), with an implementation in an adapter package (`internal/billing/sqlite`, `internal/storage/fs`). | [GO] Code Review Comments "Interfaces"; [DDD] Repository |
| Domain service | A plain function or method in the context package. No `Service` interface unless a real substitution need exists. | [GOOGLE] "Avoid unnecessary interfaces" |
| Application service / use case | A struct in the context package (or `internal/<ctx>/app`) that takes ports as fields and orchestrates. Keep it thin. | [DDD] Evans via Fowler; [SYNTH] placement |
| Driving adapter | Cobra or `flag` command code in `internal/cli`, plus `main`. | [SYNTH]; [DDD] Cockburn |
| Driven adapter | Packages that implement repository or client interfaces: filesystem, HTTP API, database. | [SYNTH]; [DDD] Cockburn |
| Composition root | `cmd/<app>/main.go` (or `internal/cli/root.go`) builds the concrete adapters and injects them. | [SYNTH]; [GOOGLE] flags only in main |

## 4. Naming conventions

- **[GO]** "Avoid meaningless package names like util, common, misc, api, types, and interfaces." ([Code Review Comments, "Package Names"](https://go.dev/wiki/CodeReviewComments#package-names))
- **[GO]** Putting all interfaces in one `api`, `types` or `interfaces` package "is a mistake". Such packages suffer "the same problems as those named `util` or `common`, growing without bound, providing no guidance to users, accumulating dependencies, and colliding with other imports." ([Go blog, Package names, "Don't use a single package for all your APIs"](https://go.dev/blog/package-names))
- **[GO]** No stutter: "if you are in package chubby, you don't need type ChubbyFile" ([Code Review Comments](https://go.dev/wiki/CodeReviewComments#package-names)). "The HTTP server provided by the `http` package is called `Server`, not `HTTPServer`." ([Go blog](https://go.dev/blog/package-names)) The constructor of the only type is `ring.New`, not `ring.NewRing`. ([Effective Go, "Package names"](https://go.dev/doc/effective_go#package-names))
- **[GO]** "Good package names are short and clear. They are lower case, with no `under_scores` or `mixedCaps`." Also: "Avoid giving a package a name that is commonly used in client code" (`bufio` not `buf`). ([Go blog](https://go.dev/blog/package-names))
- **[GOOGLE]** "Naming a package just `util`, `helper`, `common` or similar is usually a poor choice". ([Best Practices, "Util packages"](https://google.github.io/styleguide/go/best-practices#util-packages))
- **On `models`:** the official lists of bad names do **not** include `model` or `models`, and the Go layout page's own server example has `internal/model`. The common advice against a project-wide `models` package is **community convention [SYNTH]**. It extends the official "api/types" argument: a shared bag of every struct grows without bound and couples everything. For DDD, put each type in its bounded-context package (`billing.Invoice`), not in `models.Invoice`.
- **[SYNTH]** DDD's ubiquitous language and Go's naming rules point the same way. The package name is the context noun, the identifiers are domain terms, and the qualified name reads like domain prose (`billing.Invoice`, `inventory.SKU`).

## 5. Dependency direction and interfaces

- **[GO]** "Go interfaces generally belong in the package that uses values of the interface type". Also: "The implementing package should return concrete (usually pointer or struct) types". Also: "Do not define interfaces before they are used" and "Do not define interfaces on the implementor side of an API "for mocking"". ([Code Review Comments, "Interfaces"](https://go.dev/wiki/CodeReviewComments#interfaces))
- **[GOOGLE]** "Accept interfaces, return concrete types" is a named practice (GoTip #49). Also: "The consumer should define only the methods they actually use". And: "Just because you are designing a "service" or a "repository" or similar pattern doesn't mean you need a named interface type". ([Best Practices, "Interfaces"](https://google.github.io/styleguide/go/best-practices#interfaces))
- **[GO]** Import cycles are illegal: "It is illegal for a package to import itself, directly or indirectly". ([Go spec, "Import declarations"](https://go.dev/ref/spec#Import_declarations)) That rule forces a DAG (directed acyclic graph) of packages, so the dependency direction you choose is enforced.
- **[GOOGLE]** "Introducing interfaces to break dependency cycles is often a signal of improperly structured packages." (Best Practices, "Avoid unnecessary interfaces")
- **[GO]** Pike proverbs: "The bigger the interface, the weaker the abstraction." and "A little copying is better than a little dependency." ([go-proverbs.github.io](https://go-proverbs.github.io/), Gopherfest 2015 talk)
- **[SYNTH]** Resulting dependency direction: `cmd/<app>` → `internal/cli` → `internal/<context>` (domain + application) ← `internal/<context>/<adapter>`. The domain package imports nothing from cli or adapters. Adapters import the domain to satisfy its consumer-defined interfaces. `main` wires concrete types together.

### Contested points

1. **"Return structs" vs. returning interfaces.** Effective Go ("Generality") says: "If a type exists only to implement an interface and will never have exported methods beyond that interface, there is no need to export the type itself... the constructor should return an interface value". Example: `crc32.NewIEEE` returns `hash.Hash32`. ([Effective Go](https://go.dev/doc/effective_go#generality)) Google's guide also lists encapsulation and `error` as cases where returning an interface is idiomatic. "Return concrete types" is a default, not an absolute.
2. **Consumer-defined vs. producer-defined interfaces.** Google's guide carves out producer-side interfaces when "The interface is the product" (io.Writer), to prevent many identical copies ("Prevent interface bloat"), or to resolve cycles. A DDD repository interface used by several application services in one context can reasonably live once in the domain package. That is still the consumer side relative to the adapter.
3. **Cobra's top-level `cmd/` package vs. Go's `cmd/<prog>/main`.** See section 2.
4. **Package-per-layer vs. package-per-domain.** No official Go doc uses the words "layer" or "domain" (checked on the layout page). The official guidance pushes toward meaningful, cohesive packages and away from generic ones. Google's guide says "if the user must import both packages in order to use either in any meaningful way, combining them together is usually the right thing to do" ([Best Practices, "Package size"](https://google.github.io/styleguide/go/best-practices#package-size)). **[SYNTH]** That favors package-per-bounded-context, with layers as files or sub-packages inside it. It argues against top-level `domain/`, `application/`, `infrastructure/` packages that each span every context, a common port of Java/C# DDD templates.

## 6. Testability

- **[LIB]** Cobra exposes test seams on `*Command`: `SetArgs` ("particularly useful when testing", per its doc comment), `SetOut`, `SetErr`, `SetIn`, `ExecuteContext`. ([cobra command.go](https://github.com/spf13/cobra/blob/main/command.go)) **[SYNTH]** Build the root command with a constructor (`func NewRootCmd(deps) *cobra.Command`) instead of package-level globals plus `init()`. Tests can then inject fakes and capture output. Cobra's generated layout uses globals, so this is a deliberate deviation.
- **[GOOGLE]** "Do not export a test double implementation of an interface from an API that consumes it." When doubles are needed, "These testing facilities should be isolated within a dedicated package". (Best Practices, "Avoid unnecessary interfaces")
- **[GOOGLE]** "Libraries should not force their clients to use APIs that rely on global state." (Best Practices, "Global state")
- **[DDD]** Hexagonal intent: an application "developed and tested in isolation from its eventual run-time devices and databases"; Cockburn substitutes "an in-memory mock" for secondary actors. ([Cockburn](https://alistair.cockburn.us/hexagonal-architecture/))
- **[SYNTH]** Test pyramid for a CLI: pure unit tests on domain types (no fakes needed), application-service tests with in-memory adapters, and a thin set of command tests that drive `NewRootCmd` with `SetArgs`/`SetOut`.

## 7. Where DDD is overkill for a CLI

- **[DDD]** Fowler: DDD "is particularly suited to complex domains, where a lot of often-messy logic needs to be organized." ([Fowler, DomainDrivenDesign](https://martinfowler.com/bliki/DomainDrivenDesign.html)) The implied converse: thin domains get little from it.
- **[GOOGLE]** "The most common mistake is creating an interface before a real need exists." Also: "Consolidated packages are often preferred over too many too small packages that fail to stand on their own." (Best Practices, "Interfaces")
- **[GO]** Russ Cox on project-layout: "Go repos tend to be much simpler." (issue #117)
- **[SYNTH]** Signs DDD tactical patterns are overkill:
  - The CLI is a thin wrapper over one external API, or a file transformer with no persistent state or invariants.
  - There is one bounded context and under a few thousand lines.
  - A "repository" would have exactly one implementation and no test that needs a substitute.
  - The aggregates would be plain data with no invariants. That is the anemic model Fowler warns about, so the ceremony buys nothing.
- **[SYNTH]** What usually stays useful even in a small CLI: the strategic parts. Use ubiquitous-language naming, keep command parsing separate from logic, keep everything in `internal/`, and do composition in `main`. Use a flat `package main` or `main` + one `internal/<app>` package, and split only when a second cohesive concept appears.

## 8. Example tree [SYNTH]

A medium CLI with two bounded contexts. Every rule it follows is cited above; the arrangement itself is my synthesis.

```
mytool/
  go.mod                         module example.com/mytool
  README.md
  cmd/
    mytool/
      main.go                    composition root: build adapters, inject, call cli.Execute(ctx)
  internal/
    cli/                         driving adapter (cobra or flag); no business rules
      root.go                    func NewRootCmd(app *App) *cobra.Command
      invoice.go                 `mytool invoice create|list` -> billing.Service
      stock.go                   `mytool stock adjust` -> inventory.Service
      output.go                  table/JSON rendering
      root_test.go               SetArgs/SetOut-driven tests with fakes
    billing/                     bounded context: package name = context noun
      invoice.go                 type Invoice (aggregate root, entity)
      money.go                   type Money (value object, passed by value)
      service.go                 type Service struct{ invoices Invoices; ... } (application service)
      repository.go              type Invoices interface{ Get(...); Save(...) } (port, consumer-defined)
      billing_test.go
      sqlite/                    driven adapter: implements billing.Invoices
        invoices.go
      billingtest/               optional in-memory fake, isolated per Google guidance
        invoices.go
    inventory/                   second bounded context; own model of "Product"
      item.go
      service.go
      repository.go
      fs/                        driven adapter backed by local files
        items.go
    config/                      loads config file/env into plain structs; flags stay in cli/main
      config.go
```

Notes on the tree:
- Context packages hold no `domain/`, `app/`, `infra/` sub-split. Each context starts as one package, with layers separated by file. Add sub-packages only for adapters, which carry their own dependencies.
- `billing` never imports `cli`, `sqlite`, or `inventory`. If the two contexts must talk, the consumer defines a small interface, or `main`/`cli` coordinates both. That keeps the import graph acyclic.
- For a small CLI, collapse everything to `cmd/mytool/main.go` + `internal/mytool/`, or a single `package main`.

## Sources

- Go: Organizing a Go module, https://go.dev/doc/modules/layout
- Go: cmd/go Internal packages, https://pkg.go.dev/cmd/go#hdr-Internal_packages
- Go spec, Import declarations, https://go.dev/ref/spec#Import_declarations
- Go wiki: Code Review Comments, https://go.dev/wiki/CodeReviewComments
- Go blog: Package names, https://go.dev/blog/package-names
- Effective Go, https://go.dev/doc/effective_go
- Go Proverbs (Rob Pike), https://go-proverbs.github.io/
- Russ Cox, golang-standards/project-layout#117, https://github.com/golang-standards/project-layout/issues/117
- Google Go Style Guide (index, decisions, best practices), https://google.github.io/styleguide/go/
- Cobra user guide, https://github.com/spf13/cobra/blob/main/site/content/user_guide.md ; cobra command.go, https://github.com/spf13/cobra/blob/main/command.go
- Go flag package source, https://github.com/golang/go/blob/master/src/flag/flag.go
- Fowler bliki: BoundedContext, DDD_Aggregate, ValueObject, EvansClassification, DomainDrivenDesign, AnemicDomainModel; PoEAA Repository, https://martinfowler.com/
- Alistair Cockburn, Hexagonal Architecture, https://alistair.cockburn.us/hexagonal-architecture/
- Eric Evans, DDD Reference (located, text not extracted), https://www.domainlanguage.com/ddd/reference/
