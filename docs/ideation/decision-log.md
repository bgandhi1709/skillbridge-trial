# Decision log

Decisions from grilling and design sessions that no ADR holds. Number each entry (D1, D2, ...) and date its section. Revise an entry by adding a new, dated one below it rather than rewriting history.

## 2026-12-15: adopting the working cycle

### D1. The human holds the gates
The agent plans, builds, verifies and reviews; the human approves the plan, the commit, the push and the merge. See [ADR 0001](../adr/0001-adopt-the-sarthi-working-cycle.md).

## 2026-12-15: the first release

The problem: small local shops in India track stock in notebooks or Excel, and do not know what is available, what to reorder, or what sells.

### D2. The daily job is recording a counter sale
The app is opened to record a sale at the counter; Stock on hand follows from the Sales. Stock management is the second priority. Customer orders (placed now, fulfilled later) are out of the first release.

### D3. As little data entry as possible
Every field must earn its place. A Product needs only a name and a price; Unit defaults to piece, Reorder level is optional. Products are picked at the counter by typing a few letters.

### D4. One responsive web app for phone, tablet and laptop
The owner's device varies, so the app runs in the browser on all of them. No app-store app in the first release. Leading stack option: TypeScript front end, .NET back end (settled in the architecture step).

### D5. Stock is a trail of Stock movements
Opening stock, Stock receipts (supplier and cost optional), Adjustments (reason required) and Sales each record a Stock movement; Stock on hand is their sum. No full supplier purchases in the first release.

### D6. Low stock is a flag and a list, not a notification
A Product at or below its optional Reorder level is highlighted and listed. No push, email or WhatsApp alerts yet.

### D7. A Sale is lines and a total, no tax, nothing printed
No GST invoice and no receipt in the first release; the tax rules are not yet known. A wrong Sale is fixed with an Adjustment; voiding comes later.

### D8. Selling below zero is allowed
Opening counts will be wrong at first, and the app must never block a customer at the counter. Stock on hand may go negative and the Product shows as Low stock.

### D9. A price change does not touch past Sales
Each Sale line keeps the price it was sold at.

### D10. Pilot: 2-3 shops, one Owner each, invite-only
Each Owner signs in and sees only their own Shop's data; the developer creates the accounts. No public sign-up, employees or branches yet, but every record belongs to a Shop from day one so they can be added.

### D11. Constraints
Usable pilot in 4 weeks. Hosted on Azure on a free subscription, in an Indian region (the shops are in India). The developer is not a DevOps specialist: deployment must happen on its own on merge, set up as part of the walking skeleton.

### D12. Plan one milestone at a time
Only the MVP milestone exists in the tracker. Planning is a GitHub Projects board with Status (Todo, In Progress, Done), milestones as epics, and no labels.

## 2026-12-15: the architecture (issue #1)

Diagram and details: `docs/architecture/overview.md`.

### D13. React + TypeScript (Vite) for the screens
A plain web app that works in every phone browser. Blazor was rejected for its slow first load on cheap phones; Expo for web was rejected because no installable app is planned yet.

### D14. PostgreSQL B1ms through EF Core
See [ADR 0002](../adr/0002-postgresql-with-ef-core.md). On subscription `lantern-subs` (Azure free account), Central India. Free for 12 months; decide before 2027-12 whether to pay about $13-17 a month or move.

### D15. App Service Free (F1), stay free
The developer wants hosting free and DevOps minimal. We accept that the app sleeps after about 20 idle minutes and the first request then takes 10-20 seconds; screens show a loading state. Upgrading to B1 is one Bicep value. Container Apps and Functions were rejected as more DevOps to learn.

### D16. Username and password with ASP.NET Core Identity; React served by the API
See [ADR 0003](../adr/0003-identity-cookie-sign-in-one-app.md). One App Service, one address, one deploy; no Static Web App.

### D17. Three projects and one Shop filter
See [ADR 0004](../adr/0004-three-projects-and-the-shop-filter.md). No separate entity model: EF Core maps the Core domain models directly.

### D18. A Sale is saved once, even on a double tap
The browser generates the Sale's id; a repeat with the same id is rejected by the database's unique key and returns the Sale already saved.

### D19. Free-tier defaults for everything else
Migrations run at app start. GitHub Actions builds and tests every pull request and deploys every merge to `main`, signing in to Azure through OIDC. `infra/main.bicep` describes the resources; no Azure resource is created until the human runs it in #2. Application Insights on its free allowance.

### D20. Guardrails before features
The walking skeleton (#3) installs the checks before any feature code: .NET architecture tests (layers, naming, Shop filter), warnings as errors with the .NET analyzers, `dotnet format`, TypeScript strict, ESLint with an import-boundary rule (only `src/web/src/api/` talks to the server), Prettier, Vitest, and the no-comments pre-commit step. The `sarthi-react` pack is not used: its checks target Expo, not a plain React web app. The repo is private on GitHub's free plan, which cannot block a merge on failing checks: never merge on red.

### D21. Working rules
Reference environment: a low-cost Android phone on mobile data. The human verifies on a phone; the agent reviews with `/sarthi:code-review` before every commit the human approves. Main branch `main`, one branch per story, the human merges. Never committed: `.env` files, connection strings, passwords, publish profiles.

## Later list

Not in the first release; ideate them when the pilot shows what matters. Rough order from the first planning session, open to change:

1. Faster, safer counter: barcode scanning, voiding a Sale, a shareable or printable receipt.
2. See how the business is doing: sales by day, best sellers, slow movers, stock value.
3. Staff and branches: employees with permissions, several Shops per Owner.
4. Smarter reordering: low-stock notifications, reorder suggestions, full supplier purchases.
5. Customer orders and GST invoices (once the GST rules are understood).
6. Public self sign-up.
