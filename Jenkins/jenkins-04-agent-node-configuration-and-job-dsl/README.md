# Jenkins 04 — Agent Node Configuration and Job DSL

## Overview

This hands-on lesson introduces Jenkins agent nodes and Job DSL.

You will configure a separate Linux machine as a Jenkins agent, connect it to the Jenkins controller, and execute Freestyle and Pipeline jobs on the agent. You will also learn how to generate Jenkins jobs using Job DSL and explore how Docker can be used as a pipeline execution environment.

## Learning Objectives

By the end of this lesson, you will be able to:

- Understand the relationship between Jenkins controllers and agent nodes.
- Prepare a Linux EC2 instance to work as a Jenkins agent.
- Configure SSH connectivity between a controller and an agent.
- Register and configure a permanent Jenkins agent.
- Run Freestyle jobs on a specific agent.
- Run Pipeline jobs on a specific agent using labels.
- Install and use the Jenkins Job DSL plugin.
- Create a Seed Job to generate Jenkins jobs from DSL scripts.
- Understand how Docker can be used in Jenkins pipelines.

## Prerequisites

Before starting this lesson, make sure you have:

- A running Jenkins controller.
- An AWS account and access to EC2.
- Basic Linux command-line knowledge.
- Basic SSH and Git knowledge.
- Familiarity with Jenkins Freestyle and Pipeline jobs.
- Basic understanding of Docker.

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Agent Node Configuration |
| 2 | Running a Freestyle Project on an Agent |
| 3 | Running a Pipeline Project on an Agent |
| 4 | Creating Jenkins Jobs with Job DSL |
| Optional | Using Docker with a Jenkins Pipeline |

---

## Part 1 — Agent Node Configuration

In this exercise, you will prepare an Amazon Linux 2023 EC2 instance and connect it to your Jenkins controller as an agent node.

### 1. Launch an EC2 Instance

Launch a new EC2 instance using the **Amazon Linux 2023 AMI**.

Configure its security group to allow SSH access on port 22. Restrict SSH access to trusted sources.

Connect to the instance:

```bash
ssh -i <your-key-pair.pem> ec2-user@<AGENT-PUBLIC-DNS>
```

### 2. Install Java

Update the system:

```bash
sudo dnf update -y
```

Install Java 21:

```bash
sudo dnf install java-21-amazon-corretto-devel -y
```

Verify the installation:

```bash
java -version
```

### 3. Install Git

Install Git:

```bash
sudo dnf install git -y
```

Verify the installation:

```bash
git --version
```

### 4. Install the Command Agent Launcher Plugin

On the Jenkins controller:

1. Open **Manage Jenkins**.
2. Select **Plugins**.
3. Search for `Command Agent Launcher Plugin`.
4. Install the plugin using the available installation option.

### 5. Configure SSH Connectivity

The lab establishes SSH connectivity between the Jenkins controller and the agent.

On the Jenkins controller, switch to the Jenkins service account:

```bash
sudo su - jenkins -s /bin/bash
```

Generate an SSH key pair:

```bash
ssh-keygen
```

Follow the prompts to create the key pair.

Navigate to the SSH directory:

```bash
cd ~/.ssh
ls
```

Display the public key:

```bash
cat id_rsa.pub
```

Copy the public key.

On the agent node, add the controller's public key to the authorized keys file of the account that will be used for the connection.

For the original lab configuration, the target account is root:

```bash
sudo mkdir -p /root/.ssh
sudo vi /root/.ssh/authorized_keys
```

Paste the public key and save the file.

**Security note:** The original lab uses root SSH access. This is suitable only as a demonstration of the connection workflow, not as a production recommendation. Prefer a dedicated, unprivileged agent account with restricted permissions. Keep the private key on the controller and protect it using appropriate Jenkins credentials.

### 6. Test the SSH Connection

Obtain the agent node's private IP address.

From the Jenkins controller, test the SSH connection using the account configured on the agent:

```bash
ssh <AGENT-USER>@<AGENT-PRIVATE-IP>
```

After confirming the connection, exit the SSH session:

```bash
exit
```

### 7. Prepare the Jenkins Agent File

In the original lab, the agent JAR is downloaded from the Jenkins controller.

On the agent node, create a directory for the agent file:

```bash
sudo mkdir -p /root/bin
cd /root/bin
```

Download the agent JAR from the controller:

```bash
sudo wget http://<JENKINS-CONTROLLER-ADDRESS>:8080/jnlpJars/agent.jar
```

Use a trusted controller address and secure transport where available. Protect the downloaded file and its execution permissions.

### 8. Register the Agent in Jenkins

Open the Jenkins dashboard.

Navigate to:

**Manage Jenkins → Nodes**

Select **New Node** and configure the following:

| Setting | Value |
|---|---|
| Node Name | `AgentNode-1` |
| Node Type | Permanent Agent |
| Description | This is a Linux agent node for Jenkins |
| Number of Executors | `2` |
| Remote Root Directory | `/usr/jenkins` |
| Labels | `Linux` |
| Launch Method | Launch agent via execution of command on the controller |
| Availability | Keep this agent online as much as possible |

For the lab's command-launch configuration, use a command similar to:

```bash
ssh -i /var/lib/jenkins/.ssh/<PRIVATE-KEY-FILE> \
-o StrictHostKeyChecking=yes \
<AGENT-USER>@<AGENT-PRIVATE-IP> \
java -jar -Djava.io.tmpdir=/mnt /root/bin/agent.jar
```

Make sure the SSH key path, target user, IP address, Java path, and agent JAR location match your environment.

Do not disable SSH host-key verification in a real environment. Verify and maintain the agent's host key in the controller's known hosts configuration.

Click **Save**.

### 9. Verify the Agent Connection

Return to the Jenkins dashboard.

Check the node list and verify that `AgentNode-1` is online.

If the agent fails to launch:

- Review the agent console output.
- Check SSH connectivity and authentication.
- Verify Java installation and the agent JAR path.
- Confirm that the remote root directory exists and is writable.
- Review any Jenkins Script Approval requirements if the configuration requests approval.

---

## Part 2 — Running a Freestyle Project on an Agent

In this exercise, you will create a Freestyle job and assign it to the Linux agent.

### 1. Create a New Job

Open the Jenkins dashboard and select **New Item**.

Configure the job:

| Setting | Value |
|---|---|
| Item Name | `agent-job` |
| Project Type | Freestyle project |
| Description | My first simple Freestyle job on an agent node |

### 2. Restrict the Job to the Agent

Under the **General** section:

1. Select **Restrict where this project can be run**.
2. Enter the following label expression:

```text
Linux
```

This label directs Jenkins to schedule the job on an available node matching the `Linux` label.

### 3. Add a Build Step

Under **Build Steps**, select **Execute shell**.

Enter:

```bash
echo "Hello World, This is a job for agent node"
```

Click **Apply** and **Save**.

### 4. Execute the Job

Open the `agent-job` project.

Click **Build Now**.

Review:

- The Build Queue.
- The Build History.
- The Console Output.
- The node on which the job was executed.

Confirm that the job runs on the agent rather than the controller.

---

## Part 3 — Running a Pipeline Project on an Agent

In this exercise, you will create a Jenkins Pipeline and assign it to the Linux agent using a label.

### 1. Create a Pipeline Job

Select **New Item** from the Jenkins dashboard.

Enter:

```text
simple-pipeline-on-agent-node
```

Select **Pipeline** and click **OK**.

Set the description:

`My first simple pipeline on agent node`

### 2. Configure the Pipeline Script

Under the **Pipeline** section, enter:

```groovy
pipeline {
    agent {
        label 'Linux'
    }

    stages {
        stage('build') {
            steps {
                echo "Online Digital Academy"
                sh 'echo second step'
                sh 'echo another step'
                sh 'sleep 30'

                sh '''
                    echo 'working on'
                    echo 'agent node'
                '''
            }
        }
    }
}
```

Click **Apply** and **Save**.

### 3. Execute the Pipeline

Open the `simple-pipeline-on-agent-node` project.

Click **Build Now**.

Review the build results and Console Output.

Pay attention to:

- The `agent` directive.
- The `label` expression.
- The `stages` and `steps` blocks.
- The commands executed on the agent.

Verify that the Pipeline runs on the Linux agent.

---

## Part 4 — Creating Jenkins Jobs with Job DSL

Jenkins Job DSL allows you to define Jenkins jobs as code instead of creating every job manually through the Jenkins interface.

In this exercise, you will install the Job DSL plugin and create a Seed Job that generates another Jenkins job from a Groovy DSL script.

### 1. Install the Job DSL Plugin

On the Jenkins controller:

1. Open **Manage Jenkins**.
2. Select **Plugins**.
3. Search for `Job DSL`.
4. Install the plugin.

### 2. Create a Seed Job

Go to the Jenkins dashboard and select **New Item**.

Configure the job:

| Setting | Value |
|---|---|
| Item Name | `Maven-Seed-Job` |
| Project Type | Freestyle project |

Click **OK**.

### 3. Configure Source Code Management

Under **Source