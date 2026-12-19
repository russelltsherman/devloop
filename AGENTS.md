## Agent skills

### Issue tracker

Issues and specs live as local markdown under `.devloop/features/<feature>/`. See `docs/agents/issue-tracker.md`.

### Ticket labels

The seven default labels, each string equal to its role (`bug`, `enhancement`, `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/ticket-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md`, `docs/architecture/` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

### Worktrees

Agents' git worktrees live in `.claude/worktrees/<spec-slug>-<NN>/` inside the repo. See `docs/agents/worktrees.md`.

## Running evals

Run a skill's evals from the repo root, one skill at a time, with `--eval-dir evals/<skill>`:

```sh
claude plugin eval ./plugins/devloop --eval-dir evals/<skill> --runs 1 --scaffold --no-publish [--allow-tools ...]
```

With `--eval-dir`, results and the HTML report go to `plugins/devloop/evals/<skill>/results/<timestamp>/`, which `plugins/devloop/.gitignore` ignores (`evals/*/results/`). Don't run the whole suite without `--eval-dir`: results then land in `plugins/devloop/evals/results/`, which isn't ignored. Each skill's README gives its exact command, including the `--allow-tools` it needs. Leave out `--max-cost-usd`: a cap that cuts a run off partway wastes more than it saves.
