# Exercises the S3 rules; try force_destroy = true or a public ACL in a PR to watch OPA deny it.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  common_inputs      = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  region_inputs      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  environment_inputs = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  additional_tags    = { JiraTask = "SBX-2", Service = "uploads", NotifyQueueArn = "arn:aws:sqs:us-east-1:859751277609:sbx-dev-orders" }
}

terraform {
  source = "tfr:///terraform-aws-modules/s3-bucket/aws?version=5.18.0"
}

inputs = {
  bucket        = "sbx-dev-uploads-859751277609"
  force_destroy = false
  versioning    = { enabled = true }
  server_side_encryption_configuration = {
    rule = { apply_server_side_encryption_by_default = { sse_algorithm = "aws:kms" } }
  }
  tags = merge(local.common_inputs.inputs.tags, local.region_inputs.inputs.tags,
  local.environment_inputs.inputs.tags, local.additional_tags)
}
