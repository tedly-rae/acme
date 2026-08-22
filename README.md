# AWS Multi-Account Landing Zone (Terraform + Control Tower / AFT)

This repository contains the Terraform code for an AWS multi-account **Landing Zone**, built on **AWS Control Tower** and provisioned/managed through **Account Factory for Terraform (AFT)**. It defines the core landing zone accounts (network, shared services, log archive, audit, management) plus the AFT pipeline configuration used to request and customize workload accounts.

> **Note:** This copy has been sanitized for public sharing. Real AWS account IDs, the organization name, internal domain names, VPC CIDR ranges, and Terraform backend bucket names have been replaced with generic placeholders. It will not `apply` as-is — see [Using this repo](#using-this-repo) below.

## Architecture overview

The landing zone follows the standard AWS Control Tower + AFT pattern:

- **Control Tower** governs the AWS Organization and baseline guardrails (SCPs, org structure).
- **AFT (Account Factory for Terraform)** automates vending new accounts and applying Terraform customizations to them via CodePipeline/CodeBuild.
- Each **landing zone account** (network, shared services, log archive, audit, management) has its own Terraform root module and remote state backend, deployed independently.
- **Workload accounts** (e.g. application/business-unit accounts) are requested and customized through the AFT pipelines rather than applied directly.

```
Control Tower (org guardrails)
        │
        ▼
   AFT pipelines  ──►  vends & customizes workload accounts
        │
        ▼
Landing zone accounts (network / shared services / log archive / audit / management)
```

## Folder structure

| Folder | Purpose |
|---|---|
| [`aft-control-tower/`](aft-control-tower) | Bootstraps AFT itself (the AFT management infrastructure) via the `terraform-aws-control-tower-account-factory` module. |
| [`aft-global-customizations/`](aft-global-customizations) | Terraform/customizations applied to **every** account vended by AFT (global baseline). |
| [`aft-account-provisioning-customizations/`](aft-account-provisioning-customizations) | Customizations applied during the account **provisioning** stage of the AFT pipeline (e.g. IAM setup). |
| [`aft-account-request/`](aft-account-request) | Account vending requests — one `.tf` file per account to be created (account name, email, OU, SSO user, tags). |
| [`aft-account-customizations/`](aft-account-customizations) | Per-account Terraform customizations (VPC, transit gateway attachment, route tables, endpoints) for each vended workload account, plus an `ACCOUNT_TEMPLATE/` scaffold for adding new accounts. |
| [`ldz-management-account/`](ldz-management-account) | Landing zone **management account**: AWS Organizations data source, Service Control Policies (SCPs), CloudFormation StackSets. |
| [`ldz-network-account/`](ldz-network-account) | Landing zone **network account**: VPCs, Transit Gateway, AWS Network Firewall, Site-to-Site VPN, route tables. |
| [`ldz-sharedservices-account/`](ldz-sharedservices-account) | Landing zone **shared services account**: VPC, Transit Gateway attachment, Route 53 zones, VPC endpoints. |
| [`ldz-audit-account/`](ldz-audit-account) | Landing zone **audit account** (Control Tower–managed; minimal/no custom Terraform beyond guardrails). |
| [`ldz-logarchive-account/`](ldz-logarchive-account) | Landing zone **log archive account** (Control Tower–managed; minimal/no custom Terraform beyond guardrails). |
| [`tf-private-module/`](tf-private-module) | Vendored copies of the public Terraform AWS modules this project depends on (VPC, Transit Gateway, VPN gateway, Network Firewall, Route 53, Security Group, Service Control Policy, Control Tower Account Factory). Referenced by the other folders via `source = "git::https://.../tf-private-module//<module>"`. |

Each landing zone account folder (`ldz-*`) is a standalone Terraform root module with its own `backend.tf` (remote state), `provider.tf`, and `variables.tf` — they are deployed independently, one per AWS account.

## Workload accounts

Workload accounts currently defined under `aft-account-request/` and `aft-account-customizations/`:

- `commercial_prod`
- `digifact_prod` / `digifact_non_prod`
- `digio_prod` / `digio_non_prod`
- `digiretail_prod` / `digiretail_non_prod`

New workload accounts follow the same pattern: add a request file under `aft-account-request/terraform/`, then copy `aft-account-customizations/ACCOUNT_TEMPLATE/` to a new folder for its per-account customizations.

## Using this repo

Placeholder values you'll need to replace with your own before this is usable:

- AWS account IDs (`111111111111` … `555555555555` placeholders in `*.tfvars` / `locals.tf`)
- Terraform backend S3 bucket names (`backend.tf` in each account folder)
- VPC CIDR ranges (`var_vpc.auto.tfvars`, `vpc.tf`, `transit_gateway.tf`)
- Organization name/prefix (`acme-*` naming) and email domains
- The `tf-private-module` git source URL (currently points at this org's private Bitbucket mirror — point it at your own module source, or use the public upstream modules directly, e.g. [`terraform-aws-modules`](https://github.com/terraform-aws-modules) and [`aws-ia/terraform-aws-control_tower_account_factory`](https://github.com/aws-ia/terraform-aws-control_tower_account_factory))

## Requirements

- Terraform (see `.terraform.lock.hcl` in `aft-control-tower/` for the provider versions this was built against)
- An AWS Organization with Control Tower enabled
- AWS AFT deployed (for the `aft-*` folders) — see the [AWS AFT documentation](https://docs.aws.amazon.com/controltower/latest/userguide/aft-overview.html)
