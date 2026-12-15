# Code glossary

Every kind of type in this codebase, named by its **suffix**. The suffix is a contract: it says what the type does, where it lives, what it may depend on and how it is registered. Pick the suffix first; the folder, base type and registration follow. Domain words are in [`GLOSSARY.md`](../../GLOSSARY.md); the steps for each kind of change are in [`recipes.md`](recipes.md).

Reference types are named for the first story that builds them. Until that story is merged, the reference is the description here; after it, copy the real type.

## Request path

```text
Browser ─▶ src/web page ─▶ api/{noun}.ts hook ─▶ HTTP /api/...
   ─▶ {Noun}Endpoints (binds {Verb}{Noun}Request, calls one service method)
   ─▶ {Noun}Service (rules; Shop from ICurrentShopProvider)
   ─▶ I{Noun}Repository ─▶ {Noun}Repository ─▶ AppDbContext (Shop filter) ─▶ PostgreSQL
   ◀─ {Noun}Response (mapped in the endpoint)
Errors: AppException(ErrorCode) ─▶ ProblemExceptionHandler ─▶ problem response
```

## Server (`src/`)

### `*Endpoints` (Api)
- **Is:** a static class with one `Map{Noun}Endpoints(this IEndpointRouteBuilder)` method that maps a route group under `/api/{nouns}` with `RequireAuthorization()`.
- **Folder:** `src/Skillbridge.Api/Endpoints/`. **Registered:** called from `Program.cs`.
- **Does:** binds a request, maps it to a domain model, calls one service method, returns `TypedResults`.
- **Never:** business rules, `try`/`catch`, `AppDbContext`, a Shop id from the request.
- **Reference:** `ProductEndpoints` (#5).

### `*Request` / `*Response` (Api)
- **Is:** a record the browser sends or receives. `{Verb}{Noun}Request`, `{Noun}Response`.
- **Folder:** `src/Skillbridge.Api/Contracts/`.
- **Does:** carries validation attributes (lengths, ranges) and `ToModel` / `FromModel` mapping.
- **Never:** leaves the Api project; holds a Shop id.
- **Reference:** `CreateProductRequest`, `ProductResponse` (#5).

### Domain model, no suffix (Core)
- **Is:** a record named with a `GLOSSARY.md` word: `Shop`, `Product`, `Sale`, `SaleLine`, `StockMovement`.
- **Folder:** `src/Skillbridge.Core/Models/`.
- **Does:** holds data and small invariants that need nothing else. A model that belongs to a Shop implements `IShopOwned`.
- **Never:** EF attributes, HTTP detail, calls to services.
- **Reference:** `Product` (#5).

### `*Service` (Core)
- **Is:** a class with the business rules for one domain word, behind an `I{Noun}Service` only if a second implementation or a test seam needs it.
- **Folder:** `src/Skillbridge.Core/Services/`. **Registered:** scoped, in `Core`'s `AddCore()` extension.
- **Does:** checks rules, decides the order of storage calls, throws `AppException` with an `ErrorCode`.
- **Never:** EF Core, SQL, HTTP types.
- **Reference:** `ProductService` (#5); `SaleService` (#6) for a write that creates Stock movements.

### `I*Repository` (Core) and `*Repository` (Data)
- **Is:** storage for one domain word. The interface lives in `src/Skillbridge.Core/Repositories/`, the implementation in `src/Skillbridge.Data/Repositories/`.
- **Registered:** scoped, in Data's `AddData()` extension.
- **Does:** queries and saves through `AppDbContext`; one transaction per business write.
- **Never:** business rules, orchestration, bypassing the Shop filter (`IgnoreQueryFilters` is banned outside the sign-in lookup).
- **Reference:** `ProductRepository` (#5); `StockMovementRepository.GetStockOnHandAsync` is the one place Stock on hand is computed.

### `*Configuration` (Data)
- **Is:** an `IEntityTypeConfiguration<TModel>` mapping one domain model to its table.
- **Folder:** `src/Skillbridge.Data/Configurations/`. **Registered:** `ApplyConfigurationsFromAssembly` in `AppDbContext`.
- **Does:** table and column names, keys, lengths, indexes, the Shop query filter for `IShopOwned` models.
- **Reference:** `ProductConfiguration` (#5).

### `*Interceptor` (Data)
- **Is:** an EF Core `SaveChangesInterceptor`.
- **Folder:** `src/Skillbridge.Data/Interceptors/`.
- **Does:** `ShopScopeInterceptor` stamps the current Shop id on every new `IShopOwned` row and refuses a change to another Shop's row.
- **Reference:** `ShopScopeInterceptor` (#4).

### `*Provider` (interface in Core, implementation in Api)
- **Is:** supplies a value from outside the domain. `ICurrentShopProvider` gives the signed-in Owner's Shop id from their claims.
- **Folder:** interface in `src/Skillbridge.Core/Abstractions/`, implementation in `src/Skillbridge.Api/Identity/`.
- **Reference:** `ClaimsCurrentShopProvider` (#4).

### `*Options` (Core)
- **Is:** a settings class bound from configuration with `ValidateOnStart()`, holding its own `SectionName` constant.
- **Folder:** `src/Skillbridge.Core/Options/`.
- **Never:** default values for settings that differ per environment.

### `*Handler` (Api)
- **Is:** an ASP.NET `IExceptionHandler`. Only `ProblemExceptionHandler`, which turns `AppException` into a problem response.
- **Folder:** `src/Skillbridge.Api/Errors/`.

### `AppException` and `ErrorCode` (Core)
- The one exception type the caller sees, and the enum of every condition. A new condition is a new `ErrorCode` value.
- **Folder:** `src/Skillbridge.Core/Errors/`.

## Browser (`src/web/src/`)

### `*Page`
- **Is:** a screen with its own route: `ProductsPage.tsx`, `NewSalePage.tsx`.
- **Folder:** `pages/`. **Registered:** in the router in `App.tsx`.
- **Does:** lays out components and uses hooks from `api/`.
- **Never:** `fetch`, business rules, price or stock arithmetic the server owns (a Sale's running total on screen is allowed; the saved total comes from the server).
- **Reference:** `ProductsPage` (#5).

### Components, no suffix
- **Is:** a reusable piece of UI in `PascalCase.tsx`: `ProductPicker.tsx`, `QuantityInput.tsx`.
- **Folder:** `components/`.
- **Never:** calls the server; it receives data and callbacks as props.

### `api/{noun}.ts`
- **Is:** the only place the browser talks to the server: typed request functions and the TanStack Query hooks around them (`useProducts`, `useCreateSale`).
- **Folder:** `api/`, sharing one `client.ts` that sets the base path, credentials and error handling.
- **Reference:** `api/products.ts` (#5).

### `use*` hooks outside `api/`
- **Is:** browser-only state or behaviour shared by two or more components: `useDebouncedValue.ts`.
- **Folder:** `hooks/`.
