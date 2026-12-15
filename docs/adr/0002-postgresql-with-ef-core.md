# PostgreSQL with EF Core for all Shop data

Every Shop's data lives in one Azure Database for PostgreSQL Flexible Server (Burstable B1ms), reached only through EF Core with the Npgsql provider; code uses LINQ, never hand-written SQL. We chose it because it is always on (a Sale at the counter never waits for a paused database), free for the first 12 months of the Azure free account, and plain relational storage suits a ledger of Stock movements summed per Product.

## Considered Options

- **Azure SQL Database free offer**: free for life, but about 55 vCore-hours a month runs out within a week of three shops trading all day, after which it pauses until next month or starts charging; it also cold-starts after idle.
- **Cosmos DB free tier**: free for life and always on, but a document store makes per-Product sums and Sale lists harder, and the developer does not know it.

## Consequences

After 12 months the server costs about $13-17 a month. Decide before 2027-12 whether to pay, move to another host, or shrink.
