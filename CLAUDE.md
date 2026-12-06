# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Terraform/Terragrunt infrastructure for an EKS + Argo CD demo on AWS. The repo is early-stage: only the state bootstrap and a networking module exist so far, with no root/environment stacks consuming the module yet.

## Repository Structure

- infra/modules - reusable Terraform modules
- infra/bootstrap - component that is repsonsible for creating S3 bucket for terraform state file.
- infra/envs - infrastructure environments

## Layout

- `infra/bootstrap/` — standalone root module that creates the S3 bucket for remote Terraform state (`eks-argocd-demo-<account_id>-<region>-<environment>-tfstate`). It has **no backend block**, so its own state is local. The bucket has `prevent_destroy`, versioning, SSE (AES256), public-access block, and a TLS-only bucket policy. No DynamoDB lock table is created, so downstream S3 backends need S3 native locking (`use_lockfile = true`) for state locking.
- `infra/modules/networking/` — reusable module wrapping `terraform-aws-modules/vpc/aws` (pinned `6.6.0`). Subnets are carved with `cidrsubnet(vpc_cidr, 8, ...)`: private at netnums `0..az_count-1`, public at `10..10+az_count-1` (so `az_count` must stay ≤ 10). Subnets carry the `kubernetes.io/role/elb` / `internal-elb` tags required by the AWS Load Balancer Controller for EKS. `single_nat_gateway` toggles between one shared NAT (cheap/dev) and one NAT per AZ.

## Infrastructure Standards

- Reuse existing modules whenever possible.
- Preserve environment isolation.
- Pin provider and module versions accordingly.
- Use remote state with locking.
- Never store credentials in Terraform variables or source code.

## Conventions

- Versions are pinned tightly: Terraform `~> 1.13.0`, AWS provider `~> 6.52.0` (see `infra/bootstrap/versions.tf`). Keep new root modules consistent.
- The provider sets `allowed_account_ids = [var.account_id]` as a guard against applying to the wrong account; keep this in new root modules.
- `environment` is validated to `dev` or `prod`; resources are tagged with `Project` and `Environment`.
- `*.tfvars`, `*.auto.tfvars`, state files, plans, and `kubeconfig*` are gitignored — variable values are supplied locally and never committed.

## Commands

Run from the root module directory (e.g. `infra/bootstrap`):

```sh
terraform init
terraform fmt -recursive          # repo files currently use mixed 2/4-space indent; fmt normalizes
terraform validate
terraform plan -var-file=<local>.tfvars   # or -var account_id=... -var project=... -var region=... -var environment=dev
terraform apply -var-file=<local>.tfvars
```

## Validation

To validate the networking module on its own: `cd infra/modules/networking && terraform init -backend=false && terraform validate`.

Before completing infrastructure changes:

1. Run terraform fmt -check.
2. Run terraform validate in affected modules, after approved initialization if required.
3. Run TFLint where configured.
4. Run the project`s IaC security scanner.
5. Review changes for backward compatibility.

## Deployment Policy

- Infrastructure deployment is managed through CI/CD.
- Never execute terraform apply or destroy locally.
- Never modify Terraform state without authorization.
- Request approval before running terraform plan against rmoote infrastructure.

## Definition of Done

- Changes are documented.
- Validation results are provided.
- Security implications are identified.
- Potential breaking changes are documented.

There are no tests, CI, or linters configured.
