# Recipes

The steps for each kind of change. Find the change in the decision list, follow its recipe in order, and finish with **Done**. Every suffix used here is defined in [`code-glossary.md`](code-glossary.md); copy the named reference type rather than inventing a shape.

## Decision list

- Store a new kind of thing (a new domain word with its own table)? **Recipe 1.**
- Add a field to something that already exists? **Recipe 2.**
- Let the browser do something new with an existing thing (a new endpoint)? **Recipe 3.**
- Add a screen? **Recipe 4.**
- Change how Stock on hand moves (a new Stock movement type, a new rule)? **Recipe 5.**

## Reuse or create

Reuse is the default. Create a type only when the reuse case fails.

| You need | Reuse when | Create when |
|---|---|---|
| A service | The rule is about a domain word that already has a `*Service` | The rule belongs to a new domain word |
| A repository | The data is that domain word's table | A new domain word with its own table |
| An endpoint class | The route sits under an existing `/api/{nouns}` group | A new domain word the browser reaches directly |
| A component | One in `components/` does the job with a new prop | Two pages need the same UI and none fits |
| An `ErrorCode` | Never: each condition has its own code | Every new condition the caller must tell apart |

## Recipe 1: a new domain word with a table

1. Add the word to `GLOSSARY.md`, with the synonyms to avoid.
2. Write the domain model in `Core/Models/`; implement `IShopOwned` if a Shop owns it. Copy `Product`.
3. Write `I{Noun}Repository` in Core and `{Noun}Repository` in Data; register it in `AddData()`. Copy `ProductRepository`.
4. Write `{Noun}Configuration` in Data, with lengths, indexes and the Shop filter. Copy `ProductConfiguration`.
5. Add a migration: `dotnet ef migrations add Add{Noun} -p src/Skillbridge.Data -s src/Skillbridge.Api`. Read the generated SQL before keeping it.
6. Write a repository integration test against PostgreSQL, including that a second Shop sees nothing.
7. Continue with Recipe 3 if the browser needs it.

## Recipe 2: a new field on an existing thing

1. Ask whether the Owner must type it. If so, it needs a decision-log entry (D3: as little data entry as possible).
2. Add the property to the domain model; add its length or precision to the `*Configuration`.
3. Add a migration; a new column on an existing table is nullable or has a default, so old rows stay valid.
4. Add it to the `*Request` / `*Response` and their mapping.
5. Add it to the `api/{noun}.ts` types and the page.
6. Tests: the service rule that uses it, if any, and one API round-trip.

## Recipe 3: a new endpoint

1. Write the failing API test first, including the second-Shop 404 case.
2. Add the service method with its rules; throw `AppException` with a new `ErrorCode` for each new failure.
3. Add the `{Verb}{Noun}Request` and `{Noun}Response` in `Contracts/`, with validation attributes and `ToModel` / `FromModel`.
4. Map the route in the existing `{Noun}Endpoints` group (it already has `RequireAuthorization()`); return `TypedResults`.
5. Lists are paged; inputs have maximum lengths and counts.
6. Add the request function and hook to `api/{noun}.ts`.

## Recipe 4: a new screen

1. Check `components/` for what already exists before building anything.
2. Write `{Name}Page.tsx` in `pages/` and add its route in `App.tsx`. Copy `ProductsPage`.
3. Get data only through hooks in `api/`; show a loading state (the F1 tier can take 20 seconds to wake) and an error state with a way back.
4. Lay it out for a phone first; check it at 360 px wide.
5. Write a Vitest test for any behaviour on the page beyond showing data.

## Recipe 5: a change to how stock moves

1. Read decisions D5, D8 and D9 in `docs/ideation/decision-log.md`. Stock on hand stays the sum of Stock movements; never add a stored quantity.
2. A new movement type is a new `StockMovementType` value and a glossary entry.
3. The service that creates the movement saves it in the same transaction as whatever caused it.
4. Test at the service level: Stock on hand before and after, and the second-Shop case.

## Done

- `./scripts/test.sh` passes; `./scripts/dev.sh` runs and the change works in a phone-sized browser window.
- `GLOSSARY.md`, the decision log and these docs match the change.
