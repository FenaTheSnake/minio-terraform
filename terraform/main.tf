
# === BUCKETS

resource "minio_s3_bucket" "images" {
	bucket = "images"
	acl = "public"
}