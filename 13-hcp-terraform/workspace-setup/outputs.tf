output "workspaces" {
  value = { for k, w in tfe_workspace.this : k => w.html_url }
}
