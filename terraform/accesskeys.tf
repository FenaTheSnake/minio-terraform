resource "minio_iam_user" "admin1" {
	name = "admin1"
}

resource "minio_iam_user_policy_attachment" "admin1_policy" {
	user_name = "admin1"
	policy_name = "admin"
}

resource "minio_accesskey" "admin_accesskey" {
	user = minio_iam_user.admin1.name
	access_key = "ADMIN_ACCESS_KEY"
	secret_key = "1Q2w3e4r!"
	secret_key_version = "v1"
	status = "enabled"
}