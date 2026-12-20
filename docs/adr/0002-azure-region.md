# 0002: Azure region

- **Status:** Accepted
- **Date:** 20 December 2026

## Context

The platform needs one main Azure region. The choice affects cost, speed, available services, and where data is stored. The expected users are in Kenya.

## Evidence

| Region | Latency from Nairobi | Linux D2s v5, per hour | Container Apps active vCPU, per second | Availability zones |
|---|---|---|---|---|
| South Africa North | 138 ms | USD 0.127 | USD 0.000024 | 3 |
| France Central | 201 ms | USD 0.112 | Not checked | 3 |
| Sweden Central | 221 ms | USD 0.102 | USD 0.000024 | 3 |

- Latency was measured with azurespeed.com from one location in Nairobi on 17 December 2026.
- Prices are Microsoft list prices recorded between October and December 2026.

## Decision

Use South Africa North.

- Its latency is 83 ms lower than Sweden Central's, which is 38% less.
- The portal runs on Container Apps, and the standard vCPU price is the same in both regions.
- Data stays in Africa, although not in Kenya.

## Consequences

**Benefits**

- Users in Kenya should get faster responses.

**What we give up**

- The virtual machine size compared costs about 25% more than in Sweden Central.
- The paired region, South Africa West, has restricted access. A second region must be chosen separately.

**Check completed**

- On 20 December 2026, `Standard_B1ms` was listed for PostgreSQL in South Africa North for this subscription.

**Review this decision when** a client has its own data location rules, or when virtual machines become a large part of the cost.

The region is a Terraform variable, so it can be changed for each client.
