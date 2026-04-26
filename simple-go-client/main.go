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
<head><title>LDAP Login</title></head>
<body>
	<h2>Vault LDAP → MinIO Login</h2>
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

	// --- Vault client ---
	client, err := vault.NewClient(vault.DefaultConfig())
	if err != nil {
		http.Error(w, "Vault client error", 500)
		return
	}

	client.SetAddress("http://127.0.0.1:8200")

	// --- LDAP login ---
	loginPath := fmt.Sprintf("auth/ldap/login/%s", username)

	secret, err := client.Logical().Write(loginPath, map[string]interface{}{
		"password": password,
	})

	if err != nil || secret == nil || secret.Auth == nil {
		http.Error(w, "Invalid LDAP credentials", http.StatusUnauthorized)
		return
	}

	token := secret.Auth.ClientToken

	// Use token for next requests
	client.SetToken(token)

	// --- Read MinIO credentials from Vault ---
	// KV v2 path → data.data
	kvSecret, err := client.Logical().Read("secret/data/minio/creds")
	if err != nil || kvSecret == nil {
		http.Error(w, "Failed to read MinIO creds", 500)
		return
	}

	data := kvSecret.Data["data"].(map[string]interface{})

	accessKey := data["access_key"].(string)
	secretKey := data["secret_key"].(string)

	// for k, v := range kvSecret.Data {
	// 	fmt.Fprintf(w, "key %s value %s", k, v)
	// }
	// fmt.Fprintf(w, "AccessKey %s SecretKey %s\n", accessKey, secretKey)

	//--- Connect to MinIO ---
	minioClient, err := minio.New("127.0.0.1:9000", &minio.Options{
		Creds:  credentials.NewStaticV4(accessKey, secretKey, ""),
		Secure: false, // no HTTPS
	})
	if err != nil {
		http.Error(w, "MinIO connection failed", 500)
		return
	}

	// Test login by listing buckets
	_, err = minioClient.ListBuckets(context.Background())
	if err != nil {
		http.Error(w, fmt.Sprintf("MinIO login failed: %s", err), 401)
		return
	}

	// Success
	fmt.Fprintf(w, "<h2>Login successful!</h2>")
	fmt.Fprintf(w, "<p>Vault + MinIO access granted</p>")
}
