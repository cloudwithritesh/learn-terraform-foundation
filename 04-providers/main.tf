# Demo 1: no provider block needed
resource "random_pet" "name" {
  length = 2
}

# Demo 2: local name that differs from the type
data "http" "terraform_latest" {
  provider = hashicorp-http
  url      = "https://checkpoint-api.hashicorp.com/v1/check/terraform"
}

# Demo 3: aliases
data "aws_region" "default" {}

data "aws_region" "sydney" {
  provider = aws.sydney
}
