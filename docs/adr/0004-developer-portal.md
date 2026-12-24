# 0004: Developer portal

- **Status:** Accepted
- **Date:** 24 December 2026

## Context

Developers need a simple way to request approved resources. The platform's design is that the portal only opens a pull request with a request file. The pipeline then checks, plans, and applies the change. The portal never holds Azure deployment rights.

My mentor advised using Backstage for this.

## Options considered

1. **A custom portal in FastAPI.** I already know Python and FastAPI. It would be small, but it is not a recognized product, and every feature must be built by hand.
2. **Backstage.** An open-source developer portal. Its Scaffolder turns a request into a form and can open a GitHub pull request with the built-in `publish:github:pull-request` action.
3. **No portal.** Developers use a GitHub form that triggers the same workflow.

## Decision

Use Backstage, kept as a thin layer:

- Scaffolder templates, written in YAML, open pull requests to the platform repository.
- Users sign in with Microsoft Entra ID.
- Backstage authenticates to GitHub with a GitHub App, not a personal access token.
- No custom plugins in version 1.
- Backstage runs on Azure Container Apps with PostgreSQL, using the platform's own catalog items.

The GitHub form (option 3) remains the fallback, so the platform works with or without a portal.

## Consequences

**Benefits**

- The pipeline, policies, and identities do not change, because Backstage only opens pull requests.
- Backstage is widely known, so the work is easier for clients and employers to recognize.
- The platform can be offered with Backstage for larger clients, or with GitHub forms for smaller ones.

**What we give up**

- Backstage upgrades are often reported as difficult, because plugin APIs change between versions. Avoiding custom plugins reduces this risk.
- Backstage is often considered too heavy for organizations with fewer than about 50 engineers.
- Work beyond templates, such as a custom security posture page, requires TypeScript and React. The posture page stays separate in version 1.

**Review this decision when** a client pilot shows whether developers actually use the portal, or when a Backstage upgrade takes more than one day.
