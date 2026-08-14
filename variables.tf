variable "roles" {
  description = <<-EOT
    Map of IAM roles to create. Each entry supports:
      - name (required): role name.
      - assume_role_policy (required): trust policy as a JSON string or HCL object.
      - description (optional): role description.
      - path (optional, "/"): IAM path.
      - max_session_duration (optional, 3600): 3600-43200 seconds.
      - permissions_boundary (optional): boundary policy ARN.
      - force_detach_policies (optional, false): detach policies on destroy.
      - create_instance_profile (optional, false): create an instance profile
        for EC2 roles.
      - tags (optional): per-role tags.
  EOT
  type = map(object({
    name                    = string
    assume_role_policy      = any
    description             = optional(string)
    path                    = optional(string, "/")
    max_session_duration    = optional(number, 3600)
    permissions_boundary    = optional(string)
    force_detach_policies   = optional(bool, false)
    create_instance_profile = optional(bool, false)
    tags                    = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.roles : r.max_session_duration >= 3600 && r.max_session_duration <= 43200
    ])
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "inline_policies" {
  description = "Map of inline policies attached to roles. role_key must exist in var.roles"
  type = map(object({
    name     = string
    role_key = string
    policy   = any
  }))
  default = {}

  validation {
    condition     = alltrue([for p in var.inline_policies : contains(keys(var.roles), p.role_key)])
    error_message = "Every inline_policies role_key must match a key in var.roles."
  }
}

variable "custom_policies" {
  description = "Map of customer managed policies to create"
  type = map(object({
    name        = string
    policy      = any
    description = optional(string)
    path        = optional(string, "/")
    tags        = optional(map(string), {})
  }))
  default = {}
}

variable "policy_attachments" {
  description = "Map of AWS managed policy ARNs to attach to roles"
  type = map(object({
    role_key   = string
    policy_arn = string
  }))
  default = {}

  validation {
    condition     = alltrue([for a in var.policy_attachments : contains(keys(var.roles), a.role_key)])
    error_message = "Every policy_attachments role_key must match a key in var.roles."
  }

  validation {
    condition     = alltrue([for a in var.policy_attachments : startswith(a.policy_arn, "arn:")])
    error_message = "policy_arn must be a full IAM policy ARN."
  }
}

variable "custom_policy_attachments" {
  description = "Map of customer managed policies (from var.custom_policies) to attach to roles"
  type = map(object({
    role_key   = string
    policy_key = string
  }))
  default = {}

  validation {
    condition     = alltrue([for a in var.custom_policy_attachments : contains(keys(var.roles), a.role_key)])
    error_message = "Every custom_policy_attachments role_key must match a key in var.roles."
  }

  validation {
    condition     = alltrue([for a in var.custom_policy_attachments : contains(keys(var.custom_policies), a.policy_key)])
    error_message = "Every custom_policy_attachments policy_key must match a key in var.custom_policies."
  }
}

variable "common_tags" {
  description = "Common tags applied to all IAM resources"
  type        = map(string)
  default     = {}
}
