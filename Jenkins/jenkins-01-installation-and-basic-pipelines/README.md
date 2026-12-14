# Jenkins 01 — Installation and Basic Jobs & Pipelines

## Overview

This hands-on lesson introduces Jenkins installation and the fundamentals of creating and running Jenkins jobs and pipelines.

You will install Jenkins on an Amazon Linux 2023 EC2 instance, explore the Jenkins dashboard, install plugins, create Freestyle and Pipeline jobs, and configure a pipeline using a `Jenkinsfile` stored in a GitHub repository.

## Learning Objectives

By the end of this lesson, you will be able to:

- Install and configure Jenkins on an Amazon Linux 2023 EC2 instance.
- Understand the Jenkins dashboard and its main components.
- Install and manage Jenkins plugins.
- Create and organize Jenkins views.
- Create and execute Freestyle jobs.
- Create and execute Pipeline jobs.
- Define a pipeline using a `Jenkinsfile`.
- Integrate Jenkins with a GitHub repository.

## Prerequisites

Make sure you have:

- An AWS account.
- Basic Linux command-line knowledge.
- Basic Git and GitHub knowledge.
- Familiarity with SSH and EC2 instances.
- A GitHub account.

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Installing Jenkins on Amazon Linux 2023 |
| 2 | Exploring the Jenkins Dashboard |
| 3 | Installing Jenkins Plugins |
| 4 | Creating Your First Freestyle Job |
| 5 | Creating a Jenkins View |
| 6 | Creating a Simple Pipeline |
| 7 | Creating a Pipeline with a Jenkinsfile |

---

## Part 1 — Installing Jenkins on Amazon Linux 2023

### 1. Launch an EC2 Instance

- Launch an EC2 instance using the **Amazon Linux 2023 AMI**.
- Configure a security group with the required inbound rules:
  - TCP 22 for SSH access.
  - TCP 8080 for the Jenkins web interface.
- Restrict access to your trusted IP address wherever possible.
- Connect to the instance using SSH.

```bash
ssh -i <your-key-pair.pem> ec2-user@<EC2-PUBLIC-DNS>
```

### 2. Configure the Jenkins Repository

Download the Jenkins repository configuration:

```bash
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
```

Import the Jenkins GPG key:

```bash
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
```

Update the installed packages:

```bash
sudo dnf upgrade -y
```

### 3. Install Java

Install Fontconfig and Amazon Corretto Java 21:

```bash
sudo dnf install fontconfig java-21-amazon-corretto-devel -y
```

Verify the Java installation:

```bash
java -version
```

### 4. Install and Start Jenkins

Install Jenkins:

```bash
sudo dnf install jenkins -y
```

Reload the systemd configuration:

```bash
sudo systemctl daemon-reload
```

Enable Jenkins to start automatically after a reboot:

```bash
sudo systemctl enable jenkins
```

Start Jenkins:

```bash
sudo systemctl start jenkins
```

Check the Jenkins service status:

```bash
sudo systemctl status jenkins
```

### 5. Unlock Jenkins

Retrieve the initial administrator password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Open the following address in your browser:

```text
http://<EC2-PUBLIC-DNS>:8080
```

Complete the initial setup:

1. Enter the initial administrator password.
2. Select **Install suggested plugins**.
3. Create your first administrator user.
4. Configure the Jenkins URL.
5. Finish the installation.

### 6. Install Git

Install Git on the EC2 instance:

```bash
sudo dnf install git -y
```

Verify the installation:

```bash
git --version
```

---

## Part 2 — Exploring the Jenkins Dashboard

After completing the installation, explore the Jenkins dashboard.

Review the following components:

- **Dashboard:** The main Jenkins interface.
- **New Item:** Used to create jobs and pipelines.
- **Build History:** Displays previous build executions.
- **Manage Jenkins:** Provides access to system configuration and administration.
- **Views:** Help organize and display Jenkins jobs.

Become familiar with the main Jenkins terminology and navigation options.

---

## Part 3 — Installing Jenkins Plugins

Jenkins plugins extend its functionality.

Navigate to:

**Manage Jenkins → Plugins**

Install the following plugins using the available installation option:

- `AnsiColor`
- `Copy Artifact`
- `Deploy to container`

Explore the plugin management interface and understand how plugins can extend Jenkins capabilities.

---

## Part 4 — Creating Your First Freestyle Job

In this exercise, you will create a simple Jenkins Freestyle job that executes a Bash command.

### 1. Create a New Job

1. Open the Jenkins dashboard.
2. Click **New Item**.
3. Enter the job name: `my-first-job`.
4. Select **Freestyle project**.
5. Click **OK**.

Enter the following description:

```text
My first Jenkins job
```

### 2. Explore Job Configuration

Review the main configuration sections:

- **Source Code Management:** Defines where the source code is stored, such as Git.
- **Build Triggers:** Determines when Jenkins starts a build.
- **Build Environment:** Configures the environment in which build steps execute.
- **Build Steps:** Defines the commands and actions performed during the build.
- **Post-build Actions:** Defines actions performed after the build, such as archiving artifacts or sending notifications.

### 3. Add a Shell Build Step

1. Navigate to the **Build Steps** section.
2. Select **Execute shell** from the **Add build step** menu.
3. Enter the following command:

```bash
echo "Hello World, This is my first job"
```

4. Click **Apply** and **Save**.

### 4. Execute the Job

1. Open the `my-first-job` project page.
2. Click **Build Now**.
3. Review the build result under **Build History**.
4. Open the build number.
5. Select **Console Output** to inspect the execution details.

---

## Part 5 — Creating a Jenkins View

Views help organize Jenkins jobs on the dashboard.

Follow these steps:

1. Open the Jenkins dashboard.
2. Click the **+** icon next to the **All** tab.
3. Enter a view name, for example:

```text
my-view
```

4. Select **List View**.
5. Click **OK**.
6. Configure the view and select the jobs you want to display.
7. Click **Save**.

Explore how views can help organize multiple Jenkins jobs.

---

## Part 6 — Creating a Simple Jenkins Pipeline

In this exercise, you will create a Pipeline job and define its pipeline script directly in Jenkins.

### 1. Create a Pipeline Job

1. Open the Jenkins dashboard.
2. Click **New Item**.
3. Enter the name:

```text
simple-pipeline
```

4. Select **Pipeline**.
5. Click **OK**.

Enter the following description:

```text
My first simple pipeline
```

### 2. Configure the Pipeline Script

Navigate to the **Pipeline** section and enter the following script:

```groovy
pipeline {
    agent any

    stages {
        stage('build') {
            steps {
                echo "Clarusway_Way to Reinvent Yourself"
                sh 'echo second step'
                sh 'echo another step'

                sh '''
                    echo 'Multiline'
                    echo 'Example'
                '''

                echo 'not using shell'
            }
        }
    }
}
```

Click **Apply** and **Save**.

### 3. Execute the Pipeline

1. Open the `simple-pipeline` project page.
2. Click **Build Now**.
3. Review the build result.
4. Explore the pipeline execution details.
5. Understand the purpose of the `pipeline`, `agent`, `stages`, `stage`, and `steps` blocks.

---

## Part 7 — Creating a Jenkins Pipeline with a Jenkinsfile

In this final exercise, you will store the pipeline definition in a GitHub repository and configure Jenkins to retrieve and execute it.

### 1. Create a GitHub Repository

Create a public repository on your GitHub account named:

```text
jenkinsfile-pipeline-project
```

Clone the repository to your local computer:

```bash
git clone <your-repository-url>
```

### 2. Create a Jenkinsfile

Navigate to the cloned repository and create a file named:

```text
Jenkinsfile
```

**Important:** The filename is case-sensitive. Use exactly `Jenkinsfile`.

Add the following pipeline script:

```groovy
pipeline {
    agent any

    stages {
        stage('build') {
            steps {
                echo "Clarusway_Way to Reinvent Yourself"
                sh 'echo using shell within Jenkinsfile'
                echo 'not using shell in the Jenkinsfile'
            }
        }
    }
}
```

### 3. Push the Jenkinsfile to GitHub

Commit and push your changes:

```bash
git add .
git commit -m "Add Jenkinsfile"
git push
```

Verify that the `Jenkinsfile` is available in the root directory of your GitHub repository.

### 4. Configure Jenkins to Use the Jenkinsfile

1. Open the Jenkins dashboard.
2. Click **New Item**.
3. Enter the job name:

```text
pipeline-from-jenkinsfile
```

4. Select **Pipeline** and click **OK**.
5. Enter the following description:

```text
Simple pipeline configured with Jenkinsfile
```

6. Navigate to the **Pipeline** section.
7. Set **Definition** to `Pipeline script from SCM`.
8. Select `Git` as the SCM.
9. Enter your GitHub repository URL:

```text
https://github.com/<your-github-account>/jenkinsfile-pipeline-project.git
```

10. Configure the branch and repository details as required.
11. Make sure the Script Path is set to:

```text
Jenkinsfile
```

12. Click **Apply** and **Save**.

### 5. Execute the Pipeline

1. Open the `pipeline-from-jenkinsfile` project page.
2. Click **Build Now**.
3. Review the build results.
4. Examine the console output.

Understand how Jenkins retrieves the `Jenkinsfile` from source control and executes the pipeline defined in it.

---

## Key Takeaways

By completing this lesson, you have practiced:

- Installing Jenkins on Amazon Linux 2023.
- Configuring Jenkins and accessing its dashboard.
- Installing and managing Jenkins plugins.
- Creating Freestyle jobs and Jenkins views.
- Building and executing Pipeline jobs.
- Defining pipelines with Groovy syntax.
- Integrating Jenkins with GitHub through a `Jenkinsfile`.

## Lab Security Notes

- Restrict SSH access to trusted IP addresses.
- Avoid exposing the Jenkins administration interface to the public internet without appropriate access controls.
- Use secure credentials management for GitHub and other integrations.
- Do not commit private keys, passwords, or access tokens to Git repositories.

---

**Next Step:** Continue with the next Jenkins lesson to build on these installation and pipeline fundamentals.