# Hands-on Ansible 04 — Templates, Directory Layout, Error Handling and Strategies

This guide follows the six parts of the original lesson while keeping application assets and Terraform files in the requested folder structure.

## Learning outcomes
- Create an Ansible directory layout.
- Use group and host variables.
- Split task lists with `ansible.builtin.include_tasks`.
- Render a Jinja2 template.
- Understand failures and execution strategies.

## Part 1 — Build infrastructure
Provision three Ubuntu 24.04 EC2 instances: controller, `db_server`, and `web_server`. Allow SSH only from your trusted IP; allow MySQL/3306 only from the web-server security group; expose HTTP/80 only as required for the demo. Follow the Terraform instructions in [the main lesson README](./README.md#1-provision-the-lab).

## Part 2 — Install and inspect Ansible
Connect to the controller and run:

```bash
ansible --version
cat ~/inventory.ini
ansible all -m ansible.builtin.ping -o
```

## Part 3 — Prepare app files
Copy this lesson's `phonebook/` directory to `~/ansible-lesson/phonebook/` on the controller. Run commands from `~/ansible-lesson`. The Jinja template obtains the DB host from gathered facts; the plain Python file is a reference without a real endpoint or password.

## Part 4 — Configure MySQL and deploy Flask
For `db_server`, use `become: true` and:
1. Set the hostname with `ansible.builtin.hostname`.
2. Install MySQL and its Python driver.
3. Start and enable MySQL.
4. Create the database and an app user limited to that database.
5. Copy `phonebook/init.sql` and import it only when the table is absent.
6. Bind MySQL to the required private interface. Scope port 3306 to the web-server security group.

Use `community.mysql` modules and install the collection/driver prerequisites. Keep credentials in an Ansible Vault-encrypted vars file, not in Git.

For `web_server`, install Python, create a virtual environment, render `phonebook/phonebook-app.j2` with `ansible.builtin.template`, and copy `requirements.txt` plus `templates/` with `ansible.builtin.copy`. A systemd service is preferred over an unmanaged `nohup` process.

The app reads `PHONEBOOK_DB_HOST`, `PHONEBOOK_DB_USER`, `PHONEBOOK_DB_PASSWORD`, `PHONEBOOK_DB_NAME` and `PHONEBOOK_DB_PORT` from its environment.

## Part 5 — Separate variables and tasks
Create this layout on the controller:

```text
ansible-lesson/
├── group_vars/servers.yml
├── host_vars/db_server.yml
├── host_vars/web_server.yml
├── tasks/db_tasks.yml
├── tasks/web_tasks.yml
└── playbook.yml
```

Example non-secret variables:

```yaml
# group_vars/servers.yml
db_name: phonebook_db
db_table: phonebook
db_user: phonebook_app
```

```yaml
# host_vars/db_server.yml
hostname: cw_db_server
```

```yaml
# host_vars/web_server.yml
hostname: cw_web_server
```

Encrypt a separate vars file containing the DB password with `ansible-vault encrypt`, then load it using `vars_files` or group variable conventions.

Example orchestration using task includes:

```yaml
---
- name: Configure database
  hosts: db_server
  become: true
  tasks:
    - name: Load database tasks
      ansible.builtin.include_tasks: tasks/db_tasks.yml

- name: Configure web application
  hosts: web_server
  become: true
  tasks:
    - name: Load web tasks
      ansible.builtin.include_tasks: tasks/web_tasks.yml
```

Validate before applying:

```bash
ansible-playbook --syntax-check playbook.yml
ansible-playbook --check playbook.yml
ansible-playbook playbook.yml --ask-vault-pass
```

## Part 6 — Error handling and strategies
Add the optional Amazon Linux 2023 node to the `servers` group. An `ansible.builtin.apt` task should fail on Amazon Linux because it uses DNF rather than APT.

```yaml
- name: Demonstrate package-manager failure
  hosts: servers
  tasks:
    - name: Install Git with the Debian-family package manager
      become: true
      ansible.builtin.apt:
        name: git
        state: present
      # ignore_errors: true
```

Experiment with these play-level options one at a time:

```yaml
- name: Demonstrate execution strategies
  hosts: servers
  # any_errors_fatal: true
  # strategy: free
  # serial: 2
  tasks:
    - name: First task
      ansible.builtin.debug:
        msg: "task 1"
    - name: Second task
      ansible.builtin.debug:
        msg: "task 2"
```

- `any_errors_fatal`: stop the play on all hosts after a fatal task failure.
- `ignore_errors`: continue after a task failure on the affected host.
- `linear`: default; hosts advance task-by-task in lockstep within a batch.
- `free`: hosts advance independently and do not wait for peers at each task.
- `serial`: process hosts in batches; `serial: 2` means two hosts per batch.

## Cleanup
```bash
cd terraform-files
terraform destroy
```

Keep private keys, credentials, Terraform state and real variable files out of version control.
