# Ansible 03 — Solution Files

This directory contains the instructor/reference files supplied for the hands-on exercises.

- Static and dynamic inventory examples
- Facts, variables, and user-management playbooks
- Ansible Vault encrypted variable files
- AWS Systems Manager Parameter Store Vault password helper
- Ansible configuration example

## Important

- The inventory file uses placeholder IP addresses and key filenames. Replace them only in your local lab copy.
- `myuser.yml` contains a placeholder password, not a usable credential.
- The three `secret*.yml` files are Ansible Vault ciphertext copied from the supplied solution materials. Their Vault password is not included here.
- Do not commit private SSH keys, AWS credentials, plaintext passwords, Vault password files, or live infrastructure addresses.
- The `vault_passwd.sh` script expects an SSM SecureString parameter named `serag-vault_passwd` and an IAM role that can read/decrypt that parameter.
