# Default configuration: used by any aws_ resource without a provider argument
provider "aws" {
  region                      = "ap-southeast-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
}

# Second configuration of the same provider
provider "aws" {
  alias                       = "sydney"
  region                      = "ap-southeast-2"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
}
