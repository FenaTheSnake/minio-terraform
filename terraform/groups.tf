# === GROUPS

resource "minio_iam_group" "admin" {
	name = "admin"
}

resource "minio_iam_group_policy_attachment" "admin" {
  group_name  = minio_iam_group.admin.name
  policy_name = minio_iam_policy.policies["admin"].id
}

resource "minio_iam_group" "developer" {
	name = "developer"
}

resource "minio_iam_group_policy_attachment" "developer" {
  group_name  = minio_iam_group.developer.name
  policy_name = minio_iam_policy.policies["developer"].id
}

resource "minio_iam_group" "tester" {
	name = "tester"
}

resource "minio_iam_group_policy_attachment" "tester" {
  group_name  = minio_iam_group.tester.name
  policy_name = minio_iam_policy.policies["tester"].id
}

# VAULT

# resource "vault_ldap_auth_backend_group" "minio_tester" {
#   backend = vault_ldap_auth_backend.default.path
#   groupname = "tester"

#   policies = ["minio-read"]
# }

# resource "vault_ldap_auth_backend_group" "minio_developer" {
#   backend = vault_ldap_auth_backend.default.path
#   groupname = "developer"

#   policies = ["minio-admin"]
# }

# resource "vault_kv_secret_v2" "minio" {
#   mount = "secret"
#   name  = "minio/creds"

#   data_json = jsonencode({
#     access_key = "ADMIN_ACCESS_KEY"
#     secret_key = "1Q2w3e4r!"
#   })
# }

# resource "vault_policy" "minio_read" {
#   name = "minio-read"

#   policy = <<EOT
# path "secret/data/minio/creds" {
#   capabilities = ["read"]
# }
# EOT
# }

# resource "vault_policy" "minio_admin" {
#   name = "minio-admin"

#   policy = <<EOT
# path "secret/data/minio/*" {
#   capabilities = ["create", "read", "update", "delete", "list"]
# }
# EOT
# }