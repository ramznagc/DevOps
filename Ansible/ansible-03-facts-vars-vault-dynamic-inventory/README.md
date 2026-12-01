# Ansible 03 — Facts, Variables, Vault and Dynamic Inventory

This hands-on lesson builds on Ansible installation and playbook fundamentals. It covers host variables, gathered facts, protected values with Ansible Vault, and AWS EC2 dynamic inventory.

## Learning outcomes

By the end of this lab, you will be able to:

- Define play-level variables and display them with the debug module.
- Gather and inspect facts from managed hosts.
- Read host-specific values from `ansible_facts`.
- Protect sensitive variables with Ansible Vault.
- Configure and inspect an AWS EC2 dynamic inventory.
- Use AWS Systems Manager Parameter Store as an external Vault password source.

## Lab architecture and prerequisites

The lab uses three Amazon Linux 2023 EC2 instances:

1. **Control node** — Ansible is installed here.
2. **Node 1** — managed host.
3. **Node 2** — managed host.

You need an AWS account, an existing EC2 key pair, Terraform, AWS CLI credentials for provisioning, and SSH access to the instances. Use a trusted public IP CIDR for SSH access. Do not open SSH to the entire internet.

## Repository layout

The hands-on guide and Terraform configuration are kept at the lesson root. Reference/solution files are separated under `solution/` and can be copied to the control node's `/home/ec2-user` directory when needed.

```text
ansible-03-facts-vars-vault-dynamic-inventory/
├── README.md
├── ansible.cfg
├── inventory.ini
├── terraform-files/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
└── solution/
    ├── README.md
    ├── .ansible.cfg
    ├── inventory.ini
    ├── inventory_aws_ec2.yml
    ├── myplaybook.yml
    ├── facts.yml
    ├── ipaddress.yml
    ├── create-user*.yml
    ├── user.yml
    ├── myuser.yml
    ├── secret*.yml
    └── vault_passwd.sh

```

Vault ciphertext files and plaintext password examples are intentionally not committed. Create your own secret files during the exercises.

## Solution reference files

The supplied reference versions of the exercise files are available in the [Solution folder](./Solution/README.md). Sensitive values, real host addresses, and private key paths are replaced with safe placeholders; create Vault ciphertext files locally during the exercises.

## Part 1 — Install and configure Ansible

### 1. Provision the EC2 lab

The `terraform-files/` directory creates three Amazon Linux 2023 instances. Configure your values:

```bash
cd terraform-files
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your existing key pair and trusted SSH CIDR.
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

The SSH ingress rule is restricted to `ssh_allowed_cidr`. HTTP ingress is disabled by default; add a CIDR only if your exercise requires HTTP access.

After provisioning, note the control node's public IP and the managed nodes' private IP addresses:

```bash
terraform output
```

Connect to the control node using your EC2 key pair:

```bash
ssh -i ~/.ssh/<KEY_FILE>.pem ec2-user@<CONTROL_NODE_PUBLIC_IP>
```

### 2. Install Ansible

On the control node:

```bash
sudo dnf update -y
sudo dnf install ansible -y
ansible --version
```

### 3. Copy the lesson files to the control node

From your local machine, copy the lesson files (or clone your repository) into `/home/ec2-user`. Keep your private key in that home directory only if required by the lab, and restrict its permissions:

```bash
chmod 400 /home/ec2-user/<KEY_FILE>.pem
```

Never commit the private key to Git.

### 4. Configure static inventory

Update `inventory.ini` with the private IP addresses of Node 1 and Node 2 and the correct key filename. The file in this repository contains placeholders, not live host addresses.

The lesson-level `ansible.cfg` points to `solution/inventory.ini` by default and keeps host-key checking enabled. Verify connectivity:

```bash
ansible all -i solution/inventory.ini -m ansible.builtin.ping -o
```

## Part 2 — Variables, debug and facts

### 1. Play-level variables

Review `myplaybook.yml`. It defines a different `ip_address` variable for each host and writes the value to `/home/ec2-user/myfile`.

Run it:

```bash
ansible-playbook myplaybook.yml
```

Replace the example IP placeholders with the actual private addresses in your lab. The debug task displays the variable value during execution.

### 2. Gather facts

Ansible gathers facts automatically at the start of a play unless `gather_facts: false` is set. You can inspect them directly:

```bash
ansible node1 -m ansible.builtin.setup
```

Run the supplied playbook to display the gathered facts:

```bash
ansible-playbook facts.yml
```

### 3. Read the default IPv4 address

The `ipaddress.yml` playbook reads `ansible_facts.default_ipv4.address` and displays the primary IPv4 address:

```bash
ansible-playbook ipaddress.yml
```

The default route may not be present on every host; the example uses a fallback message if the fact is unavailable.

## Part 3 — Protect sensitive data with Ansible Vault

### 1. Understand variable files

A variable file can be included with `vars_files`. Do not store real passwords in a plaintext file or commit such a file to Git.

Create your own variable file on the control node:

```bash
cat > myuser.yml <<'EOF'
username: example-user
password: replace-with-a-temporary-lab-password
EOF
```

The repository's `create-user.yml` demonstrates loading a Vault-protected `secret.yml`. Encrypt a new file rather than using a plaintext password file:

```bash
ansible-vault create secret.yml
```

Enter values such as `username` and `password` in the editor, save, and exit. Use a password you can remember for the lab; do not share it or commit it.

Run the playbook:

```bash
ansible-playbook create-user.yml --ask-vault-pass
```

### 2. Hash the Linux account password

The Linux `user` module expects a password hash, not a plaintext password. The `create-user-1.yml` and `create-user-2.yml` examples apply Ansible's `password_hash('sha512')` filter before setting the account password.

Create another encrypted variable file and run:

```bash
ansible-vault create secret-1.yml
ansible-playbook create-user-1.yml --ask-vault-pass
```

The playbooks use `no_log: true` for the user-creation task so password-related values are not printed in normal task output.

### 3. Use a password file (optional)

Ansible Vault supports `--vault-password-file`. A local plaintext password file is convenient for a short demonstration but is not a secure long-term solution:

```bash
ansible-playbook create-user-2.yml --vault-password-file ./vault_passwd.sh
```

For the AWS-based option below, the script retrieves the password from Systems Manager Parameter Store instead of containing the password itself.

## Part 4 — Dynamic inventory with the AWS EC2 plugin

### 1. Install the required dependencies

On the control node, install Python dependencies and the Ansible collection:

```bash
python3 -m pip install --user boto3 botocore
ansible-galaxy collection install amazon.aws
```

The control node needs AWS credentials. For an EC2-hosted control node, attach an IAM instance profile with least-privilege read permissions for EC2 inventory discovery (for example, `ec2:DescribeInstances`). Do not attach `AmazonEC2FullAccess` just to read inventory.

### 2. Configure the dynamic inventory plugin

The reference dynamic-inventory example is in `solution/inventory_aws_ec2.yml`. It uses the `amazon.aws.aws_ec2` plugin, searches running instances in `us-east-1`, filters by `ENV=dev`, groups instances by their Name tag, and uses the public IP as `ansible_host`.

The filename ends with `aws_ec2.yml`, which is required for plugin auto-detection. Inspect the discovered hosts:

```bash
ansible-inventory -i solution/inventory_aws_ec2.yml --graph
ansible-inventory -i solution/inventory_aws_ec2.yml --list
```

The EC2 instances created by this lesson are tagged with `ENV=dev`.

### 3. Test connectivity and run a playbook

Use the dynamic inventory explicitly:

```bash
ansible all -i solution/inventory_aws_ec2.yml -m ansible.builtin.ping
ansible-playbook -i solution/inventory_aws_ec2.yml solution/user.yml
```

If you want dynamic inventory to be the default, change the `inventory` setting in `ansible.cfg` to `inventory_aws_ec2.yml`. Keep the static inventory available as a fallback.

## Optional — Retrieve the Vault password from AWS Systems Manager Parameter Store

This optional exercise demonstrates an external Vault password source.

1. Create a SecureString parameter in Systems Manager Parameter Store named `serag-vault_passwd`.
2. Store your Vault password as the parameter value.
3. Attach an IAM instance profile to the control node that permits `ssm:GetParameter` for that specific parameter (and `kms:Decrypt` if you use a customer-managed KMS key).
4. Ensure the AWS CLI is installed and configured to use the instance profile.
5. Make the supplied script executable:

```bash
chmod 700 vault_passwd.sh
```

6. Test the script without printing or sharing the returned secret unnecessarily, then use it with Ansible Vault:

```bash
ansible-vault view secret-2.yml --vault-password-file ./vault_passwd.sh
ansible-playbook create-user-2.yml --vault-password-file ./vault_passwd.sh
```

The script calls `ssm get-parameter --with-decryption` and returns only `Parameter.Value`. Restrict access to the parameter and do not commit a script containing a literal password.

## Cleanup

When you finish the lab, destroy the EC2 resources:

```bash
cd terraform-files
terraform destroy
```

Remove temporary user accounts and local secret files if they are no longer needed.

## Reference solutions

Instructor/reference files supplied for the exercises are kept separately in `solution/`. They are not required to complete the hands-on tasks. See [solution/README.md](./solution/README.md). Secret examples are encrypted or sanitized; the Vault password is intentionally not included.

## Security notes

- Never commit private keys, AWS access keys, plaintext passwords, Vault password files, or Terraform state.
- Keep SSH ingress limited to your trusted public IP CIDR.
- Enable HTTP ingress only when the exercise requires it.
- Use least-privilege IAM policies for EC2 discovery and Systems Manager Parameter Store.
- Use Ansible Vault for secrets and protect the Vault password independently.
- The example playbooks and Terraform configuration are educational templates; review values and costs before applying them.

## References

- [Ansible facts](https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_vars_facts.html)
- [Ansible Vault](https://docs.ansible.com/ansible/latest/vault_guide/index.html)
- [AWS EC2 dynamic inventory plugin](https://docs.ansible.com/ansible/latest/collections/amazon/aws/aws_ec2_inventory.html)
- [Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
