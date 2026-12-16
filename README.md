# learn-terraform-foundation

Terraform Foundations lessons. Each folder has its own README.

| # | Lesson | Covers |
|---|--------|--------|
| 01 | [How Terraform works](01-how-terraform-works/) | plan, apply, destroy, state, dependency graph |
| 02 | [Variables, locals and outputs](02-variables-locals-outputs/) | input types, validation, tfvars, precedence, locals, outputs, sensitive values |
| 03 | [Remote state and import](03-remote-state-and-import/) | terraform_remote_state, state CLI, locking, import blocks, config generation, moved blocks |
| 04 | [Providers](04-providers/) | required_providers, source address, local names, azurerm aliases |
| 05 | [Modules](05-modules/) | child module, inputs, outputs, calling a module twice, count on a module, sources |
| 06 | [Versioning and the lock file](06-versioning-and-lock-file/) | required_version, constraint operators, .terraform.lock.hcl, init -upgrade, root and child constraints |
| 07 | [Expressions](07-expressions/) | conditionals, for, splat, functions, count, for_each, templatefile, dynamic blocks |
| 08 | [Data sources and checks](08-data-sources-and-checks/) | data sources, read during plan or apply, precondition, postcondition, check blocks |
| 09 | [Git workflow](09-git-workflow/) | track, stage, commit, branches, revert and reset, .gitignore, GitHub Actions plan and apply on Azure with OIDC |
| 10 | [Module development](10-module-development/) | composition, dependency inversion, data-only modules, preconditions and postconditions, moved |
| 11 | [Terraform health](11-terraform-health/) | file layout, variable validation, credentials from the environment, manual and auto approval, drift, refresh-only, ignore_changes |
| 12 | [Terraform testing](12-terraform-testing/) | terraform test, run blocks, plan-only asserts, expect_failures, mock_provider, override_data, override_resource, setup modules |
| 13 | [HCP Terraform](13-hcp-terraform/) | cloud block, projects and workspaces, remote runs and state, variable sets and precedence, dynamic Azure credentials, VCS-driven runs |
