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
}

# Create groups from group.yaml and attach the specified policies

resource "minio_iam_group" "groups" {
  for_each = local.groups_config.groups

  name = each.key
}
resource "minio_iam_group_policy_attachment" "group_policy_attachments" {
  for_each = local.group_policy_pairs

  group_name  = each.value.group
  policy_name = each.value.policy
}