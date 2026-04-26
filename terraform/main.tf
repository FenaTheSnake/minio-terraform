locals {
  policies_config = yamldecode(file("${path.module}/data/policies.yaml"))
  //users_config    = yamldecode(file("${path.module}/data/users.yaml"))
}

# === BUCKETS

resource "minio_s3_bucket" "images" {
	bucket = "images"
	acl = "public"
}

# === USERS

# resource "minio_iam_user" "admin1" {
# 	name = "admin1"
# }

# resource "minio_iam_group_membership" "admin" {
# 	name = "admin-memberships"
	
# 	users = [
# 		"${minio_iam_user.admin1.name}"
# 	]
	
# 	group = minio_iam_group.admin.name
# }

# resource "minio_iam_user" "moderator1" {
# 	name = "moderator1"
# }
# resource "minio_iam_user" "moderator2" {
# 	name = "moderator2"
# }

# resource "minio_iam_group_membership" "moderator" {
# 	name = "moderator-memberships"
	
# 	users = [
# 		"${minio_iam_user.moderator1.name}",
# 		"${minio_iam_user.moderator2.name}"
# 	]
	
# 	group = minio_iam_group.moderator.name
# }

# resource "minio_iam_user" "user1" {
# 	name = "user1"
# }
# resource "minio_iam_user" "user2" {
# 	name = "user2"
# }
# resource "minio_iam_user" "user3" {
# 	name = "user3"
# }

# resource "minio_iam_group_membership" "user" {
# 	name = "user-memberships"
	
# 	users = [
# 		"${minio_iam_user.user1.name}",
# 		"${minio_iam_user.user2.name}",
# 		"${minio_iam_user.user3.name}"
# 	]
	
# 	group = minio_iam_group.user.name
# }

# # === ACCESS KEYS

# resource "minio_accesskey" "admin_accesskey" {
# 	user = minio_iam_user.admin1.name
# 	access_key = "ADMIN_ACCESS_KEY"
# 	secret_key = "1Q2w3e4r!"
# 	secret_key_version = "v1"
# 	status = "enabled"
# }

# resource "minio_accesskey" "moderator_accesskey" {
# 	user = minio_iam_user.moderator1.name
# 	access_key = "MODERATOR_ACCESS_KEY"
# 	secret_key = "1Q2w3e4r!"
# 	secret_key_version = "v1"
# 	status = "enabled"
# }

# resource "minio_accesskey" "user_accesskey" {
# 	user = minio_iam_user.user1.name
# 	access_key = "USER_ACCESS_KEY"
# 	secret_key = "1Q2w3e4r!"
# 	secret_key_version = "v1"
# 	status = "enabled"
# }

