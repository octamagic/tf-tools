provider "aws" {
  region = "us-east-1"
}

module "groups" {
  source      = "../../../iam-groups"
  name_prefix = "example"
}

module "users" {
  source = "../.."
  users = {
    alice = { groups = [module.groups.group_names["admins"]] }
    bob   = { groups = [module.groups.group_names["readonly"]] }
  }
}

output "user_names" {
  value = module.users.user_names
}
