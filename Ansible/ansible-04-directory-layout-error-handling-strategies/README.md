# Ansible 04 — Directory Layout, Templates, Error Handling and Strategies

This lab builds a three-node Ubuntu 24.04 environment with Terraform, configures MySQL and a Flask Phonebook application, then introduces Ansible's directory conventions, task includes, error handling and execution strategies.

## Learning outcomes
- Organize Ansible variables by group and host.
- Separate reusable task lists and render Jinja2 templates.
- Deploy a Flask application backed by MySQL.
- Explain `any_errors_fatal`, `ignore_errors`, `linear`, `free` and `serial`.

## Repository layout
```text
ansible-04-directory-layout-error-handling-strategies/
├── phonebook/
│   ├── templates/ (index.html, add-update.html, delete.html)
│   ├── init.sql
│   ├── phonebook-app.j2
│   ├── phonebook-app.py
│   └── requirements.txt
├── terraform-files/ (ansible.cfg, main.tf, myvars.auto.tfvars, variable.tf)
├── README-with-template-module.md
└── README.md
```

## Prerequisites
- AWS CLI credentials via an IAM role/profile; never hardcode access keys.
- An existing EC2 key pair and private key at `~/.ssh/<key-name>.pem`.
- Terraform 1.5+ and a trusted public IPv4 CIDR for SSH (your IP with `/32`).

## 1. Provision the lab
Set `mykey`, `region`, instance types, tags and `ssh_allowed_cidr` in `terraform-files/myvars.auto.tfvars`, then:

```bash
cd terraform-files
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

The first three Ubuntu nodes are controller, database and web server. The optional fourth Amazon Linux 2023 node is for Part 6. Terraform outputs the controller public IP.

> **Security note:** SSH is restricted to your trusted CIDR. MySQL/3306 is allowed only from the web-server security group. HTTP/80 is public for the disposable demo; restrict it if public access is unnecessary. The lab copies the SSH private key to the controller for Ansible connectivity. This is convenient for a short-lived lab but places key material on the instance and in Terraform's provisioner/state context. Prefer SSM or a dedicated short-lived key in production.

## 2. Prepare Ansible
Connect to the controller, inspect the generated inventory and test connectivity:

```bash
ansible --version
cat ~/inventory.ini
ansible all -m ansible.builtin.ping -o
```

Copy this lesson's `phonebook/` folder to `~/ansible-lesson/phonebook/` on the controller. Run playbooks from `~/ansible-lesson`.

## 3. Directory layout and variable loading
Ansible automatically loads variable files when their names match inventory groups/hosts:

- `group_vars/servers.yml`: variables shared by the `servers` group.
- `host_vars/db_server.yml`, `host_vars/web_server.yml`: host-specific values.
- `tasks/db_tasks.yml`, `tasks/web_tasks.yml`: reusable task lists.
- `playbook.yml`: orchestration entry point.

Keep secrets in an Ansible Vault-encrypted vars file. Never commit plaintext passwords.

## 4. Deploy the application
Follow [README-with-template-module.md](./README-with-template-module.md) to install MySQL, create the application database/user, import `phonebook/init.sql`, render `phonebook-app.j2`, copy templates, install dependencies in a virtual environment and run Flask. The app reads DB configuration from environment variables; inject credentials securely at deployment time. Do not expose MySQL to the public internet.

## 5. Error handling and execution strategies
Add an Amazon Linux 2023 node to `servers` and intentionally run an Ubuntu/Debian `apt` task against it to observe failure.

- `ignore_errors: true`: continue past a failed task on that host; the task is still reported as failed.
- `any_errors_fatal: true`: stop the play across hosts after a fatal task error.
- `linear` (default): each batch advances task-by-task in lockstep.
- `free`: each host proceeds independently without waiting for peers at every task.
- `serial: 2`: process hosts in batches of two; it is a rollout batch size, not a task concurrency setting.

Test options independently with the Ansible version in your lab.

## 6. Validate and clean up
```bash
ansible-inventory --graph
ansible-playbook --syntax-check playbook.yml
ansible-playbook --check playbook.yml
cd terraform-files
terraform destroy
```

Never commit `.pem` files, passwords, AWS credentials, Terraform state or real local variable files.
