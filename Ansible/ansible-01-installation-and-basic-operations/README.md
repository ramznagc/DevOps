# Ansible 01 — Installation and Ad-hoc Operations

A practical introduction to Ansible: install the control node, define an inventory, connect to Linux hosts over SSH, and automate common administration tasks with ad-hoc commands.

## Learning objectives

By the end of this lab, you will be able to:

- Explain Ansible's agentless architecture and control/managed-node model
- Install Ansible on an Amazon Linux 2023 control node
- Build and validate an INI inventory with host aliases and groups
- Configure SSH connectivity and understand privilege escalation
- Use `ansible`, `ansible-inventory`, `ansible-config`, and `ansible-doc`
- Run ad-hoc commands with built-in modules
- Copy files, execute shell commands, and manage packages
- Understand idempotency and differences between Amazon Linux and Ubuntu

## Lab architecture

Provision four EC2 instances in the same reachable network:

| Instance | OS | Purpose | Inbound access |
|---|---|---|---|
| control_node | Amazon Linux 2023 | Runs Ansible | SSH (22) from your IP |
| node_1 | Amazon Linux 2023 | Managed host | SSH (22) from control node; HTTP (80) for Nginx demo |
| node_2 | Amazon Linux 2023 | Managed host | SSH (22) from control node; HTTP (80) for Nginx demo |
| node_3 | Ubuntu 22.04 | Managed host | SSH (22) from control node; HTTP (80) for Nginx demo |

> **Security:** The Terraform security group defaults SSH ingress to `127.0.0.1/32` (effectively closed). Set `ssh_allowed_cidr` to your public IP in CIDR notation before applying. For a safer real deployment, use private subnets, a VPN/bastion or AWS Systems Manager, and restrict node SSH ingress to the control node security group. Do not expose SSH to `0.0.0.0/0`.

## Repository layout

```text
ansible-01-installation-and-basic-operations/
├── README.md
├── ansible.cfg
├── inventory.ini
└── terraform-files/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
```

## Part 1 — Provision the lab infrastructure

Prerequisites: AWS account credentials configured through an AWS profile or environment, Terraform, an EC2 key pair, and permission to create EC2 instances and security groups.

From the `terraform-files/` directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -var="key_name=YOUR_EC2_KEY_PAIR" -var="ssh_allowed_cidr=YOUR_PUBLIC_IP/32"
terraform apply -var="key_name=YOUR_EC2_KEY_PAIR" -var="ssh_allowed_cidr=YOUR_PUBLIC_IP/32"
```

The AMIs are discovered dynamically for the selected AWS region. Terraform outputs the public and private IP addresses. Copy the private IPs into `inventory.ini` when instances share a VPC and the control node can reach them; otherwise use reachable public IPs and ensure the security rules are restricted appropriately.

When the lab is complete:

```bash
terraform destroy -var="key_name=YOUR_EC2_KEY_PAIR" -var="ssh_allowed_cidr=YOUR_PUBLIC_IP/32"
```

## Part 2 — Install Ansible on the control node

Connect to `control_node`:

```bash
ssh -i ~/.ssh/YOUR_KEY.pem ec2-user@CONTROL_NODE_PUBLIC_IP
sudo dnf update -y
sudo dnf install -y ansible
ansible --version
```

Review the version output: Ansible Core version, configuration file, module and collection search paths, executable location, Python version, Jinja version, and whether LibYAML is enabled. Exact versions and paths vary by AMI and package release; do not expect the sample output from older systems to match exactly.

## Part 3 — Configure SSH and inventory

Ansible is agentless: the control node connects to managed nodes over SSH and invokes modules remotely. The managed nodes need a supported Python interpreter for most POSIX modules.

For this introductory lab, make the private key available to the control node using a secure method approved for your environment. Avoid committing private keys or copying them to shared locations. Set restrictive permissions:

```bash
chmod 400 ~/.ssh/YOUR_KEY.pem
```

Edit `inventory.ini` and replace the placeholders:

```ini
[webservers]
node1 ansible_host=NODE_1_PRIVATE_IP ansible_user=ec2-user
node2 ansible_host=NODE_2_PRIVATE_IP ansible_user=ec2-user

[ubuntuserver]
node3 ansible_host=NODE_3_PRIVATE_IP ansible_user=ubuntu

[all:vars]
ansible_ssh_private_key_file=~/.ssh/YOUR_KEY.pem
```

- `node1`, `node2`, and `node3` are inventory aliases.
- `ansible_host` is the actual address Ansible connects to.
- `ansible_user` is the remote SSH account.
- `ansible_ssh_private_key_file` selects the SSH identity.
- `[webservers]` and `[ubuntuserver]` are inventory groups.
- `[all:vars]` defines variables shared by every inventory host.

Validate the inventory:

```bash
ansible-inventory -i inventory.ini --graph
ansible-inventory -i inventory.ini --list
ansible all --list-hosts
ansible webservers --list-hosts
```

The included `ansible.cfg` uses the local inventory file and keeps SSH host-key checking enabled. On first connection, verify the host fingerprint before accepting it. Do not disable host-key checking as a routine workaround.

## Part 4 — Verify connectivity

```bash
ansible all -m ansible.builtin.ping
ansible webservers -m ansible.builtin.ping
ansible node1 -m ansible.builtin.ping
ansible 'node1:node2' -m ansible.builtin.ping -o
```

The Ansible `ping` module is **not** an ICMP echo request. It connects over SSH, runs a small remote check (including Python availability), and returns `pong` when successful. Therefore, opening ICMP is not required for this module.

Useful diagnostics:

```bash
ansible-config view
ansible-config dump --only-changed
ansible-doc ansible.builtin.ping
ansible --help
```

Common options:

| Option | Meaning |
|---|---|
| `-i` | Specify an inventory |
| `-m` | Select a module |
| `-a` | Pass module arguments |
| `-o` | One-line output |
| `-b` | Become another user, usually root |
| `--become-user` | Choose the become target user |
| `--list-hosts` | Show matched hosts without running a task |

If Python interpreter discovery warnings appear, inspect the managed node's Python version and configure `ansible_python_interpreter` only when necessary. The `auto_silent` setting can suppress discovery warnings, but it should not be used to hide a missing or unsupported interpreter.

## Part 5 — Run basic ad-hoc commands

### Run a command and inspect uptime

```bash
ansible webservers -a "uptime"
```

The default ad-hoc module is `ansible.builtin.command`. The three load-average values represent the system's average runnable/uninterruptible workload over 1, 5, and 15 minutes. They are **not percentages**; interpretation depends partly on the number of CPU cores.

### Copy a file to managed nodes

On the control node:

```bash
echo "This is a test file." > testfile
ansible webservers -m ansible.builtin.copy -a "src=./testfile dest=/home/ec2-user/testfile"
ansible node1 -m ansible.builtin.command -a "cat /home/ec2-user/testfile"
```

### Execute a shell command

```bash
ansible node1 -m ansible.builtin.shell -a 'echo "Hello from Ansible" > /home/ec2-user/testfile2'
ansible node1 -a "cat /home/ec2-user/testfile2"
```

Use `command` when shell features such as pipes, redirection, or environment expansion are not required. Use `shell` only when those features are needed.

### Install Nginx on Amazon Linux nodes

```bash
ansible webservers -b -m ansible.builtin.dnf -a "name=nginx state=present"
ansible webservers -b -m ansible.builtin.service -a "name=nginx state=started enabled=true"
ansible webservers -a "nginx -v"
```

### Install Nginx on Ubuntu

```bash
ansible node3 -b -m ansible.builtin.apt -a "name=nginx state=present update_cache=true"
ansible node3 -b -m ansible.builtin.service -a "name=nginx state=started enabled=true"
ansible node3 -a "nginx -v"
```

Visit the managed nodes' reachable HTTP addresses if port 80 is allowed from your client. For a production setup, do not expose the nodes directly; place them behind a load balancer.

### Compare package modules and idempotency

```bash
ansible node1 -b -m ansible.builtin.dnf -a "name=nginx state=present"
ansible node2 -b -m ansible.builtin.package -a "name=nginx state=present"
ansible all -b -m ansible.builtin.package -a "name=nginx state=absent"
```

The `dnf` module is package-manager-specific for DNF-based distributions. `apt` is used on Debian/Ubuntu. The generic `package` module chooses the platform's package manager. Ansible modules are designed to be idempotent: repeating a task that already matches the requested state should normally report no change.

## Part 6 — Troubleshooting

- **UNREACHABLE / SSH timeout:** Check route tables, subnet/NACL/security-group rules, SSH username, key pair, and host address.
- **Permission denied (publickey):** Confirm the correct user (`ec2-user` for Amazon Linux, `ubuntu` for Ubuntu), key, and file permissions.
- **Missing Python:** Install Python on the managed host or set `ansible_python_interpreter` to its actual path.
- **Permission denied during package installation:** Use `-b` and ensure the remote user can elevate privileges.
- **Wrong file path:** Amazon Linux commonly uses `/home/ec2-user`; Ubuntu commonly uses `/home/ubuntu`.
- **Nginx page is unreachable:** Confirm service status and port 80 rules from the client.

## Cleanup

Remove Nginx if installed:

```bash
ansible all -b -m ansible.builtin.package -a "name=nginx state=absent"
```

Then destroy the Terraform lab resources from the `terraform-files/` directory. Verify in the AWS console that the EC2 instances and security group have been removed.

## Important notes

- This is an educational lab, not a production-ready network design.
- Never commit private keys, AWS access keys, or local Terraform state files.
- Use least-privilege IAM permissions and restrict SSH ingress.
- Validate all commands against the Ansible and operating-system versions used in your environment.
