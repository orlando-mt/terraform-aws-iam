region = "us-east-1"

# Take this from the EKS module output oidc_provider_url
oidc_provider = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE"

roles = {
  # Role assumed by EC2 instances (with instance profile)
  app_server = {
    name                    = "example-app-server"
    description             = "Role for application EC2 instances"
    create_instance_profile = true

    assume_role_policy = <<-POLICY
      {
        "Version": "2012-10-17",
        "Statement": [
          {
            "Effect": "Allow",
            "Principal": { "Service": "ec2.amazonaws.com" },
            "Action": "sts:AssumeRole"
          }
        ]
      }
    POLICY
  }

  # Role assumed by a Kubernetes service account through IRSA
  irsa_app = {
    name                 = "example-irsa-app"
    description          = "IRSA role for the application service account"
    max_session_duration = 7200

    assume_role_policy = <<-POLICY
      {
        "Version": "2012-10-17",
        "Statement": [
          {
            "Effect": "Allow",
            "Principal": {
              "Federated": "arn:aws:iam::ACCOUNT_ID:oidc-provider/OIDC_PROVIDER"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
              "StringEquals": {
                "OIDC_PROVIDER:sub": "system:serviceaccount:default:example-app",
                "OIDC_PROVIDER:aud": "sts.amazonaws.com"
              }
            }
          }
        ]
      }
    POLICY
  }
}

# Inline policy: tightly scoped, lives and dies with the role
inline_policies = {
  app_s3_read = {
    name     = "s3-read-app-bucket"
    role_key = "irsa_app"
    policy   = <<-POLICY
      {
        "Version": "2012-10-17",
        "Statement": [
          {
            "Effect": "Allow",
            "Action": ["s3:GetObject", "s3:ListBucket"],
            "Resource": [
              "arn:aws:s3:::example-app-bucket",
              "arn:aws:s3:::example-app-bucket/*"
            ]
          }
        ]
      }
    POLICY
  }
}

# Reusable managed policy
custom_policies = {
  read_secrets = {
    name        = "example-read-app-secrets"
    description = "Read application secrets from Secrets Manager"
    policy      = <<-POLICY
      {
        "Version": "2012-10-17",
        "Statement": [
          {
            "Effect": "Allow",
            "Action": [
              "secretsmanager:GetSecretValue",
              "secretsmanager:DescribeSecret"
            ],
            "Resource": "arn:aws:secretsmanager:*:ACCOUNT_ID:secret:example/*"
          }
        ]
      }
    POLICY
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
