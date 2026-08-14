# Changelog

## [1.0.0] - 2026-07-30

### Added
- Initial release: IAM roles, inline policies, customer managed policies
  and attachments driven by typed maps
- Policies accepted as JSON strings or HCL objects
- Optional instance profiles for EC2 roles
- Referential validations: every role_key/policy_key must exist, policy
  ARNs well formed, session duration within AWS limits
