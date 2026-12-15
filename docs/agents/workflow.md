# Working cycle

One issue, one pass through these steps. The human holds the decisions; the agent does the legwork and stops at every gate. Work inline: no subagents unless the human asks for one by name. `/code-review` (step 6b) is the one skill that runs subagents, by design.

| # | Step | How | Output |
|---|---|---|---|
| 0 | Ticket | Pick the issue first. A new idea goes through `/ideate` (grill, milestone, diagram, spec, stories) before it reaches here. Small scope. | Issue on the board, moved to In Progress |
| 1 | Grill | `/grill-with-docs`, at most 15 questions, one at a time, each with a recommended answer. Stop early once decisions settle. Terms go to `GLOSSARY.md`, hard-to-reverse calls to an ADR. | Decisions |
| 2 | Tech pass | List the areas the issue touches and load only the matching skills from the routing table below. | Skills loaded |
| 3 | Plan | Read `docs/architecture/recipes.md` and `docs/architecture/code-glossary.md` (the `code-map` skill). Plan in chat: the recipe(s) the change follows, each new type with its glossary suffix, layer and reference type, behaviours to test, files touched, risks. A type with no glossary suffix, or a step against a recipe, is a divergence: ask first. The human approves in one word. | Approved plan |
| 4 | Implement | Re-read the recipe before its first edit and follow its steps in order. `/implement`, driving `/tdd` one red-green slice at a time. Build and run single tests as you go, the full suite once at the end: `./scripts/test.sh` (single .NET tests: `dotnet test --filter <Name>`; single web tests: `npm --prefix src/web test -- <file>`). No commit or push until the human asks. | Changes in the working tree |
| 5 | Verify | Run the change for real, not only its tests: `./scripts/dev.sh`, then the change in a 360 px-wide browser window at http://localhost:5173, signed in as two different Owners to check one never sees the other's Shop; after deploy, the human opens the Azure address on a real phone. Start from a clean slate (nothing left running from an earlier attempt). Write down every scenario you ran and what you saw. | Scenario list |
| 6 | Security | `/security-review` on the branch diff, before the PR. Check the security rules in `CODING_STANDARDS.md`; for anything touching sign-in, keys or another user's data, walk the abuse cases and give each a test or a recorded accepted cost. | Findings fixed or recorded |
| 6b | Code review | `/code-review main` on the whole branch: Standards, Spec and Performance reviewers in parallel. Fix every hard violation and every unrecorded spec deviation in the same branch. A rule the code has outgrown is amended with a decision-log entry, never worked around. List the judgement calls you left, and why, in the PR. | Findings fixed or recorded |
| 7 | PR | When the human says to release: one commit, one push. `/pr` with the scenarios and the acceptance criteria. Edit a PR description only after the commit it describes is pushed. | PR |
| 8 | Doc sync | `README.md` status, `docs/ideation/decision-log.md`, ADRs, `GLOSSARY.md`, `docs/architecture/`, and any README or skill the change touches. | Docs match the code |
| 9 | Review | The human reviews on GitHub. Fix, reply, resolve the threads. | Resolved threads |
| 10 | Retro | Ask the human to run `/retro` in the same session, before `/clear`. Mechanical misses become checks (a hook, a linter rule, a CI step); judgement calls go to `CODING_STANDARDS.md`. | Environment fixes |
| 11 | Clean up | Leave the machine as you found it: stop what you started, by process id, and delete scratch files. | Nothing running |

Skip `/to-spec` and `/to-tickets` at this scope. Use them only when the work spans several sessions.

## Divergence guard

The established path is whatever is recorded in `GLOSSARY.md`, `docs/adr/`, `docs/ideation/decision-log.md`, the approved plan, `CODING_STANDARDS.md` or `docs/architecture/`.

When an idea, request or edit would depart from it, in ideation or in implementation:

1. Stop. Do not write the code.
2. Name the established decision and where it is recorded.
3. Grill: ask why it should change, what the established path fails to do, and what the change costs. At most 3 questions.
4. Ask the human to choose: keep the established path, or supersede it deliberately.
5. Proceed only after an answer. If the decision is superseded, record it first: append a dated decision-log entry, or add an ADR for a hard-to-reverse call. Never rewrite history.

A change of structure asked for in the middle of a PR (a type moved, an interface reshaped, an endpoint moved) is shown first as a before-and-after call tree in chat, and coded only after a one-word yes.

Applies to architecture, data layout, domain terms, the cycle itself and the coding standards. It does not apply to details the record does not cover.

## Tech routing (step 2)

| Issue touches | Skills |
|---|---|
| Any code | Reuse and simplify before adding code ("Write less code" in `CODING_STANDARDS.md`) |
| Adding or moving a type | `code-map` |
| Module shape, testability | `codebase-design` |
| A hard bug or a slowdown | `diagnosing-bugs` |
| Minimal API endpoints, routing, OpenAPI | `sarthi-dotnet:minimal-api` |
| Any C# | `sarthi-dotnet:modern-csharp-coding-standards` |
| Writing tests, a new behaviour | `tdd` |
| Domain words, an ADR | `domain-modeling` |
| A step only the human can do (Azure portal, secrets) | `wizard` |
| React pages and components | `CODING_STANDARDS.md` (TypeScript and React section); no pack skill |

Load a skill only when the issue touches its area. Each loaded skill costs context for the rest of the session.

## Token management

- **Context window:** keep steps 1 to 3 in one unbroken window, then `/clear` between issues. Each issue starts from the ticket, `GLOSSARY.md`, the ADRs and this file, not from chat history.
- **Where memory lives:** durable decisions go in the repo (`GLOSSARY.md`, `docs/adr/`, `docs/ideation/decision-log.md`) and load only when relevant. Working preferences live in Claude Code's memory index, which is small and loaded every session.
- **Reads:** read the lines you need, not whole files. Search before reading.
- **Output:** short chat replies, normal prose in files and commits.
- **Tests:** single test files while iterating, the full suite once at the end.
