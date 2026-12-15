# Architecture overview

Approved on 2026-12-15 for the MVP milestone (issue #1). The choices behind it are in [`docs/adr/`](../adr/) and in `docs/ideation/decision-log.md` (D13 onwards).

## The system

One web address. One Azure App Service serves the React pages and the API. PostgreSQL holds every Shop's data, and the Shop filter keeps each Owner to their own Shop.

```mermaid
flowchart LR
    subgraph Phone["Owner's phone / tablet / laptop"]
        Browser["Browser"]
    end
    subgraph Azure["Azure · Central India · one resource group"]
        subgraph AppSvc["App Service (Linux, Free F1)"]
            Web["React + TypeScript pages<br/>(built files)"]
            Api["Skillbridge.Api<br/>minimal API endpoints, Identity sign-in (cookie), errors"]
            Core["Skillbridge.Core<br/>models and services: the rules"]
            Data["Skillbridge.Data<br/>EF Core, migrations, Shop filter"]
        end
        PG[("PostgreSQL Flexible Server<br/>Burstable B1ms")]
        AI["Application Insights"]
    end
    GH["GitHub Actions"]
    Browser -- "HTTPS" --> Web
    Browser -- "/api + cookie" --> Api
    Api --> Core
    Data --> Core
    Api -- "registration only" --> Data
    Data --> PG
    Api -.-> AI
    GH -- "PR: build + test · merge to main: deploy" --> AppSvc
```

## The domain

```mermaid
erDiagram
    SHOP ||--|| OWNER : "is run by"
    SHOP ||--o{ PRODUCT : sells
    SHOP ||--o{ SALE : records
    SALE ||--|{ SALE_LINE : contains
    SALE_LINE }o--|| PRODUCT : "is for"
    PRODUCT ||--o{ STOCK_MOVEMENT : "changes by"
    SALE ||--|{ STOCK_MOVEMENT : "creates one per line"
```

Stock on hand is the sum of a Product's Stock movements; nothing else stores a quantity. Words: [`GLOSSARY.md`](../../GLOSSARY.md).

## Keeping Shops apart

1. Sign-in puts the Owner's Shop id in their cookie's claims.
2. `ClaimsCurrentShopProvider` (Api) reads it; nothing else ever supplies a Shop id.
3. Every Shop-owned table has an EF Core query filter on that Shop id, so every query is scoped without anyone remembering to add it.
4. `ShopScopeInterceptor` stamps the Shop id on every new row.
5. A request for another Shop's row finds nothing and returns 404. A test per endpoint proves it.

## Running it

| Where | How |
|---|---|
| Local | `./scripts/dev.sh`: PostgreSQL in Docker, the API with `dotnet watch`, the Vite dev server proxying `/api`. Open http://localhost:5173 in a phone-sized window. |
| Tests | `./scripts/test.sh`: .NET tests (PostgreSQL in Docker) and the React tests. |
| CI | Every pull request: build with warnings as errors, lint, type-check, all tests. |
| Deploy | Every merge to `main`: build React into the API's `wwwroot`, publish, deploy to App Service through OIDC. Migrations run when the app starts. |
| Azure | `infra/main.bicep` describes the resources. Nothing is created until the human runs it in #2. |

## Free-tier limits we accept

- **App Service F1** sleeps after about 20 idle minutes; the first request then takes 10-20 seconds, and the app gets 60 CPU minutes a day. The screens show a loading state. Moving to B1 (about $13 a month) is one Bicep value.
- **PostgreSQL B1ms** is free for the first 12 months of the Azure free account, then about $13-17 a month. Decide before 2027-12 whether to pay, move, or shrink.
- **Application Insights** is free up to 5 GB of data a month; the pilot stays far below it.
- **GitHub free plan, private repo:** merges cannot be blocked on failing checks. Never merge on red.
