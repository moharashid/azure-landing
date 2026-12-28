# Rebuild test

## Test 1: network layer (28 Dec 2026, Day 7)

**Goal:** prove the network layer can be destroyed and rebuilt from code alone, and measure the recovery time.

### Scope
| Destroyed and rebuilt | Kept running |
|---|---|
| `vnet-hub-san` and `vnet-team-a-nonprod-san` | Management groups and policy assignments |
| `snet-shared` and `snet-private-endpoints` | State storage (`rg-tfstate`) |
| Both peerings | `log-platform-san` and the Activity Log diagnostic setting |
| `nsg-hub-shared`, `nsg-team-a-nonprod-pe`, and their subnet associations | `ag-platform` and `budget-platform-monthly` |
| `privatelink.blob.core.windows.net` and its two network links | `NetworkWatcherRG` and `NetworkWatcher_southafricanorth` |

The Log Analytics workspace was kept because it is billed by data ingested, not by existing, so destroying it saves nothing. A deleted workspace is also soft-deleted for a period, which complicates recreating the same name, and it holds the Activity Log history.

### Method
1. `terraform plan -destroy -target=...` on the two networks, the two NSGs, and the DNS zone. Dependent resources (subnets, peerings, associations, links) were included automatically.
2. Read the plan, then `time terraform apply tfplan`.
3. `terraform plan`, then `time terraform apply tfplan` to rebuild.
4. `terraform plan` again to confirm the code matches Azure.
5. Checked the rebuilt network with the Azure CLI.

### Results
| Step | Result |
|---|---|
| Destroy | 13 resources destroyed in 3 min 16 s |
| Rebuild | 13 resources added in 1 min 59 s |
| Plan after rebuild | `No changes` |
| Hub-to-spoke peering | `Connected`, `FullyInSync` |
| DNS links | `link-hub` and `link-team-a-nonprod` both `Completed` |
| Spoke subnet | Private (`defaultOutboundAccess = false`), NSG attached |
| Network Watcher | One watcher only. Azure reused the Terraform-managed watcher and created no untagged copy |

**Recovery time for the network layer: about 5 minutes of run time**, plus the time to read each plan.

### Findings
- Resource destroyed count is 13: 2 networks, 2 subnets, 2 peerings, 2 NSGs, 2 associations, 1 DNS zone, and 2 links. Count each resource type before a destroy, and stop if the plan does not match.
- `-target` printed its warning that it is for exceptional use. It is used only for tests like this, never for normal changes.
- `depends_on` from the networks to the Network Watcher worked: no second watcher appeared.

### Still to test
- Day 20: lost state, failed apply, and policy bypass.
- Day 21: rebuild from an empty subscription, including management groups, policy, and logging.
