provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}

module "iam" {
  source = "../../"

  roles = {
    # Role assumed by EC2 instances (with instance profile)
    app_server = {
      name                    = "example-app-server"
      description             = "Role for application EC2 instances"
      create_instance_profile = true

      assume_role_policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect    = "Allow"
            Principal = { Service = "ec2.amazonaws.com" }
            Action    = "sts:AssumeRole"
          }
        ]
      }
    }

    # Role assumed by a Kubernetes service account via IRSA
    irsa_app = {
      name                 = "example-irsa-app"
      description          = "IRSA role for the application service account"
      max_session_duration = 7200

      assume_role_policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Principal = {
              Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.oidc_provider}"
            }
            Action = "sts:AssumeRoleWithWebIdentity"
            Condition = {
              StringEquals = {
                "${var.oidc_provider}:sub" = "system:serviceaccount:default:example-app"
                "${var.oidc_provider}:aud" = "sts.amazonaws.com"
              }
            }
          }
        ]
      }
    }
  }

  # Inline policy: tightly scoped, lives and dies with the role
  inline_policies = {
    app_s3_read = {
      name     = "s3-read-app-bucket"
      role_key = "irsa_app"
      policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect   = "Allow"
            Action   = ["s3:GetObject", "s3:ListBucket"]
            Resource = ["arn:aws:s3:::example-app-bucket", "arn:aws:s3:::example-app-bucket/*"]
          }
        ]
      }
    }
  }

  # Reusable managed policy
  custom_policies = {
    read_secrets = {
      name        = "example-read-app-secrets"
      description = "Read application secrets from Secrets Manager"
      policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect   = "Allow"
            Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
            Resource = "arn:aws:secretsmanager:*:${data.aws_caller_identity.current.account_id}:secret:example/*"
          }
        ]
      }
    }
  }

  custom_policy_attachments = {
    irsa_secrets = {
      role_key   = "irsa_app"
      policy_key = "read_secrets"
    }
  }

  policy_attachments = {
    ssm_core = {
      role_key   = "app_server"
      policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    }
  }

  common_tags = {
    Project   = "example"
    ManagedBy = "terraform"
  }
}
