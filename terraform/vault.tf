resource "vault_ldap_auth_backend" "default" {
	url = "ldap://openldap:389"
	binddn="cn=admin,dc=example,dc=org"
	bindpass="admin"

	userdn="dc=example,dc=org"
	groupdn = "ou=Groups,dc=example,dc=org"
	
	userattr = "uid"
	groupfilter = "(member={{.UserDN}})"
}

# TESTER policy

resource "vault_policy" "minio_tester" {
    name = "minio-tester"

    policy = <<EOT
path "secret/data/minio/tester/*" {
  capabilities = ["read"]
}
EOT
}

resource "vault_ldap_auth_backend_group" "tester" {
  backend   = vault_ldap_auth_backend.default.path
  groupname = "tester"

  policies = ["minio-tester"]
}

# DEVELOPER policy

resource "vault_policy" "minio_developer" {
    name = "minio-developer"

    policy = <<EOT
path "secret/data/minio/developer/*" {
  capabilities = ["create", "read", "update", "list"]
}
EOT
}

resource "vault_ldap_auth_backend_group" "developer" {
  backend   = vault_ldap_auth_backend.default.path
  groupname = "developer"

  policies = ["minio-developer"]
}

# storing some test data available only for developers

resource "vault_kv_secret_v2" "some_test_data" {
    mount = "secret"
    name = "minio/developer/dbpassword"

    data_json = jsonencode({
        db_password = "SECRET_DB_PASSWORD_AVAILABLE_ONLY_FOR_DEVELOPERS"
    })
}
