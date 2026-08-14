# Complete example

Creates two roles showing the common patterns:

- `app_server`: assumed by EC2, with an instance profile and the
  `AmazonSSMManagedInstanceCore` AWS managed policy
- `irsa_app`: assumed by a Kubernetes service account through the EKS OIDC
  provider, with an inline S3 policy and a reusable Secrets Manager policy

## Usage

```bash
terraform init
terraform plan -var "oidc_provider=oidc.eks.us-east-1.amazonaws.com/id/XXXX"
```
