locals {
  environments = toset(["dev", "prod"])
  vcs_enabled  = var.github_repo != null && var.oauth_token_id != null
}

resource "tfe_project" "learn" {
  name = "learn-terraform"
}

resource "tfe_workspace" "this" {
  for_each = local.environments

  name       = "learn-hcp-${each.key}"
  project_id = tfe_project.learn.id
  tags = {
    course      = "terraform-foundations"
    environment = each.key
  }

  # prod follows the main branch, dev stays CLI-driven
  working_directory = each.key == "prod" && local.vcs_enabled ? "13-hcp-terraform" : null
  trigger_patterns  = each.key == "prod" && local.vcs_enabled ? ["13-hcp-terraform/**/*"] : null

  dynamic "vcs_repo" {
    for_each = each.key == "prod" && local.vcs_enabled ? [1] : []
    content {
      identifier     = var.github_repo
      branch         = "main"
      oauth_token_id = var.oauth_token_id
    }
  }
}

resource "tfe_variable" "environment" {
  for_each = tfe_workspace.this

  key          = "environment"
  value        = each.key
  category     = "terraform"
  workspace_id = each.value.id
}

resource "tfe_variable_set" "azure" {
  name = "azure-dynamic-credentials"
}

resource "tfe_project_variable_set" "azure" {
  project_id      = tfe_project.learn.id
  variable_set_id = tfe_variable_set.azure.id
}

resource "tfe_variable" "azure" {
  for_each = {
    TFC_AZURE_PROVIDER_AUTH = "true"
    TFC_AZURE_RUN_CLIENT_ID = var.azure_client_id
    ARM_SUBSCRIPTION_ID     = var.azure_subscription_id
    ARM_TENANT_ID           = var.azure_tenant_id
  }

  key             = each.key
  value           = each.value
  category        = "env"
  variable_set_id = tfe_variable_set.azure.id
}

resource "tfe_variable_set" "defaults" {
  name   = "course-defaults"
  global = true
}

resource "tfe_variable" "owner" {
  key             = "owner"
  value           = "from-global-variable-set"
  category        = "terraform"
  variable_set_id = tfe_variable_set.defaults.id
}
