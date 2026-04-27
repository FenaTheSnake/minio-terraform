package main

import (
	"context"
	"fmt"
	"html/template"
	"log"
	"net/http"

	vault "github.com/hashicorp/vault/api"
	"github.com/minio/minio-go/v7"
	"github.com/minio/minio-go/v7/pkg/credentials"
)

var loginTemplate = `
<!DOCTYPE html>
<html>
<head><title>LDAP Vault Login</title></head>
<body>
	<h2>Vault to MinIO login</h2>
	<form method="POST" action="/login">
		<label>Username:</label><br>
		<input type="text" name="username"><br>
		<label>Password:</label><br>
		<input type="password" name="password"><br><br>
		<input type="submit" value="Login">
	</form>
</body>
</html>
`

func main() {
	http.HandleFunc("/", showLogin)
	http.HandleFunc("/login", handleLogin)

	fmt.Println("Server running on http://localhost:8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}

func showLogin(w http.ResponseWriter, r *http.Request) {
	tmpl := template.Must(template.New("login").Parse(loginTemplate))
	tmpl.Execute(w, nil)
}

func handleLogin(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Redirect(w, r, "/", http.StatusSeeOther)
		return
	}

	username := r.FormValue("username")
	password := r.FormValue("password")

	client, err := vault.NewClient(vault.DefaultConfig())
	if err != nil {
		http.Error(w, "Vault client error", 500)
		return
	}

	client.SetAddress("http://127.0.0.1:8200")

	loginPath := fmt.Sprintf("auth/ldap/login/%s", username)

	secret, err := client.Logical().Write(loginPath, map[string]interface{}{
		"password": password,
	})

	if err != nil || secret == nil || secret.Auth == nil {
		http.Error(w, "Invalid LDAP credentials", http.StatusUnauthorized)
		return
	}

	token := secret.Auth.ClientToken

	client.SetToken(token)

	kvSecret, err := client.Logical().Read(fmt.Sprintf("secret/data/minio/creds/%s", username))
	if err != nil || kvSecret == nil {
		http.Error(w, fmt.Sprintf("Failed to read MinIO creds: %s", err), 500)
		return
	}

	data := kvSecret.Data["data"].(map[string]interface{})

	accessKey := data["access_key"].(string)
	secretKey := data["secret_key"].(string)

	minioClient, err := minio.New("127.0.0.1:9000", &minio.Options{
		Creds:  credentials.NewStaticV4(accessKey, secretKey, ""),
		Secure: false, // no HTTPS
	})
	if err != nil {
		http.Error(w, "MinIO connection failed", 500)
		return
	}

	_, err = minioClient.ListBuckets(context.Background())
	if err != nil {
		http.Error(w, fmt.Sprintf("MinIO login failed: %s", err), 401)
		return
	}

	fmt.Fprintf(w, "%s: MinIO access granted\nAccess key: %s\nSecret key: %s", username, accessKey, secretKey)
}
