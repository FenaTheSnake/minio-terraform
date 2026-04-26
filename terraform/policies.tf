# === POLICIES

locals {
  policies_config = yamldecode(file("${path.module}/data/policies.yaml"))
}

resource "minio_iam_policy" "policies" {
  for_each = local.policies_config.policies

  name = each.key

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      for stmt in each.value.statements : 
        merge({
          Effect    = stmt.effect
          Action    = stmt.actions
          Resource  = stmt.resources
        },
        lookup(stmt, "conditions", null) != null ? {
          Condition = stmt.conditions
        } : {}
      )
    ]
  })
}