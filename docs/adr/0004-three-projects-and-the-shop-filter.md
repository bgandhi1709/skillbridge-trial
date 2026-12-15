# Three projects and one Shop filter

The server is three projects, `Skillbridge.Api → Skillbridge.Core ← Skillbridge.Data`, a trimmed form of the Sarthi reference architecture, and Shop isolation is enforced in one place: an EF Core query filter on every Shop-owned table plus an interceptor that stamps the Shop id on new rows, with the Shop id coming only from the signed-in Owner's claims. We chose this because it keeps business rules away from HTTP and storage, and makes "an Owner never sees another Shop's data" a property of the data layer, not something every endpoint must remember.

## Considered Options

- **The full Sarthi reference (four libraries, controllers, Mapster, unit of work, a worker)**: built for a product with background work and a team; too much for one developer in 4 weeks.
- **One project with feature folders**: fastest at first, but nothing stops an endpoint from querying the database directly and skipping the Shop scope.
- **A database per Shop**: the strongest isolation, but a database per pilot shop breaks the free tier and multiplies migrations.

## Consequences

There is no separate entity model: EF Core maps the Core domain models through configuration classes. Architecture tests enforce the layer direction and that no query outside sign-in calls `IgnoreQueryFilters`.
