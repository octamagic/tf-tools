provider "aws" {
  region = "us-east-1"
}

module "access_analyzer" {
  source      = "../.."
  name_prefix = "example"
}
