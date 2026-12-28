variable "type" {
  description = "Deployment type: 'single' for one account, 'stackset' for multi-account via CloudFormation StackSet."
  type        = string
  default     = "single"

  validation {
    condition     = contains(["single", "stackset"], var.type)
    error_message = "type must be 'single' or 'stackset'."
  }
}

variable "hush_org_id" {
  description = "Unique identifier for your organization, shown as the External ID in the Hush Security onboarding flow and used as the external ID for cross-account role assumption."
  type        = string

  validation {
    condition     = can(regex("^org-[a-zA-Z0-9]+$", var.hush_org_id)) && length(var.hush_org_id) >= 8 && length(var.hush_org_id) <= 30
    error_message = "hush_org_id must be a valid Hush organization ID (e.g., org-us1234567890abc)."
  }
}

variable "hush_account_id" {
  description = "Hush Security AWS account ID to trust for cross-account access."
  type        = string
  default     = "976193264428"

  validation {
    condition     = can(regex("^[0-9]{12}$", var.hush_account_id))
    error_message = "hush_account_id must be a 12-digit AWS account ID."
  }
}

variable "role_prefix" {
  description = "Prefix of the IAM role's and StackSet's names, each followed by a random 16-character suffix."
  type        = string
  default     = "hush-security-"

  validation {
    condition     = can(regex("^[a-zA-Z][\\w+=,.@-]{0,47}$", var.role_prefix))
    error_message = "role_prefix must start with a letter, as a StackSet name does, and be up to 48 of the characters IAM allows in a role name: alphanumerics and +=,.@_-"
  }
}

variable "codeartifact_readonly" {
  description = "Enable CodeArtifact read-only access."
  type        = bool
  default     = true
}

variable "ecr_readonly" {
  description = "Enable ECR read-only access for container image scanning."
  type        = bool
  default     = true
}

variable "certificates_readonly" {
  description = "Enable read-only access to the public certificates held in IAM, ACM and ACM Private CA."
  type        = bool
  default     = true
}

variable "secrets_manager_readonly" {
  description = "Enable Secrets Manager read-only access."
  type        = bool
  default     = true
}

variable "ssm_parameter_store_readonly" {
  description = "Enable SSM Parameter Store read-only access."
  type        = bool
  default     = true
}

variable "kms_readonly" {
  description = "Enable KMS read-only access."
  type        = bool
  default     = true
}

variable "kms_decrypt" {
  description = "Allow kms:Decrypt on the account's keys, to read Secrets Manager and SSM values under customer-managed keys."
  type        = bool
  default     = true
}

variable "s3_tf_state_readonly" {
  description = "Enable S3 read-only access for Terraform state file scanning."
  type        = bool
  default     = true
}

variable "s3_tf_state_bucket_arns" {
  description = "List of S3 bucket ARNs containing Terraform state files. Leave empty for auto discovery."
  type        = list(string)
  default     = null
}

variable "s3_tf_state_bucket_tags" {
  description = "Map of S3 bucket tags containing Terraform state files. Leave empty for auto discovery."
  type        = map(string)
  default     = {}
}

variable "s3_tf_state_object_arns" {
  description = "List of specific S3 object ARNs for Terraform state files. Null uses default pattern (*.tfstate)."
  type        = list(string)
  default     = null
}

variable "agent_skills_s3_arns" {
  description = "S3 locations holding agent skills (AgentCore harness S3 skills and runtime code), as bucket or folder ARNs ending with a slash, e.g. arn:aws:s3:::my-bucket/ or arn:aws:s3:::my-bucket/skills/. Grants read access to the objects under them."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for a in var.agent_skills_s3_arns :
      can(regex("^arn:aws:s3:::[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]/([^*?,]*/)?$", a))
    ])
    error_message = "Each agent_skills_s3_arns entry must be a bucket or folder ARN ending with a slash, without wildcards."
  }
}

variable "security_audit" {
  description = "Attach the AWS managed SecurityAudit policy. No feature requires it, since each one grants its own reads. It gives Hush broad read-only access, so reads that later versions of this module add keep working until it is upgraded."
  type        = bool
  default     = true
}

variable "send_events" {
  description = "Whether to send AWS resource change events to Hush via EventBridge."
  type        = bool
  default     = true
}

# Superseded by the three toggles below. Terraform has no `moved` equivalent
# for input variables, so removing them outright fails a consumer's next plan
# with "An argument named ... is not expected here". Default null means "not
# supplied"; an explicit value still wins, so an existing opt-out is kept.
variable "bedrock_agents_readonly" {
  description = "Deprecated, use agent_discovery_readonly."
  type        = bool
  default     = null
}

variable "bedrock_agentcore_agents_readonly" {
  description = "Deprecated, use agent_discovery_readonly."
  type        = bool
  default     = null
}

variable "bedrock_agentcore_readonly" {
  description = "Deprecated, use mcp_discovery_readonly."
  type        = bool
  default     = null
}

variable "agent_discovery_readonly" {
  description = "Enable agent discovery read-only access. Covers both AWS agent platforms - classic Bedrock Agents and Bedrock AgentCore harnesses and runtimes - since which platform an agent runs on is not a separate decision."
  type        = bool
  default     = null
}

variable "mcp_discovery_readonly" {
  description = "Enable MCP server discovery read-only access. Covers the AgentCore gateways an account exposes as MCP servers, which is the MCP server inventory rather than the agent inventory."
  type        = bool
  default     = null
}

variable "agent_activity_readonly" {
  description = "Enable agent-activity read-only access for the activity feed. Grants scoped CloudWatch Logs reads on the AgentCore span and gateway log groups, which carry agent prompts, tool arguments and tool results. Also grants the CloudTrail and AgentCore reads that tie activity to its agents and gateways. Null follows agent discovery."
  type        = bool
  default     = null
}

variable "allowed_regions" {
  description = "List of AWS regions to restrict access to. Null allows all regions."
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to created resources."
  type        = map(string)
  default     = {}
}

# StackSet mode variables

variable "stackset_template_url" {
  description = "S3 URL of the CloudFormation template for StackSet deployment."
  type        = string
  default     = "https://hush-security-public.s3.eu-west-1.amazonaws.com/cf_templates/aws_onboarding.yaml"
}

variable "stackset_region" {
  description = "Region to deploy the StackSet instances to. The stack holds only a global IAM role."
  type        = string
  default     = "us-east-1"
}

variable "organizational_unit_ids" {
  description = "List of AWS Organizations OU IDs to deploy the StackSet to."
  type        = list(string)
  default     = []
}

variable "account_ids" {
  description = "List of AWS account IDs to deploy the StackSet to."
  type        = list(string)
  default     = []
}

variable "auto_deployment" {
  description = "Automatically deploy to new accounts added to the target OUs."
  type        = bool
  default     = true
}

variable "call_as" {
  description = "Whether to run as the management account (SELF) or delegated administrator (DELEGATED_ADMIN)."
  type        = string
  default     = "DELEGATED_ADMIN"
}

variable "exclude_caller_from_ous" {
  description = "Skip the calling account when deploying to organizational_unit_ids, for a delegated administrator inside a target OU. Changing it replaces the StackSet instance."
  type        = bool
  default     = false
}

variable "permission_model" {
  description = "StackSet permission model: SERVICE_MANAGED deploys through AWS Organizations, SELF_MANAGED through administration and execution roles you created, for accounts outside an organization or without delegated StackSets admin."
  type        = string
  default     = "SERVICE_MANAGED"

  validation {
    condition     = contains(["SERVICE_MANAGED", "SELF_MANAGED"], var.permission_model)
    error_message = "permission_model must be 'SERVICE_MANAGED' or 'SELF_MANAGED'."
  }
}

variable "administration_role_arn" {
  description = "SELF_MANAGED only: ARN of the StackSet administration role. Null uses AWSCloudFormationStackSetAdministrationRole in the calling account."
  type        = string
  default     = null
}

variable "execution_role_name" {
  description = "SELF_MANAGED only: name of the StackSet execution role in each target account. Null uses AWSCloudFormationStackSetExecutionRole."
  type        = string
  default     = null
}
