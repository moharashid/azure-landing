# ADR 0005: Outbound internet access

**Status:** Accepted, 28 Dec 2026

## Context
Azure is retiring default outbound access. Virtual networks created after 31 March 2026 get private subnets by default. The azurerm provider still sets `default_outbound_access_enabled = true` unless the code says otherwise, so the setting must be chosen explicitly.

## Decision
- All subnets set `default_outbound_access_enabled = false`.
- `snet-shared` is empty and `snet-private-endpoints` holds only private endpoints, which receive traffic and need no internet access.
- When a catalog item needs outbound internet access, it is added explicitly for that item, with its cost shown in the request.
- Azure Firewall is not deployed in version 1. The `deny-costly-types` policy blocks it, it is billed by the hour while it exists, and the plan lists "Firewall on full time" for after version 1.

## Consequences
- A virtual machine placed in these subnets cannot reach the internet, for example for updates, until an explicit outbound path is added.
- NAT gateways are also blocked by `deny-costly-types`. Allowing one later needs a policy change and a cost decision.
