# === POLICIES

resource "minio_iam_policy" "policies" {
  for_each = local.policies_config.policies

  name = each.key

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      for stmt in each.value.statements : {
        Effect   = stmt.effect
        Action   = stmt.actions
        Resource = stmt.resources
      }
    ]
  })
}

# resource "minio_iam_policy" "admin" {
# 	name = "admin"
# 	policy= <<EOF
# {
# 	"Version":"2012-10-17",
# 	"Statement": [
# 		{
# 			"Sid":"Admin",
# 			"Effect": "Allow",
# 			"Action": ["s3:*"],
# 			"Principal":"*",
# 			"Resource": "arn:aws:s3:::*"
# 		}
# 	]
# }
# EOF
# }

# resource "minio_iam_policy" "developer" {
# 	name = "developer"
# 	policy= <<EOF
# {
# 	"Version":"2012-10-17",
# 	"Statement": [
# 		{
# 			"Sid":"Developer",
# 			"Effect": "Allow",
# 			"Action": ["s3:GetObject", "s3:DeleteObject", "s3:GetObjectAttributes", "s3:RestoreObject", "s3:PutObject", "s3:ListBucket"],
# 			"Principal":"*",
# 			"Resource": "arn:aws:s3:::*"
# 		}
# 	]
# }
# EOF
# }

# resource "minio_iam_policy" "tester" {
# 	name = "Tester"
# 	policy= <<EOF
# {
# 	"Version":"2012-10-17",
# 	"Statement": [
# 		{
# 			"Sid":"Tester",
# 			"Effect": "Allow",
# 			"Action": ["s3:GetObject", "s3:ListBucket"],
# 			"Principal":"*",
# 			"Resource": "arn:aws:s3:::*"
# 		}
# 	]
# }
# EOF
# }