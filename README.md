
# Minio Terraform infrastructure

Set ups MinIO for object storage, supports LDAP for authentication and Vault for vaildation and policies (WIP)

  

## Structure

`terraform/`: all configs for Terraform

`simple-go-client/`: simple http server for testing Vault login (WIP)

`ldap`: simple LDAP config for testing LDAP login

  

## Running

```bash
docker compose up
```

`localhost:9000` for MinIO UI

`localhost:8081` for testing LDAP (phpLDAPadmin)

`localhost:8200` for Vault UI
  
  in `simple-go-client/` to test Vault login:
```bash
go run main.go
``` 
