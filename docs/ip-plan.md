# IP plan

Last updated: 17 December 2026

## Rules

- Networks must never overlap. Overlapping networks cannot be peered.
- Every team environment gets one `/24`. Development and production are separate environments.
- Ranges are grouped by environment, so one address range can describe all of production.
- The first range is a Terraform variable, so each client can use a different one.

## Ranges already in use

| Range | Used by |
|---|---|
| `10.0.0.0/16` | AhadiIQ (AWS) |

## Cloud ranges

| Cloud | Range | Region 1 | Region 2 |
|---|---|---|---|
| Azure | `10.20.0.0/16` | `10.20.0.0/17` | `10.20.128.0/17` |
| AWS | `10.21.0.0/16` | `10.21.0.0/17` | `10.21.128.0/17` |

On-premises ranges will be agreed with each client before deployment.

## Azure

| Purpose | Region 1 | Region 2 | `/24` networks per region |
|---|---|---|---|
| Hub | `10.20.0.0/22` | `10.20.128.0/22` | 4 |
| Production | `10.20.32.0/20` | `10.20.160.0/20` | 16 |
| Non-production | `10.20.64.0/19` | `10.20.192.0/19` | 32 |

### Spare ranges in Azure region 1

- `10.20.4.0` to `10.20.31.255`
- `10.20.48.0/20`
- `10.20.96.0/19`

Region 2 has the same spare ranges, with 128 added to the third number.

## AWS

| Purpose | Region 1 | Region 2 | `/24` networks per region |
|---|---|---|---|
| Hub | `10.21.0.0/22` | `10.21.128.0/22` | 4 |
| Production | `10.21.32.0/20` | `10.21.160.0/20` | 16 |
| Non-production | `10.21.64.0/19` | `10.21.192.0/19` | 32 |

## Azure hub subnets (region 1)

| Subnet | Range | Status |
|---|---|---|
| `AzureFirewallSubnet` | `10.20.0.0/26` | Reserved, firewall is off by default |
| `AzureBastionSubnet` | `10.20.0.64/26` | Reserved |
| `GatewaySubnet` | `10.20.0.128/27` | Reserved |
| `AzureFirewallManagementSubnet` | `10.20.0.192/26` | Reserved |

## Subnets in each team environment

This example uses the first non-production network, `10.20.64.0/24`.

| Subnet | Range | Addresses | Usable |
|---|---|---|---|
| Container Apps | `10.20.64.0/26` | 64 | 59 |
| Private endpoints | `10.20.64.64/26` | 64 | 59 |
| Reserved for AKS or VMs | `10.20.64.128/26` | 64 | 59 |
| PostgreSQL | `10.20.64.192/27` | 32 | 27 |
| Spare | `10.20.64.224/27` | 32 | 27 |
| **Total** | `10.20.64.0/24` | **256** | **231** |

Azure reserves five addresses in every subnet.

## Assigned networks

| Environment | Range |
|---|---|
| Team A, development | `10.20.64.0/24` |
| Team B, development | `10.20.65.0/24` |
| Team A, production | `10.20.32.0/24` |
| Team B, production | `10.20.33.0/24` |
