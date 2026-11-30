# Ansible 02 — Playbooks, Tasks, Loops and Conditionals

Build on the inventory and SSH setup from Ansible 01. In this lesson, move from one-off ad-hoc commands to reusable YAML playbooks that configure multiple Linux hosts consistently.

## Learning objectives

- Understand playbooks, plays, tasks, modules, and YAML structure
- Run playbooks and interpret recap output
- Check connectivity with the Ansible ping module
- Copy files and create files using managed modules
- Install, start, enable, and remove Apache on Amazon Linux and Ubuntu
- Use loops to manage multiple packages and users
- Use facts and conditionals to apply OS-specific tasks
- Explain idempotency and use privilege escalation safely

## Lab architecture

Use the four EC2 instances from Lesson 01:

| Inventory group | Hosts | Operating system | SSH user |
|---|---|---|---|
| `webservers` | `node1`, `node2` | Amazon Linux 2023 | `ec2-user` |
| `ubuntuservers` | `node3` | Ubuntu 24.04 | `ubuntu` |
| Control node | Ansible controller | Amazon Linux 2023 | `ec2-user` |

The control node runs Ansible and connects to managed nodes over SSH. Use private IP addresses when all instances are in the same VPC.

## Repository layout

```text
ansible-02-playbooks-and-tasks/
├── README.md
├── ansible.cfg
├── inventory.ini
├── playbooks/
│   ├── playbook1-connectivity.yml
│   ├── playbook2-copy-files.yml
│   ├── playbook3-install-apache.yml
│   ├── playbook4-remove-apache.yml
│   ├── playbook5-install-apache-wget.yml
│   ├── playbook6-remove-apache-wget.yml
│   └── playbook7-users-loops-conditionals.yml
└── terraform-files/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── terraform.tfvars.example
```

## Prerequisites and setup

1. Complete Ansible 01, or provision the four EC2 instances using the Terraform files in this lesson.

To provision the lab with Terraform, first copy the example variables file and edit it:

```bash
cd terraform-files
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set your existing EC2 key pair and trusted public IP/CIDR.
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

After applying, use the Terraform outputs to populate `inventory.ini`. Use the instances' private IP addresses for managed hosts when they share a VPC. Copy your SSH private key to the control node using a secure method; Terraform intentionally does not transfer private keys or install software through provisioners.

When the lab is finished, destroy the resources:

```bash
terraform destroy
```

2. Install Ansible on the Amazon Linux 2023 control node:

```bash
sudo dnf update -y
sudo dnf install -y ansible
ansible --version
```

3. Copy `ansible.cfg` and `inventory.ini` to your working directory. Replace the sample addresses and key path. Keep host-key verification enabled and verify fingerprints on first connection.
4. Make sure the control node can reach TCP/22 on each managed node. Allow TCP/80 from your test client only when testing the Apache page.
5. Check inventory and SSH connectivity:

```bash
ansible-inventory --graph
ansible all --list-hosts
ansible all -m ansible.builtin.ping -o
```

The included inventory is a template; replace placeholders before running. The private key must exist on the control node at the path specified in inventory. Never commit private keys.

## Playbook fundamentals

A playbook is a YAML document containing one or more plays. Each play selects hosts and runs an ordered list of tasks. Tasks call modules to enforce a desired state.

```yaml
---
- name: Example play
  hosts: webservers
  become: true
  tasks:
    - name: Ensure a package is installed
      ansible.builtin.dnf:
        name: nginx
        state: present
```

- `hosts` selects inventory hosts or groups.
- `become: true` requests privilege escalation for tasks that need elevated permissions.
- `tasks` defines the ordered operations.
- Fully qualified module names such as `ansible.builtin.copy` are preferred.

Run a playbook from the lesson directory:

```bash
ansible-playbook playbooks/playbook1-connectivity.yml
```

Useful command-line options:

| Option | Description |
|---|---|
| `-i` | Use a specific inventory file |
| `-m` | Select an ad-hoc module |
| `-a` | Supply module arguments |
| `-o` | Print ad-hoc output on one line |
| `-b` | Enable become / privilege escalation |
| `--become-user` | Select the target user for become |
| `--list-hosts` | List hosts matched by a playbook without running tasks |
| `--check` | Check mode; preview supported changes |
| `--diff` | Show file differences for supported modules |
| `-v` | Increase output verbosity |

## Exercise 1 — Test connectivity

```bash
ansible-playbook playbooks/playbook1-connectivity.yml
```

Alternative ad-hoc check:

```bash
ansible all -m ansible.builtin.ping -o
```

The Ansible ping module uses SSH and checks that Ansible can execute on the remote host. It is not an ICMP ping.

## Exercise 2 — Copy files and create content

Create the source file on the control node:

```bash
printf '%s\n' 'Hello Ansible learners' > playbooks/testfile1
ansible-playbook playbooks/playbook2-copy-files.yml
```

The playbook copies the file to both Linux distributions, creates a second file using inline content, and demonstrates a shell redirection task. The `copy` module is preferred for file content because it is idempotent; use `shell` only when shell functionality is actually required.

Verify:

```bash
ansible node1 -m ansible.builtin.command -a 'cat /home/ec2-user/testfile1'
ansible node3 -m ansible.builtin.command -a 'cat /home/ubuntu/testfile1'
```

## Exercise 3 — Install Apache

```bash
ansible-playbook -b playbooks/playbook3-install-apache.yml
```

Amazon Linux uses the `dnf` module and package name `httpd`; Ubuntu uses `apt` and package name `apache2`. The playbook also ensures each service is started and enabled at boot.

Run it a second time:

```bash
ansible-playbook -b playbooks/playbook3-install-apache.yml
```

Compare the `changed` counts. When the target state is already satisfied, idempotent tasks should normally report `ok` rather than changing the host again.

## Exercise 4 — Remove Apache

```bash
ansible-playbook -b playbooks/playbook4-remove-apache.yml
```

The playbook removes the distribution-specific package. Package removal and autoremove behavior differ by package manager; review the task options before using purge or autoremove on systems with other workloads.

## Exercise 5 — Install Apache and wget with loops

```bash
ansible-playbook -b playbooks/playbook5-install-apache-wget.yml
```

The playbook installs Apache and wget on the appropriate groups, writes a simple index page, and ensures the web service is running and enabled.

Test the page using the managed host address only if the security group permits HTTP from your client. For production, prefer a load balancer or reverse proxy rather than exposing each instance.

## Exercise 6 — Remove Apache and wget

```bash
ansible-playbook -b playbooks/playbook6-remove-apache-wget.yml
```

This exercise demonstrates a loop over package names. Verify the packages and service state after the run.

## Exercise 7 — Create users with loops and conditionals

```bash
ansible-playbook -b playbooks/playbook7-users-loops-conditionals.yml
```

The playbook gathers facts and selects a user list based on `ansible_os_family`:

- RedHat-family hosts receive the RedHat example users.
- Debian-family hosts receive the Debian example users.
- SUSE-family hosts receive the SUSE example users.

The lesson's EC2 topology includes RedHat-family Amazon Linux and Debian-family Ubuntu; no SUSE host is provisioned. The SUSE branch is included to demonstrate conditional logic and will be skipped unless a SUSE managed host is added.

Verify the created accounts:

```bash
ansible all -b -m ansible.builtin.command -a 'getent passwd recep'
ansible all -b -m ansible.builtin.command -a 'getent passwd tomy'
```

`/etc/passwd` contains account metadata and is generally readable by users. `/etc/shadow` contains password hashes and protected account data; access is restricted. Avoid dumping or sharing its contents.

## Idempotency: an important distinction

- Declarative modules such as `dnf`, `apt`, `package`, `copy`, `user`, and `service` are designed to converge toward a requested state and are generally idempotent.
- A raw `shell` command is not automatically idempotent. Re-running commands that append data, create resources, or change state may produce additional changes.
- Prefer a dedicated Ansible module over shell commands whenever one exists.

## Troubleshooting

- **UNREACHABLE:** Check inventory addresses, SSH route, security groups, username, and private-key permissions.
- **Permission denied:** Use `become: true` or `-b` for package and system-level changes.
- **YAML parsing error:** Check indentation; YAML uses spaces, not tabs.
- **Wrong package name:** Use `httpd` on Amazon Linux and `apache2` on Ubuntu.
- **Apache is installed but page is unavailable:** Check service status, host firewall, AWS security group, and the address used by the browser.
- **A conditional task is skipped:** Inspect facts with `ansible <host> -m ansible.builtin.setup -a 'filter=ansible_os_family'`.

## Cleanup

Remove packages and demo users if they are no longer needed:

```bash
ansible-playbook -b playbooks/playbook6-remove-apache-wget.yml
ansible all -b -m ansible.builtin.user -a 'name=recep state=absent'
ansible all -b -m ansible.builtin.user -a 'name=tomy state=absent'
```

If you created infrastructure with Terraform, run `terraform destroy` from `terraform-files/` and confirm the EC2 instances and security group have been deleted.

## Security and cost notes

- The Terraform example restricts SSH ingress to a configurable trusted CIDR; do not use `0.0.0.0/0` for SSH.
- HTTP ingress is configurable and defaults to no public CIDRs; open it only for the temporary web-server demonstration.
- Private keys and Terraform state files must remain out of Git.
- EC2 instances incur charges while running. Destroy lab resources when finished.
- These files are educational examples. Review region, AMI availability, instance quotas, and AWS costs before applying.
