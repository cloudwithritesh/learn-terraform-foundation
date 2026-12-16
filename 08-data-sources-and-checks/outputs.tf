output "team_owner" {
  value = local.team.owner
}

output "roster" {
  value = data.local_file.roster.content
}
