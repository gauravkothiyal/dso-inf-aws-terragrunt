include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  common_inputs      = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  region_inputs      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  environment_inputs = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  additional_tags    = { JiraTask = "SBX-4", Service = "orders" }
}

terraform {
  source = "tfr:///terraform-aws-modules/sqs/aws?version=5.2.2"
}

# Failed work messages land in the orders queue for replay.
dependency "orders" {
  config_path = "../queue"
}

inputs = {
  name                    = "sbx-dev-orders-worker"
  sqs_managed_sse_enabled = true
  redrive_policy = {
    deadLetterTargetArn = dependency.orders.outputs.queue_arn
    maxReceiveCount     = 5
  }
  tags = merge(local.common_inputs.inputs.tags, local.region_inputs.inputs.tags,
  local.environment_inputs.inputs.tags, local.additional_tags)
}
