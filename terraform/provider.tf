terraform {
	required_providers {
		minio = {
			source = "aminueza/minio"
			#version = "3.33.1"
		}
		vault = {
			source = "hashicorp/vault"
		}
	}
}

provider "minio" {
	minio_server = "localhost:9000"
	minio_user = "minioadmin"
	minio_password = "minioadmin"
}

provider "vault" {
	address = "http://localhost:8200"
	token = "myroot"
	skip_tls_verify = "true"
}