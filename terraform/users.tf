locals {
  users_config = yamldecode(file("${path.module}/data/users.yaml"))
}

# resource "minio_iam_user" "admin1" {
# 	name = "admin1"
# }

# resource "minio_iam_user_policy_attachment" "admin1_policy" {
# 	user_name = "admin1"
# 	policy_name = "admin"
# }

# resource "minio_accesskey" "admin_accesskey" {
# 	user = minio_iam_user.admin1.name
# 	access_key = "ADMIN_ACCESS_KEY"
# 	secret_key = "1Q2w3e4r!"
# 	secret_key_version = "v1"
# 	status = "enabled"
# }

resource "minio_iam_user" "users" {
  for_each = local.users_config.users
  name = each.key
}

resource "minio_accesskey" "accesskeys" {
  for_each = local.users_config.users

  user = each.key
  access_key = each.value.access_key
  secret_key = each.value.secret_key
  secret_key_version = "v1"
  status = each.value.status
}