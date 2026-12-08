locals {
  version = "2.4"

  # The current name wins when it was supplied; a superseded one fills in for
  # a consumer who has not moved yet, so their setting - an opt-out especially
  # - survives the rename. All default null so "not supplied" is tellable from
  # "supplied as false", which is the whole point: coalescing the superseded
  # name first would override an explicit new-name false with a stale true.
  agent_discovery = coalesce(
    var.agent_discovery_readonly,
    var.bedrock_agents_readonly,
    var.bedrock_agentcore_agents_readonly,
    true,
  )
  mcp_discovery = coalesce(
    var.mcp_discovery_readonly,
    var.bedrock_agentcore_readonly,
    true,
  )
  # Activity is joined to the agents discovery finds, so alone it is a
  # warning in Hush and log reads nobody asked for; it follows discovery
  # unless set
  agent_activity = coalesce(var.agent_activity_readonly, local.agent_discovery)

  self_managed = var.permission_model == "SELF_MANAGED"
  # the calling account gets its role from single.tf, so the StackSet must skip
  # it; AWS already skips the management account (call_as SELF)
  skip_caller = local.self_managed || var.call_as == "DELEGATED_ADMIN"

  hush_account_arn = "arn:aws:iam::${var.hush_account_id}:root"
  role_name        = "${var.role_prefix}${random_id.suffix.hex}"
  # a StackSet name allows only letters, digits and hyphens
  stackset_name = "${replace(var.role_prefix, "/[^-a-zA-Z0-9]/", "-")}${random_id.suffix.hex}"

  common_tags = merge(
    {
      Name                = local.role_name
      Version             = local.version
      CreatedBy           = "Terraform"
      S3TFStateBucketTags = length(var.s3_tf_state_bucket_tags) > 0 ? base64encode(jsonencode(var.s3_tf_state_bucket_tags)) : ""
    },
    var.tags
  )
}
