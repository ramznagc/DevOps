# Ansible 05 — Using Ansible Roles

This hands-on lesson introduces reusable Ansible roles, role discovery, and installing roles from Ansible Galaxy.

## Learning outcomes

- Explain what an Ansible role is and how its standard directory structure works.
- Create, inspect, configure, and use a local role.
- Search for and install roles from Ansible Galaxy.
- Distinguish standalone roles from Ansible collections.
- Install a set of pinned roles from a requirements file.

## Repository layout

```text
ansible-05-using-roles/
├── terraform-files/
│   ├── ansible.cfg
│   ├── main.tf
│   ├── myvars.auto.tfvars
│   └── variables.tf
└── README.md
```

## Part 1 — Provision the lab and install Ansible

The Terraform configuration provisions three EC2 instances:

1. **Control node** — Amazon Linux 2023; runs Ansible.
2. **web_server_1** — Red Hat Enterprise Linux 9.
3. **web_server_2** — Ubuntu 22.04.

The security group allows SSH from the CIDR you configure and HTTP for the web-server exercise. Review the rules and restrict HTTP to your needs before applying.

### Configure Terraform

Edit `terraform-files/myvars.auto.tfvars`:

- `myami`: AMI IDs in this order: Amazon Linux 2023, RHEL 9, Ubuntu 22.04. AMI IDs are region-specific; verify that each ID exists in your selected region and matches the intended OS.
- `mykey`: existing EC2 key-pair name.
- `region`: AWS region.
- `ssh_allowed_cidr`: your trusted public IP in CIDR notation, usually `x.x.x.x/32`.

The sample values are placeholders. Do not commit private keys, AWS credentials, or Terraform state.

Run:

```bash
cd terraform-files
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Connect to the control node using the public IP shown by Terraform:

```bash
ssh -i ~/.ssh/<key-name>.pem ec2-user@<CONTROL-NODE-PUBLIC-IP>
```

Ansible is installed on the control node by the Terraform provisioner. Verify:

```bash
ansible --version
```

The lab provisioner copies the SSH private key to the control node so Ansible can connect to the private managed-node addresses. This is a convenience for a temporary lab, not a production pattern: private-key material can persist on the instance and in Terraform state/provisioner context. Use a short-lived lab key, protect its permissions, and destroy the lab after practice. For production, prefer Systems Manager or a managed secret/key distribution approach.

### Prepare the working directory and inventory

```bash
mkdir -p ~/working-with-roles
cd ~/working-with-roles
```

The inventory is generated at `~/inventory.txt` by Terraform. Copy it into the working directory if you want to use the lesson's relative path:

```bash
cp ~/inventory.txt ./inventory.txt
```

The inventory has a `servers` group containing `web_server_1` (RHEL) and `web_server_2` (Ubuntu). Each host uses its own SSH username and the private key copied to the controller.

Create `ansible.cfg` in the working directory:

```ini
[defaults]
host_key_checking = False
inventory = inventory.txt
interpreter_python = auto_silent
roles_path = /home/ec2-user/ansible/roles/
```

Create and run a connectivity playbook:

```yaml
---
- name: Ping all managed servers
  hosts: all
  tasks:
    - name: Check Ansible connectivity
      ansible.builtin.ping:
```

Save it as `ping-playbook.yml`, then run:

```bash
ansible-playbook ping-playbook.yml
```

Both managed hosts should return `pong`. If a host is unreachable, verify its private IP, SSH username, key permissions, security-group rules, and network path from the controller.

## Part 2 — Create and use a local role

Create the roles directory and initialize an Apache role:

```bash
mkdir -p ~/ansible/roles
ansible-galaxy role init apache --init-path ~/ansible/roles
```

Inspect the generated structure:

```bash
cd ~/ansible/roles/apache
find . -maxdepth 2 -type f | sort
```

A role separates automation into conventional directories such as `tasks/`, `handlers/`, `templates/`, `files/`, `defaults/`, `vars/`, and `meta/`. Ansible loads the role's main task file, `tasks/main.yml`, when the role is applied.

Replace `tasks/main.yml` with the following tasks for the RHEL 9 managed node:

```yaml
---
- name: Install Apache on Red Hat family
  ansible.builtin.dnf:
    name: httpd
    state: present

- name: Publish a simple index page
  ansible.builtin.copy:
    content: "<h1>Hello from an Ansible role!</h1>\\n"
    dest: /var/www/html/index.html
    owner: root
    group: root
    mode: "0644"

- name: Enable and start Apache
  ansible.builtin.service:
    name: httpd
    state: started
    enabled: true
```

Create `role1.yml` in `~/working-with-roles`:

```yaml
---
- name: Install and start Apache using a role
  hosts: web_server_1
  become: true
  roles:
    - apache
```

Run it:

```bash
ansible-playbook role1.yml
```

Visit `http://<WEB_SERVER_1-PUBLIC-IP>/` to verify the page. The security group must allow HTTP from your client. The role above is intentionally for the RHEL host; the Ubuntu host uses a different package/service name and needs OS-aware tasks.

## Part 3 — Use roles from Ansible Galaxy

Ansible Galaxy is a community index for reusable Ansible content. Search for Nginx roles:

```bash
ansible-galaxy search nginx
ansible-galaxy search nginx --platform Amazon
ansible-galaxy search nginx --platform Amazon | grep geerlingguy
```

Review a role's supported platforms, documentation, release history, maintenance activity, and dependencies before installing it. Download counts or stars alone are not a security or quality guarantee.

Install the example role:

```bash
ansible-galaxy role install geerlingguy.nginx
ansible-galaxy role list
```

If the role is installed into the configured `roles_path`, it can be used in a play:

```yaml
---
- name: Configure Nginx with a Galaxy role
  hosts: web_server_2
  become: true
  roles:
    - geerlingguy.nginx
```

Run:

```bash
ansible-playbook playbook-nginx.yml
```

### Roles and collections

- **Role:** a reusable, convention-based set of tasks, handlers, templates, files, variables, and metadata. A role is commonly installed and referenced by its role name.
- **Collection:** a distribution format that can bundle multiple roles, modules, plugins, playbooks, and documentation under a namespace and collection name. Collections are installed with `ansible-galaxy collection install` and their plugins are generally referenced with fully qualified collection names.

A role can be distributed inside a collection; the terms are related but not interchangeable.

## Optional — Install multiple roles from a requirements file

A role requirements file makes dependencies repeatable and allows versions to be pinned. Create `role_requirements.yml`:

```yaml
---
- name: docker
  src: https://github.com/geerlingguy/ansible-role-docker
  version: 7.4.3

- name: ansible-role-ntp
  src: https://github.com/geerlingguy/ansible-role-ntp
  version: 2.5.0

- name: ansible-prometheus-node-exporter
  src: https://github.com/UnderGreen/ansible-prometheus-node-exporter
  version: v1.5.1
```

Install and inspect:

```bash
ansible-galaxy role install -r role_requirements.yml
ansible-galaxy role list
```

Initialize a local `common` role:

```bash
ansible-galaxy role init common --init-path ~/ansible/roles
```

A play can combine roles and pass role variables:

```yaml
---
- name: Prepare a reusable instance image
  hosts: instance_image
  become: true
  roles:
    - common
    - role: ansible-role-ntp
      ntp_timezone: UTC
    - docker
    - ansible-prometheus-node-exporter
```

Add the `instance_image` host to your inventory with its private IP, SSH user, and key path. Review each role's README and supported operating systems before running it. The optional source lesson's `common` example uses Debian/Ubuntu package tasks; it must be adapted if the target is RHEL/Amazon Linux.

### Optional Slack notification

The original exercise also demonstrates a Slack deployment notification using `community.general.slack`. Install the collection first and store the Slack token in Ansible Vault or a secret manager—never in a committed playbook:

```bash
ansible-galaxy collection install community.general
```

Use a task delegated to localhost and `run_once: true` after the deployment roles. Keep the token in an encrypted variable and use `no_log: true` on tasks that could expose it.

## Cleanup

When finished, destroy the EC2 resources:

```bash
cd terraform-files
terraform destroy
```

Keep private SSH keys, access tokens, passwords, AWS credentials, and Terraform state out of version control.
