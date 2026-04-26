# === GROUPS

locals {
  groups_config = yamldecode(file("${path.module}/data/groups.yaml"))

  group_policy_pairs = {
    for pair in flatten([
      for group_name, group in local.groups_config.groups : [
        for policy in group.policies : {
          key    = "${group_name}-${policy}"
          group  = group_name
          policy = policy
        }
      ]
    ]) : pair.key => {
      group  = pair.group
      policy = pair.policy
    }
  }
  group_users_pairs = {
    for pair in flatten([
      for group_name, group in local.groups_config.groups : [
        for user in group.users : {
          key    = "${group_name}-${user}"
          group  = group_name
          user = user
        }
      ]
    ]) : pair.key => {
      group  = pair.group
      user = pair.user
    }
  }
}

resource "minio_iam_group" "groups" {
  for_each = local.groups_config.groups

  name = each.key
}
resource "minio_iam_group_policy_attachment" "group_policy_attachments" {
  for_each = local.group_policy_pairs

  group_name  = each.value.group
  policy_name = each.value.policy
}
resource "minio_iam_group_user_attachment" "group_user_attachments" {
  for_each = local.group_users_pairs

  group_name = each.value.group
  user_name = each.value.user
}

# resource "minio_iam_group" "admin" {
# 	name = "admin"
# }

# resource "minio_iam_group_policy_attachment" "admin" {
#   group_name  = minio_iam_group.admin.name
#   policy_name = minio_iam_policy.policies["admin"].id
# }

# resource "minio_iam_group" "developer" {
# 	name = "developer"
# }

# resource "minio_iam_group_policy_attachment" "developer" {
#   group_name  = minio_iam_group.developer.name
#   policy_name = minio_iam_policy.policies["developer"].id
# }

# resource "minio_iam_group" "tester" {
# 	name = "tester"
# }

# resource "minio_iam_group_policy_attachment" "tester" {
#   group_name  = minio_iam_group.tester.name
#   policy_name = minio_iam_policy.policies["tester"].id
# }