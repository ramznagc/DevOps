# Terraform files — Ansible 05

These files provision the three-node lab used in the [Ansible 05 — Using Roles](../README.md) lesson.

## Before running

1. Confirm the three AMI IDs in `myvars.auto.tfvars` exist in the selected AWS region and correspond, in order, to Amazon Linux 2023, RHEL 9, and Ubuntu 22.04.
2. Set `mykey` to an existing EC2 key-pair name.
3. Set `ssh_allowed_cidr` to your public IP in CIDR notation (usually `/32`).
4. Confirm the private key exists at `~/.ssh/<key-name>.pem`.

## Commands

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
terraform output
terraform destroy
```

The control node receives the Ansible configuration and private key through Terraform provisioners. This is lab-only convenience and may expose sensitive key material through the instance and Terraform state. Do not reuse a personal or production key.
