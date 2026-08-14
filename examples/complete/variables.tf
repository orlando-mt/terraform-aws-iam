variable "region" {
  description = "AWS region"
  type        = string
}

variable "oidc_provider" {
  description = "EKS OIDC provider URL without the https:// prefix (e.g. oidc.eks.us-east-1.amazonaws.com/id/XXXX)"
  type        = string
}

variable "roles" {
  description = "Roles to create. Use ACCOUNT_ID and OIDC_PROVIDER placeholders inside assume_role_policy"
  type = map(object({
    name                    = string
    assume_role_policy      = string
    description             = optional(string)
    path                    = optional(string, "/")
    max_session_duration    = optional(number, 3600)
    permissions_boundary    = optional(string)
    force_detach_policies   = optional(bool, false)
    create_instance_profile = optional(bool, false)
    tags                    = optional(map(string), {})
  }))
  default = {}
}

variable "inline_policies" {
  description = "Inline policies. Use the ACCOUNT_ID placeholder inside policy"
  type = map(object({
    name     = string
    role_key = string
    policy   = string
  }))
  default = {}
}

variable "custom_policies" {
  description = "Customer managed policies. Use the ACCOUNT_ID placeholder inside policy"
  type = map(object({
    name        = string
    policy      = string
    description = optional(string)
    path        = optional(string, "/")
    tags        = optional(map(string), {})
  }))
  default = {}
}

variable "policy_attachments" {
  description = "AWS managed policy attachments"
  type = map(object({
    role_key   = string
    policy_arn = string
  }))
  default = {}
}

variable "custom_policy_attachments" {
  description = "Customer managed policy attachments"
  type = map(object({
    role_key   = string
    policy_key = string
  }))
  default = {}
}

variable "common_tags" {
  description = "Tags applied to all IAM resources"
  type        = map(string)
  default     = {}
}
