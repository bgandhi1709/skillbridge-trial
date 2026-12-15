# Username and password sign-in with ASP.NET Core Identity, React served by the API

Owners sign in with an email and password stored (hashed) by ASP.NET Core Identity in our own PostgreSQL, and stay signed in with a secure cookie. The built React app is served from the same App Service as the API, so the browser sees one address and the cookie needs no cross-site setup. We chose this because it is free, needs no extra Azure tenant or portal setup, and keeps everything in code the developer can read. Accounts are created by the developer (invite-only); there is no public sign-up and no email-based password reset in the MVP.

## Considered Options

- **Microsoft Entra External ID**: free up to 50,000 users and we would hold no passwords, but it needs a separate tenant, app registrations, user flows and a sign-in library in React: too much setup for a solo developer new to DevOps on a 4-week pilot.
- **A separate Azure Static Web App for React**: free, but splitting the site and the API across two addresses breaks a simple cookie, and is one more thing to deploy.

## Consequences

We are responsible for password storage, lockout and rate limiting on sign-in. Moving to a hosted identity provider later replaces the sign-in endpoints and the cookie setup, not the Shop filter, which only reads the Shop id claim.
