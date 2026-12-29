# ADR 0006: Identity stack applied by a person

**Status:** Accepted, 29 Dec 2026

## Context
The four Entra ID groups (`grp-platform-admins`, `grp-readers`, `grp-team-a-devs`, `grp-team-b-devs`) and their membership were created by hand on Day 2. They must be managed as code. Managing groups through the pipeline would need the Microsoft Graph permission `Group.ReadWrite.All` on the apply identity. That permission covers every group in the tenant, not only these four, so a pipeline identity holding it becomes a high-value target.

## Decision
- Groups and membership live in a separate `identity/` stack. It is applied locally by a platform administrator, like `bootstrap/`.
- Its state is in the existing state storage account, container `tfstate-bootstrap`, key `identity.tfstate`.
- The pipeline identities get no Microsoft Graph permissions.
- Users are not created by Terraform, because a password would be stored in state. Users are created in Entra ID; Terraform manages groups and who is in them.
- Member user principal names are kept in `identity/terraform.tfvars`, which Git ignores, because they contain the tenant domain.
- `members` is authoritative: a group contains exactly the listed users. Every plan is read for removals before applying.
- `platform/` reads the group object IDs from this stack's `group_object_ids` output with `terraform_remote_state`. The pipeline identities can already read the state storage, so no Graph access is needed.
- Emergency accounts stay outside all Terraform code.
- The roles `grp-platform-admins` holds on the Tenant Root Group (Management Group Contributor and Role Based Access Control Administrator, from Day 4) stay manual and documented. They sit above `lz`, where the pipeline has no rights.

## Consequences
- Identity changes are reviewed in pull requests but have no automatic pipeline plan. The person applying them runs the plan locally.
- Adding a developer to a team is one line in `terraform.tfvars` plus a local apply.
- If the platform later needs automated identity changes, a narrower option is to make the apply identity an owner of specific groups instead of granting tenant-wide permissions.
