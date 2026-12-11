# Same contract as dso-inf-aws-terragrunt's root.hcl: the folder path is the configuration.
locals {
  rel_path           = replace(path_relative_to_include(), "\\", "/")
  parts              = split("/", local.rel_path)
  account_or_project = local.parts[0]
  is_global          = local.parts[1] == "_global"
  region             = local.is_global ? "us-east-1" : local.parts[1]
  environment        = local.parts[2]
  module_name        = join("/", slice(local.parts, 3, length(local.parts)))
  state_key = local.is_global ? "aws/global/${local.environment}/${local.module_name}/terraform.tfstate" : "aws/${local.region}/${local.environment}/${local.module_name}/terraform.tfstate"
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket       = "${local.account_or_project}-aws-terraform-tfstate"
    key          = local.state_key
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region = "${local.region}"
    }
  EOF
}
