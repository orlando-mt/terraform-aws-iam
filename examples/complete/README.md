# Complete example

Creates two roles showing the common patterns:

- `app_server`: assumed by EC2, with an instance profile and the
  `AmazonSSMManagedInstanceCore` AWS managed policy
- `irsa_app`: assumed by a Kubernetes service account through the EKS OIDC
  provider, with an inline S3 policy and a reusable Secrets Manager policy

Policies live in [`terraform.tfvars`](./terraform.tfvars) as JSON documents.
The `ACCOUNT_ID` and `OIDC_PROVIDER` placeholders are substituted at plan
time, so the file contains no hardcoded account numbers.

## Usage

```bash
terraform init
terraform plan
```
