# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues. Use the `gh` CLI for all operations.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --json number,title,body,labels,comments`.
- **List issues**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: `gh issue create --parent <parent> ...`, or `gh issue edit <parent> --add-sub-issue <child>` afterwards. Without sub-issues, put `Part of #<parent>` at the top of the child body.
- **Blocking**: GitHub's **native issue dependencies**, the canonical, UI-visible representation. Add an edge with `gh issue create --blocked-by <n>,<n> ...` or `gh issue edit <child> --add-blocked-by <blocker>`. Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Count open blockers**: `gh issue view <n> --json blockedBy --jq '[.blockedBy.nodes[] | select(.state == "OPEN")] | length'` (0 means startable). The field lists closed blockers too, which is why the filter keeps only `OPEN` ones. Don't use the REST `issue_dependencies_summary` for this: it can lag behind a just-added link or a just-closed blocker, and is missing on some issues.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: post the explanation with `gh issue comment <number> --body "..."`, then `gh issue close <number>`. On an already-closed issue, `gh issue close --comment` drops the comment and still exits 0.

Infer the repo from `git remote -v`; `gh` does this automatically when run inside a clone.

File issues only into the user's own repo. Never file into `russelltsherman/devloop` (the repo these skills come from) unless the user owns it. In a fork, `gh` can default to the upstream parent, so before the first `gh issue create` of a session, check the target with `gh repo view --json nameWithOwner` and confirm it with the user if it is not their repo.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Discovery operations

Used by `/devloop:discover`. Each **discovery**, **item** and **fog** patch is an issue. Items and fog are sub-issues of a discovery, and a **child discovery** is a sub-issue of its parent discovery; the top discovery has no parent. Where sub-issues aren't enabled, add the child to a task list in the parent body and put `Part of #<parent>` at the top of the child body.

- **Ensure labels**: `for l in discovery fog research alignment prototype architecture ui-design task; do gh label create "discover:$l" --force; done`. `--force` makes it idempotent, so run it every time you chart.
- **Discovery**: `gh issue create --label discover:discovery`; a child discovery adds `--parent <parent-discovery>`.
- **Item**: `gh issue create --label discover:<type> --parent <discovery>`, where `<type>` is `research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task`. Once claimed, it is assigned to the driving dev.
- **Fog**: `gh issue create --label discover:fog --parent <discovery>`. Never assigned.
- **Move fog to a child discovery**: `gh issue edit <fog> --remove-parent`, then `gh issue edit <fog> --parent <child-discovery>`.
- **Blocking**: see **Blocking** under Conventions.
- **Children**: `gh api graphql -F owner='{owner}' -F repo='{repo}' -F n=<parent> -f query='query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){subIssues(first:100){nodes{number title state assignees{totalCount} labels(first:20){nodes{name}} blockedBy(first:50){nodes{state}}}}}}}'`. One call returns each child's state, labels, assignee count and blockers, in sub-issue order.
- **Frontier query**: of the discovery's children, keep open issues labelled `discover:research`/`alignment`/`prototype`/`architecture`/`ui-design`/`task` (never `discovery` or `fog`) with no assignee and no `OPEN` blocker; first in sub-issue order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then append a context pointer (gist + link) to the discovery's Decisions so far.
- **Graduate fog**: create the items it became, then `gh issue comment <fog> --body "<links to the new items>"` and `gh issue close <fog>`.
- **Rule out of scope**: `gh issue comment <n> --body "<why>"`, then `gh issue close <n> --reason "not planned"`, then add the one-line entry to the discovery's Out of scope section.
- **Arrive**: `gh issue comment <discovery> --body "<handoff surface>"`, then `gh issue close <discovery>`.
