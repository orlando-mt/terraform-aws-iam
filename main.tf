# ---------------------------------------------------------------------------
# IAM roles
# ---------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  for_each = var.roles

  name        = each.value.name
  description = each.value.description
  path        = each.value.path

  # Trust policy: accepted as a JSON string or an HCL object
  assume_role_policy = try(tostring(each.value.assume_role_policy), jsonencode(each.value.assume_role_policy))

  max_session_duration  = each.value.max_session_duration
  permissions_boundary  = each.value.permissions_boundary
  force_detach_policies = each.value.force_detach_policies

  tags = merge(var.common_tags, each.value.tags)
}

# ---------------------------------------------------------------------------
# Inline policies
# ---------------------------------------------------------------------------

resource "aws_iam_role_policy" "inline" {
  for_each = var.inline_policies

  name   = each.value.name
  role   = aws_iam_role.this[each.value.role_key].name
  policy = try(tostring(each.value.policy), jsonencode(each.value.policy))
}

# ---------------------------------------------------------------------------
# Customer managed policies
# ---------------------------------------------------------------------------

resource "aws_iam_policy" "custom" {
  for_each = var.custom_policies

  name        = each.value.name
  description = each.value.description
  path        = each.value.path
  policy      = try(tostring(each.value.policy), jsonencode(each.value.policy))

  tags = merge(var.common_tags, each.value.tags)
}

# ---------------------------------------------------------------------------
# Policy attachments
# ---------------------------------------------------------------------------

resource "aws_iam_role_policy_attachment" "aws_managed" {
  for_each = var.policy_attachments

  role       = aws_iam_role.this[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

resource "aws_iam_role_policy_attachment" "custom_managed" {
  for_each = var.custom_policy_attachments

  role       = aws_iam_role.this[each.value.role_key].name
  policy_arn = aws_iam_policy.custom[each.value.policy_key].arn
}

# ---------------------------------------------------------------------------
# Instance profiles (for roles assumed by EC2)
# ---------------------------------------------------------------------------

resource "aws_iam_instance_profile" "this" {
  for_each = { for k, v in var.roles : k => v if v.create_instance_profile }

  name = each.value.name
  role = aws_iam_role.this[each.key].name

  tags = merge(var.common_tags, each.value.tags)
}
