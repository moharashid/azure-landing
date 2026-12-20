# 0001: Subscription layout

- **Status:** Accepted
- **Date:** 17 December 2026

## Context

A subscription is a boundary for access, policy, billing, and service limits. Microsoft recommends separate subscriptions for shared platform services and for workloads. This project runs on an Azure free account with one subscription.

## Options considered

1. **Upgrade to pay-as-you-go and create several subscriptions.** This is closer to a real organization, but it removes the spending limit.
2. **Put everything in one resource group.** This is simple, but it has no separation.
3. **Use one subscription with four resource groups.** Each group stands in for a future subscription.

## Decision

Use option 3. The resource groups are:

| Resource group | Stands in for |
|---|---|
| `rg-management` | Management subscription |
| `rg-connectivity` | Connectivity subscription |
| `rg-prod` | Production subscription |
| `rg-nonprod` | Non-production subscription |

The target design for a client is four separate subscriptions under these management groups: Platform, Landing Zones, and Sandbox.

## Consequences

**Benefits**

- The free account's spending limit stays on.
- Access and policy can still be applied to each resource group.

**What we give up**

- All environments share one set of subscription limits.
- Anyone with Owner access to the subscription can reach every environment.
- Automatic subscription creation cannot be demonstrated.

**Review this decision when** the project moves to pay-as-you-go or a client pilot starts.
