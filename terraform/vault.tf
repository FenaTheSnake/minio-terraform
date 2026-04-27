resource "vault_ldap_auth_backend" "default" {
	url = "ldap://openldap:389"
	binddn="cn=admin,dc=example,dc=org"
	bindpass="admin"

	userdn="dc=example,dc=org"
	groupdn = "ou=Groups,dc=example,dc=org"
	
	userattr = "uid"
	groupfilter = "(member={{.UserDN}})"
}

# resource "vault_kv_secret_v2" "minio" {
#   mount = "secret"
#   name  = "minio/creds"

#   data_json = jsonencode({
#     access_key = "ADMIN_ACCESS_KEY"
#     secret_key = "1Q2w3e4r!"
#   })
# }

locals {
  user_config = yamldecode(file("${path.module}/data/users.yaml"))
}

resource "vault_kv_secret_v2" "minio_users" {
    for_each = local.user_config.users

    mount = "secret"
    name  = "minio/creds/${each.key}"

    data_json = jsonencode({
        access_key = each.value.access_key
        secret_key = each.value.secret_key
    })
}

resource "vault_policy" "minio_user" {
    for_each = local.user_config.users

    name = "minio-${each.key}"

    policy = <<EOT
path "secret/data/minio/creds/${each.key}" {
  capabilities = ["read"]
}
EOT
}

resource "vault_ldap_auth_backend_user" "minio_vault_policies" {
    for_each = local.user_config.users

    username = each.key
    policies = ["minio-${each.key}"]

    backend = vault_ldap_auth_backend.default.path
}