# Ansible

Hands-on Ansible learning path, organized by lesson.

## Lessons

### [Ansible 01 — Installation and Basic Ad-hoc Operations](./ansible-01-installation-and-basic-operations/README.md)

Install Ansible on an Amazon Linux 2023 control node, configure an SSH inventory, connect to Amazon Linux and Ubuntu managed nodes, and practice ad-hoc commands for connectivity, file transfer, shell execution, service management, and package operations.

### [Ansible 02 — Playbooks, Tasks, Loops and Conditionals](./ansible-02-playbooks-and-tasks/README.md)

Move from ad-hoc commands to reusable YAML playbooks. Practice connectivity checks, file distribution, Apache and wget package/service management, loops, OS facts, and conditional user creation across Amazon Linux 2023 and Ubuntu 24.04.

### [Ansible 03 — Facts, Variables, Vault and Dynamic Inventory](./ansible-03-facts-vars-vault-dynamic-inventory/README.md)

Gather host facts, work with play-level variables, protect sensitive values using Ansible Vault, and discover EC2 instances with the AWS dynamic inventory plugin. The lesson includes sanitized inventory examples, playbooks, an optional Systems Manager Parameter Store password lookup, and a Terraform EC2 lab.

### [Ansible 04 — Directory Layout, Templates, Error Handling and Strategies](./ansible-04-directory-layout-error-handling-strategies/README.md)

Provision an Ubuntu controller/database/web lab, deploy a Flask Phonebook app with MySQL, organize Ansible variables and task files, render Jinja2 templates, and practice error handling and execution strategies.

### [Ansible 05 — Using Ansible Roles](./ansible-05-using-roles/README.md)

Create and apply a local Apache role, search and install community roles from Ansible Galaxy, compare roles with collections, and manage pinned role dependencies with a requirements file.

## Shared conventions

- Each lesson is self-contained and includes its own README, Ansible configuration, and inventory template.
- Terraform infrastructure files are kept in a folder named `terraform-files/`.
- Replace example IP addresses, EC2 key-pair names, and CIDR values before running the labs.
- Never commit private SSH keys, AWS credentials, Terraform state, or generated local variable files.
- Review AWS security-group rules and estimated costs before provisioning EC2 resources.
