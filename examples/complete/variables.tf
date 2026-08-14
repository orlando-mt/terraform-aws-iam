variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "oidc_provider" {
  description = "EKS OIDC provider URL without the https:// prefix (e.g. oidc.eks.us-east-1.amazonaws.com/id/XXXX)"
  type        = string
  default     = "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE"
}
