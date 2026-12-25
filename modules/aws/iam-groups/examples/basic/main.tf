provider "aws" {
  region = "us-east-1"
}

module "groups" {
  source      = "../.."
  name_prefix = "example"
}

output "group_names" {
  value = module.groups.group_names
}
