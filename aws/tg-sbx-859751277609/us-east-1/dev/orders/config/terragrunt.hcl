# Depends on the queue: change both in one PR to see two waves (queue deploys, then this is planned).
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  common_inputs      = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  region_inputs      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  environment_inputs = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  additional_tags    = { JiraTask = "SBX-1", Service = "orders" }
}

terraform {
  source = "tfr:///terraform-aws-modules/ssm-parameter/aws?version=2.1.2"
}

dependency "queue" {
  config_path = "${dirname(find_in_parent_folders("environment.hcl"))}/orders/queue"
  mock_outputs = {
    queue_url = "https://sqs.us-east-1.amazonaws.com/000000000000/mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "show"]
}

inputs = {
  name  = "/sbx/dev/orders/queue-url"
  type  = "String"
  value = dependency.queue.outputs.queue_url
  tags = merge(local.common_inputs.inputs.tags, local.region_inputs.inputs.tags,
  local.environment_inputs.inputs.tags, local.additional_tags)
}
