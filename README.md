
# Minio Terraform infrastructure

Set ups MinIO for object storage, supports LDAP for authentication and Vault for storing secrets available by policies

  

## Structure

`terraform/`: all configs for Terraform

`simple-go-client/`: simple http server for testing Vault login and retrieving secret data

`ldap`: simple LDAP config for testing LDAP login


## Terraform config
MinIO policies can be defined at `data/policies.yaml`  
MinIO groups and their policies can be defined at `data/groups.yaml`, the policies also will be attached to LDAP groups with the same name.
  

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
