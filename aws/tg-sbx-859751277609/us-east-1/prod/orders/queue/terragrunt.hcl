# Protected tier: a change here waits for approval in tg-protected after merge.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  common_inputs      = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  region_inputs      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  environment_inputs = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  additional_tags    = { JiraTask = "SBX-3", Service = "orders" }
}

terraform {
  source = "tfr:///terraform-aws-modules/sqs/aws?version=5.2.2"
}

inputs = {
  name                       = "sbx-prod-orders"
  sqs_managed_sse_enabled    = true
  visibility_timeout_seconds = 60
  tags = merge(local.common_inputs.inputs.tags, local.region_inputs.inputs.tags,
  local.environment_inputs.inputs.tags, local.additional_tags)
}
