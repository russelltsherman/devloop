# Issue tracker: GitLab

Issues and specs for this repo live as GitLab issues. Use the [`glab`](https://gitlab.com/gitlab-org/cli) CLI for all operations.

## Conventions

- **Create an issue**: `glab issue create --title "..." --description "..."`. Use a heredoc for multi-line descriptions. Pass `--description -` to open an editor.
- **Read an issue**: `glab issue view <number> --comments`. Use `-F json` for machine-readable output.
- **List issues**: `glab issue list -O json` with appropriate `--label` filters.
- **Comment on an issue**: `glab issue note <number> --message "..."`. GitLab calls comments "notes".
- **Apply / remove labels**: `glab issue update <number> --label "..."` / `--unlabel "..."`. Multiple labels can be comma-separated or by repeating the flag.
- **Close**: `glab issue close <number>`. `glab issue close` does not accept a closing comment, so post the explanation first with `glab issue note <number> --message "..."`, then close.
- **Merge requests**: GitLab calls PRs "merge requests". Use `glab mr create`, `glab mr view`, `glab mr note`, etc., the same shape as `gh pr ...` with `mr` in place of `pr` and `note`/`--message` in place of `comment`/`--body`.

Infer the repo from `git remote -v`; `glab` does this automatically when run inside a clone.

## When a skill says "publish to the issue tracker"

Create a GitLab issue.

## When a skill says "fetch the relevant ticket"

Run `glab issue view <number> --comments`.

## Discovery operations

Used by `/devloop:discover`. Each **discovery**, **item** and **fog** patch is an issue. A child (an item, a fog patch, or a **child discovery**) opens its description with `Part of #<parent>` and is linked to its parent discovery; the top discovery has neither. Links are two-way, so the `Part of` line is what tells a child from its parent.

- **Ensure labels**: list existing ones with `glab label list -F json -P 100 --jq '.[].name'`, then `glab label create --name "discover:<l>"` for each of `discovery` `fog` `research` `alignment` `prototype` `architecture` `ui-design` `task` that is missing. `glab label create` has no update flag, so create only the missing ones. Run it every time you chart.
- **Discovery**: `glab issue create --label discover:discovery`; a child discovery adds `--linked-issues <parent> --link-type relates_to` and a description opening `Part of #<parent>`.
- **Item**: `glab issue create --label discover:<type> --linked-issues <discovery> --link-type relates_to`, description opening `Part of #<discovery>`, where `<type>` is `research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task`. Once claimed, it is assigned to the driving dev.
- **Fog**: as an item, with label `discover:fog`. Never assigned.
- **Move fog to a child discovery**: find the link to the old parent with `glab api projects/:id/issues/<fog>/links` (its `issue_link_id`), remove it with `glab api -X DELETE projects/:id/issues/<fog>/links/<issue_link_id>`, link the child with `glab issue note <fog> --message "/relate #<child>"`, and change the `Part of` line to `Part of #<child>`.
- **Blocking**: GitLab's **native blocking link**, the canonical, UI-visible representation. Add it with the `/blocked_by #<n>` quick action, posted as a note (`glab issue note <item> --message "/blocked_by #<blocker>"`). Native blocking links are a Premium/Ultimate feature; on the free tier (or where unavailable) fall back to a `Blocked by: #<n>, #<n>` line at the top of the description. An item is unblocked when every blocker is closed.
- **Frontier query**: list the discovery's links with `glab api projects/:id/issues/<discovery>/links`, keep open issues whose description opens `Part of #<discovery>` and that carry `discover:research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task` (never `discovery` or `fog`), and drop any with an assignee or an open blocker: a native `blocked_by` link to an open issue (`glab api projects/:id/issues/<iid>/links`), or an open issue in the `Blocked by` line; lowest number first.
- **Claim**: `glab issue update <n> --assignee @me`, the session's first write.
- **Resolve**: `glab issue note <n> --message "<answer>"`, then `glab issue close <n>`, then append a context pointer (gist + link) to the discovery's Decisions so far.
- **Graduate fog**: create the items it became, then `glab issue note <fog> --message "<links to the new items>"` and `glab issue close <fog>`.
- **Rule out of scope**: `glab issue note <n> --message "Out of scope: <why>"`, then `glab issue close <n>`, then add the one-line entry to the discovery's Out of scope section. GitLab has no "not planned" close reason, so the note carries it.
- **Arrive**: `glab issue note <discovery> --message "<handoff surface>"`, then `glab issue close <discovery>`.
