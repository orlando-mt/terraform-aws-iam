# terraform-aws-iam

Terraform module to manage IAM roles, policies and attachments from typed map definitions — one module call for a whole set of related roles.

## Features

- Roles with trust policy, path, session duration, permissions boundary and tags
- **Policies accepted as JSON strings or HCL objects** — write trust and permission policies inline in HCL, no `jsonencode` juggling at the call site
- Inline policies (scoped to a single role) and customer managed policies (reusable across roles)
- Attachments for both AWS managed and customer managed policies
- Optional instance profiles for EC2 roles
- **Referential validations at plan time**: every `role_key` must exist in `roles`, every `policy_key` in `custom_policies`, policy ARNs must be well formed, session duration within AWS limits

## Usage

```hcl
module "iam" {
  source = "github.com/orlando-mt/terraform-aws-iam?ref=v1.0.0"

  roles = {
    irsa_app = {
      name = "my-app-irsa"

      assume_role_policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect    = "Allow"
            Principal = { Federated = "arn:aws:iam::123456789012:oidc-provider/${var.oidc_provider}" }
            Action    = "sts:AssumeRoleWithWebIdentity"
            Condition = {
              StringEquals = {
                "${var.oidc_provider}:sub" = "system:serviceaccount:default:my-app"
              }
            }
          }
        ]
      }
    }
  }

  inline_policies = {
    app_s3 = {
      name     = "s3-read"
      role_key = "irsa_app"
      policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect   = "Allow"
            Action   = ["s3:GetObject"]
            Resource = "arn:aws:s3:::my-bucket/*"
          }
        ]
      }
    }
  }

  common_tags = {
    Project   = "my-project"
    ManagedBy = "terraform"
  }
}
```

## Inline vs managed policies

- **Inline** (`inline_policies`): tied to one role, deleted with it. Use for permissions that only make sense for that role — the intent is unambiguous and nothing is left orphaned.
- **Customer managed** (`custom_policies` + `custom_policy_attachments`): standalone, reusable across roles, versioned by IAM. Use when several roles share the same permission set.

Prefer least privilege in both: scope `Resource` to specific ARNs rather than `*`, and reach for AWS managed policies only when they genuinely match the need.

> **Tip:** the `role_arns` output feeds IRSA annotations for EKS service accounts and the `role_arn` inputs of other modules in this portfolio.

## Examples

- [Complete](./examples/complete)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.9.0 |
| aws | >= 5.0 |

## Resources

| Name | Type |
|------|------|
| aws_iam_role.this | resource |
| aws_iam_role_policy.inline | resource |
| aws_iam_policy.custom | resource |
| aws_iam_role_policy_attachment.aws_managed | resource |
| aws_iam_role_policy_attachment.custom_managed | resource |
| aws_iam_instance_profile.this | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| roles | Roles to create (see structure in variables.tf) | `map(object)` | `{}` | no |
| inline_policies | Inline policies keyed to a role | `map(object)` | `{}` | no |
| custom_policies | Customer managed policies | `map(object)` | `{}` | no |
| policy_attachments | AWS managed policy attachments | `map(object)` | `{}` | no |
| custom_policy_attachments | Customer managed policy attachments | `map(object)` | `{}` | no |
| common_tags | Tags for all IAM resources | `map(string)` | `{}` | no |

### Per-role options

| Key | Description | Default |
|-----|-------------|---------|
| name | Role name | required |
| assume_role_policy | Trust policy (JSON or HCL) | required |
| description | Role description | `null` |
| path | IAM path | `"/"` |
| max_session_duration | 3600-43200 seconds | `3600` |
| permissions_boundary | Boundary policy ARN | `null` |
| force_detach_policies | Detach policies on destroy | `false` |
| create_instance_profile | Create an EC2 instance profile | `false` |
| tags | Per-role tags | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| role_arns / role_names / role_unique_ids | Role identity |
| custom_policy_arns / custom_policy_names | Customer managed policies |
| instance_profile_names / instance_profile_arns | Instance profiles |
<!-- END_TF_DOCS -->

## License

MIT. See [LICENSE](./LICENSE).
