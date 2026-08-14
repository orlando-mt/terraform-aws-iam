provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  # Replace placeholders in the policies defined in tfvars, so the file stays
  # free of hardcoded account IDs and OIDC providers
  roles = {
    for k, r in var.roles : k => merge(r, {
      assume_role_policy = replace(
        replace(r.assume_role_policy, "ACCOUNT_ID", local.account_id),
        "OIDC_PROVIDER", var.oidc_provider
      )
    })
  }

  inline_policies = {
    for k, p in var.inline_policies : k => merge(p, {
      policy = replace(p.policy, "ACCOUNT_ID", local.account_id)
    })
  }

  custom_policies = {
    for k, p in var.custom_policies : k => merge(p, {
      policy = replace(p.policy, "ACCOUNT_ID", local.account_id)
    })
  }
}

module "iam" {
  source = "../../"

  roles                     = local.roles
  inline_policies           = local.inline_policies
  custom_policies           = local.custom_policies
  policy_attachments        = var.policy_attachments
  custom_policy_attachments = var.custom_policy_attachments

  common_tags = var.common_tags
}
