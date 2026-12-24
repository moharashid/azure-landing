# Policy tests

This file records tests that prove each Azure Policy assignment works as intended. Each test states what was tried, what was expected, and what happened.

Screenshots are stored in `docs/evidence/`. IDs are removed from all records.

## Assignments

| Assignment | Policy definition | Scope | Enforcement |
|---|---|---|---|
| `deny-costly-types` | Not allowed resource types (built-in) | `lz` | Enforced |

### `deny-costly-types`: blocked resource types

| Resource type | What it is |
|---|---|
| `Microsoft.Network/azureFirewalls` | Azure Firewall |
| `Microsoft.Network/natGateways` | NAT gateway |
| `Microsoft.Network/bastionHosts` | Bastion |
| `Microsoft.Network/virtualNetworkGateways` | VPN and ExpressRoute gateways |
| `Microsoft.Network/applicationGateways` | Application Gateway |
| `Microsoft.Network/ddosProtectionPlans` | DDoS protection plan |
| `Microsoft.Network/virtualHubs` | Virtual WAN hub |

These resources are billed by the hour while they exist. To test one, create a time-limited policy exemption for one resource group, deploy and test the resource, and destroy it in the same session.

## Test results

| Date | Test | Command | Expected | Actual | Result |
|---|---|---|---|---|---|
| 24 December 2026 | Create a NAT gateway in `rg-connectivity` | `az network nat gateway create --resource-group rg-connectivity --name test-nat-blocked --location southafricanorth` | Blocked by `deny-costly-types` | `RequestDisallowedByPolicy`, naming the assignment `deny-costly-types` on `lz` and the definition "Not allowed resource types" | Pass |

### Notes on the 24 December test

- The test was run as a subscription Owner. The request was still blocked, which shows that Azure Policy applies regardless of role.
- The policy is assigned on `lz`, and the NAT gateway was requested in `rg-connectivity`. The block shows that the assignment is inherited down the management group hierarchy.
- The test was run about 10 minutes after the assignment was created, because a new assignment takes about five minutes to apply.
- Screenshot: `docs/evidence/2026-12-24-deny-costly-types.png`
