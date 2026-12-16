variable "azure_client_id" {
  type        = string
  description = "App registration that HCP Terraform signs in as."
}

variable "azure_subscription_id" {
  type = string
}

variable "azure_tenant_id" {
  type = string
}

variable "github_repo" {
  type        = string
  description = "owner/repo of your copy of this course, for the VCS-driven prod workspace."
  default     = null
}

variable "oauth_token_id" {
  type        = string
  description = "OAuth token ID of the GitHub VCS provider in your organization (ot-...)."
  default     = null
}

variable "organization" {
  type = string
}
