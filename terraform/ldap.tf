# === LDAP

# locals {
#   ldapgroups_config = yamldecode(file("${path.module}/data/ldapgroups.yaml"))
# }

#only one minio_iam_idp_ldap can exist and it is really bugged, do not add another and do not rename this one
resource "minio_iam_idp_ldap" "default" {
	server_addr = "openldap:389"
	lookup_bind_dn="cn=admin,dc=example,dc=org"
	lookup_bind_password="admin"

	user_dn_search_base_dn="dc=example,dc=org"
	user_dn_search_filter="(uid=%s)"

	group_search_base_dn = "ou=Groups,dc=example,dc=org"
	group_search_filter = "(member=%d)"

	tls_skip_verify = "true"
	server_insecure = "true"
	starttls = "false"
}

resource "minio_iam_ldap_group_policy_attachment" "ldap_group_policy_attachments" {
  for_each = local.group_policy_pairs

  group_dn  = "CN=${each.value.group},OU=Groups,DC=example,DC=org"
  policy_name = each.value.policy
}

# todo: automate LDAP groups to MinIO policies attachment?

# resource "minio_iam_ldap_group_policy_attachment" "ldap_policies_attachments" {
# 	for_each = local.group_policy_pairs

# 	group_dn = "CN=${each.value},OU=Groups,DC=example,DC=org"
# 	policy_name = minio_iam_policy.policies[each.value].id

# 	#group_dn = "CN=admin,OU=Groups,DC=example,DC=org"
# 	#policy_name = minio_iam_policy.policies["admin"].id
# }

# resource "minio_iam_ldap_group_policy_attachment" "admin" {
# 	group_dn = "CN=admin,OU=Groups,DC=example,DC=org"
# 	policy_name = minio_iam_policy.policies["admin"].id
# }
# resource "minio_iam_ldap_group_policy_attachment" "developer" {
# 	group_dn = "CN=developer,OU=Groups,DC=example,DC=org"
# 	policy_name = minio_iam_policy.policies["developer"].id
# }
# resource "minio_iam_ldap_group_policy_attachment" "tester" {
# 	group_dn = "CN=tester,OU=Groups,DC=example,DC=org"
# 	policy_name = minio_iam_policy.policies["create_only_prefixed_buckets"].id
# }
