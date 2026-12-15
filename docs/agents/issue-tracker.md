# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues in `bgandhi1709/skillbridge-trial`. Use the `gh` CLI for all operations.

## Board

- **Project:** `skillbridge-trial`, number `4`, owner `bgandhi1709` (https://github.com/users/bgandhi1709/projects/4).
- **Status field:** `Todo`, `In Progress`, `Done`. Field id `PVTSSF_lAHOAp9UDs4Bv9sazht734U`; option ids `Todo` = `f75ad846`, `In Progress` = `47fc9ee4`, `Done` = `98236657`. Project id `PVT_kwHOAp9UDs4Bv9sa`.
- **Epics are milestones.** There is no epic issue type: a spec issue and its stories share one milestone. Only the current milestone exists; the next one is created when it is ideated.
- **No labels.** The milestone says which release a story belongs to, Status says where it is, and each story opens with the business value it delivers.
- **Add an issue to the board:** `gh project item-add 4 --owner bgandhi1709 --url <issue-url>`; it lands in `Todo`.
- **Move a card:** find its item id with `gh project item-list 4 --owner bgandhi1709 --format json`, then `gh project item-edit --project-id PVT_kwHOAp9UDs4Bv9sa --id <item-id> --field-id PVTSSF_lAHOAp9UDs4Bv9sazht734U --single-select-option-id <option-id>`. Move to `In Progress` when work on the story starts, to `Done` when its commit is approved.

## What next

The next story is the lowest-numbered open issue in the current milestone with Status `Todo` and no open blocker. Issues are created in build order. A story only the human can do (a portal step, a manual check) opens with **For you:** and lists the exact steps.

## Conventions

- **Create an issue**: `gh issue create --title "..." --milestone "<milestone title>" --body "..."`. Use a heredoc for multi-line bodies. The body opens with the business value, then the acceptance criteria.
- **Read an issue**: `gh issue view <number> --comments`.
- **List issues**: `gh issue list --state open --milestone "<milestone title>" --json number,title,body,comments`.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Close**: `gh issue close <number> --comment "..."`

Infer the repo from `git remote -v`; `gh` does this automatically when run inside a clone.

## Blocking

Use GitHub's native issue dependencies: `gh api --method POST repos/bgandhi1709/skillbridge-trial/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is `gh api repos/bgandhi1709/skillbridge-trial/issues/<n> --jq .id`. Where that fails, put `Blocked by: #<n>` at the top of the body. A story is unblocked when every blocker is closed.

## Pull requests as a triage surface

**PRs as a request surface: no.**

## When a skill says "publish to the issue tracker"

Create a GitHub issue in the current milestone and add it to the board.

## When a skill says "fetch the relevant ticket"

Run `gh issue view <number> --comments`.

## When a skill says to apply a label

This repo uses no labels. Map the role to the board instead: `needs-triage` and `needs-info` become a comment on the issue asking the human; `ready-for-agent` is Status `Todo`; `ready-for-human` is a body that opens with **For you:**; `wontfix` is closing the issue with the reason.
