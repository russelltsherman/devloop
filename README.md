# devloop

A [Claude Code](https://code.claude.com) plugin marketplace.

## Install

```sh
claude plugin marketplace add russelltsherman/devloop
claude plugin install devloop@devloop
```

Or inside a Claude Code session:

```
/plugin marketplace add russelltsherman/devloop
/plugin install devloop@devloop
```

## Plugins

| Plugin | Description |
| --- | --- |
| [devloop](plugins/devloop) | Agent skills for agentic engineering across the software development lifecycle, from vague ideation to production deployment. |

## Develop

Test a local checkout:

```sh
claude plugin validate . --strict
claude plugin marketplace add ./
claude plugin install devloop@devloop
```

See [AGENTS.md](AGENTS.md) for layout and how to add a plugin.

## License

[MIT](LICENSE)
