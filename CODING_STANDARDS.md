# Coding standards

Read before writing code and again during review. The architecture rules below are **hard rules**: a change that breaks one is refused in review unless an ADR and a decision-log entry that change the rule land first (the divergence guard in `docs/agents/workflow.md`). Anything a linter, a test or a CI step can enforce belongs there instead; this file keeps the judgement calls.

**Consistency beats preference.** Before writing a type, open the nearest existing one of the same kind and copy its shape, naming, folder and registration. Each kind's reference type is named in [`docs/architecture/code-glossary.md`](docs/architecture/code-glossary.md).

**Small, safe, boring.** This is a pilot for 2-3 shops, built by one developer with an agent, on free Azure tiers. Prefer the plain, well-known way. Every field a shop owner must type has to earn its place (D3 in the decision log), and so does every type we write. Correct Stock on hand and one Shop never seeing another's data matter more than anything clever.

## Architecture

The system is one ASP.NET app that serves both the API and the built React pages, on one Azure App Service, with PostgreSQL behind it. See [`docs/architecture/overview.md`](docs/architecture/overview.md) for the diagram.

### 1. Where code lives

| Folder or project | Owns | Never contains |
|---|---|---|
| `src/Skillbridge.Api` | Minimal API endpoints, API contracts (`*Request`, `*Response`), sign-in (ASP.NET Core Identity), the current-Shop provider, the problem handler, `Program.cs`, serving the built React files | Business rules, `DbContext` queries, EF types outside `Program.cs` registration |
| `src/Skillbridge.Core` | Domain models (named from `GLOSSARY.md`), services with the business rules, repository interfaces, `AppException` and `ErrorCode`, options, enums | EF Core, ASP.NET, HTTP types, SQL, anything from Api or Data |
| `src/Skillbridge.Data` | `AppDbContext`, EF configurations, migrations, repositories, the Shop filter and the Shop-stamping interceptor | Business rules, HTTP types, orchestration |
| `src/web` | The React + TypeScript app (Vite): pages, components, the `api/` folder | Business rules the server owns; secrets |
| `tests/Skillbridge.Tests` | Unit tests, integration tests against PostgreSQL in Docker (Testcontainers), API tests | Production code |
| `tests/Skillbridge.ArchitectureTests` | Tests that enforce this file's layer, naming and Shop-filter rules | Production code |
| `infra/` | Bicep for the Azure resources | Secrets |
| `scripts/` | `dev.sh`, `test.sh`, the pre-commit runner and its steps | Application code |

### 2. Dependency direction

- `Api → Core ← Data`. Core references nothing of ours and no framework beyond the .NET base library.
- `Api` references `Data` **only** to register it in `Program.cs`. Endpoints never use `AppDbContext` or a Data type; they call a Core service.
- An interface lives in Core; its implementation lives in the project that owns the concern (repositories in Data, the current-Shop provider in Api).
- The React app talks to the server only through HTTP, only from `src/web/src/api/`.

Enforced by `tests/Skillbridge.ArchitectureTests`.

### 3. One model per boundary

- **API contracts** (`*Request`, `*Response`) are what the browser sees. They live in Api and never leave it. What a client may see is decided there alone.
- **Domain models** (`Product`, `Sale`, `StockMovement`, ...) live in Core. They carry no EF attributes and no HTTP detail.
- EF Core maps the domain models directly through `*Configuration` classes in Data. There is no third "entity" model: one fewer copy of every noun (decision log D17).
- Mapping between contracts and domain models is a pair of small static methods on the contract (`ToModel`, `FromModel`). No mapping library.

### 4. Reuse before you write

The kinds of type and their meanings are in [`docs/architecture/code-glossary.md`](docs/architecture/code-glossary.md), and the steps for each kind of change are in [`docs/architecture/recipes.md`](docs/architecture/recipes.md). Review a change against the recipe it should have followed.

- Logic two types share moves into a shared base or an injected service, never into a copy or a static helper.
- Stock on hand is always the sum of Stock movements, computed in one repository method. Never store or recompute it anywhere else.

### 5. Naming

- Every type takes a suffix from the code glossary, with that suffix's folder and registration. A new kind of type is added to the glossary in the same PR.
- Domain words come from `GLOSSARY.md` only: `Product`, never `Item`; `Sale`, never `Order`; `StockMovement`, never `Transaction`. A new domain word goes into the glossary in the same PR.
- No `Helper`, `Manager`, `Utils` or `Misc` names: they say nothing about what the type does.
- React: pages are `{Name}Page.tsx`, components are `PascalCase.tsx`, hooks are `use{Name}.ts`, files in `api/` are named after the domain word (`products.ts`, `sales.ts`).

### 6. Configuration

- No environment value in code. Connection strings, URLs and tuning values reach the app as configuration (`appsettings.*.json` for non-secrets, App Service settings and user secrets for secrets).
- Every setting group is an `*Options` class bound with `ValidateOnStart()`. A setting with no value stops the app at start-up instead of falling back silently.
- Secrets never enter the repo: not in `appsettings.json`, not in `.env`, not in Bicep parameters files.

### 7. Errors

- A failure the caller must see is an `AppException` carrying an `ErrorCode`. A new condition is a new `ErrorCode` value, not a new exception class, and never a `null`, a `false` or a magic status from deep inside.
- `ProblemExceptionHandler` is the one place that turns an `AppException` into an HTTP problem response. Endpoints have no `try`/`catch`.
- Catch only a specific, expected condition, and name it.

### 8. State and concurrency

- A Sale and its Stock movements are saved in one database transaction: all or nothing.
- Saving a Sale twice from a double tap must not record it twice: the client sends a Sale id it generated, and the database's unique key rejects the repeat.
- Concurrency is the database's job (transactions, unique keys), never in-memory flags. The app keeps no state in memory between requests.
- No loop that awaits one database call per item when one query will do.

### 9. Performance and resource use (strict)

Hard rules, checked in every `/code-review`. The **reference environment** is a low-cost Android phone on a mobile data connection, talking to an App Service on the Free (F1) tier: what is slow or leaks there is a defect, whatever a fast laptop shows.

- **No dead or repeated code.** A change deletes what it makes unused. The same logic written twice is extracted once.
- **No redundant calls.** One request per thing shown, asking only for what is read. A write returns what the caller shows next. On the server, each row is read once per request; no query per row (Stock on hand for a list of Products is one grouped query).
- **No leaks.** Everything started is stopped: listeners, timers, subscriptions, in-flight requests, disposables.
- **Small pages.** Keep the React bundle small: no UI framework, no library for what a few lines of CSS or the platform already does.
- **Never trap the user.** Back, close and cancel work in every state, loading and error included. No wait without a timeout. A slow first request (the F1 tier waking up) shows a loading state, never a blank screen.

## Code

- **Write less code.** A small, safe, well-known package before hand-written boilerplate; check its licence and known vulnerabilities first.
- **A fixed set of values is an enum**, not a bag of string constants (`Unit`, `StockMovementType`, `ErrorCode`).
- **Types are short and single-purpose.**
- **No comments.** Rename, extract or simplify instead; the reason for a decision goes in an ADR or `docs/ideation/decision-log.md`. Enforced by `scripts/pre-commit.d/no-new-comments.sh`.
- **No checks the platform already enforces.** Do not re-check what the framework, the database constraints or TypeScript already guarantee.

### C#

- .NET 10, nullable reference types on, warnings as errors, the .NET analyzers on.
- Records for domain models and contracts; `required` and `init` over constructors with long parameter lists.
- Money and quantities are `decimal`. Quantities may be fractional (kg, litre).
- Every async method takes a `CancellationToken` and passes it on.
- Follow the `sarthi-dotnet:modern-csharp-coding-standards` and `sarthi-dotnet:minimal-api` skills where this file is silent.

### TypeScript and React

- TypeScript `strict`. No `any`; no non-null `!` to silence the compiler.
- Server data goes through TanStack Query hooks in `src/web/src/api/`. Pages and components never call `fetch`. Enforced by an ESLint import rule.
- Plain CSS, mobile-first; touch targets at least 44 px.
- Prices are shown in rupees (`₹`, `en-IN` number format); the server stores amounts, the browser formats them.

## Tests

- Every behaviour a change adds has a test that fails without it.
- Fakes only at the external seams; storage is tested against real PostgreSQL in Docker (Testcontainers), never an in-memory database.
- **A test helper that needs a new production member is a design smell.**
- Local, test and production run the same code. What a local stack fakes is configured from outside, never an `if (local)` branch.
- Every endpoint that reads or writes Shop data has a test that a second Shop's Owner gets 404.
- Stock rules (a Sale lowers Stock on hand, an Adjustment needs a reason, selling below zero is allowed) are tested at the service level, then once through the API.

## Security and endpoints

`/security-review` checks these before the PR (step 6 of `docs/agents/workflow.md`).

- **Every endpoint requires a signed-in Owner** through its route group's `RequireAuthorization()`. Only sign-in itself is anonymous; any other anonymous endpoint needs an ADR first.
- **No cross-Shop reads.** The Shop comes only from the signed-in Owner (`ICurrentShopProvider`), never from a request field. Another Shop's id gets 404, not 403. Never build a query by concatenating request text.
- **Stateless and idempotent.** No per-instance memory; a repeated call is safe.
- **Bounded.** Maximum body size, string lengths and line counts on every input; every list is paged.
- **Sign-in is protected:** account lockout after repeated failures and a rate limit on the sign-in endpoint. Cookies are `HttpOnly`, `Secure`, `SameSite=Strict`.
- **Cancellable.** Every I/O call takes a cancellation token or timeout.
- **Abuse cases are walked, not just the happy path.** A change that touches sign-in or a Shop's data lists who holds what and what each may get (a stolen session, a shared phone at the counter, a deleted Owner, the logs, URLs and backups). Each row has a test or a recorded accepted cost.

## Changes that need more than code

A change to the API, infrastructure or data layout updates, in the same PR: `README.md`, the decision log, the ADR it touches, `GLOSSARY.md` for any new or renamed domain word, and `docs/architecture/` where it describes the change.
