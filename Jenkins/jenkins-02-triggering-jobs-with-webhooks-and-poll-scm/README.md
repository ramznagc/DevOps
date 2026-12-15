# Jenkins 02 — Triggering Jobs with GitHub Webhooks and Poll SCM

## Overview

This hands-on lesson explores different ways to trigger Jenkins jobs automatically when changes are made to a GitHub repository.

You will integrate Jenkins with GitHub using webhooks, configure Freestyle and Pipeline jobs, execute Python and Java code through Jenkins pipelines, and learn how to use Poll SCM as an alternative triggering mechanism.

## Learning Objectives

By the end of this lesson, you will be able to:

- Integrate a Jenkins server with GitHub.
- Configure GitHub webhooks to trigger Jenkins jobs.
- Automatically trigger Freestyle jobs when repository changes are pushed.
- Configure Jenkins Pipeline jobs to work with GitHub webhooks.
- Execute Python code through a Jenkins Pipeline.
- Compile and run Java code through a Jenkins Pipeline.
- Configure and use Poll SCM to detect repository changes.

## Prerequisites

Before starting this lesson, make sure you have:

- A running Jenkins server.
- Access to a GitHub account.
- Basic knowledge of Git and GitHub.
- Basic knowledge of Jenkins Freestyle and Pipeline jobs.
- Basic Python and Java knowledge.
- A Jenkins server reachable by GitHub for webhook delivery.

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Integrating Jenkins with GitHub using Webhooks |
| 2 | Triggering a Jenkins Pipeline with a GitHub Webhook |
| 3 | Running Python Code through a Webhook-Triggered Pipeline |
| 4 | Building and Running Java Code through a Webhook-Triggered Pipeline |
| 5 | Creating a Pipeline with Poll SCM |

---

## Part 1 — Integrating Jenkins with GitHub Using a Webhook

In this exercise, you will create a simple Python project and configure Jenkins to run a Freestyle job whenever a change is pushed to GitHub.

### 1. Create a GitHub Repository

Create a public repository on your GitHub account named:

`jenkins-first-webhook-project`

Clone the repository to your local computer:

```bash
git clone <your-repository-url>
```

Navigate to the project directory:

```bash
cd jenkins-first-webhook-project
```

### 2. Create a Python File

Create a file named `hello-world.py`:

```python
print('Hello World')
```

Commit and push the file to GitHub:

```bash
git add .
git commit -m "Add Hello World Python script"
git push
```

### 3. Create a Jenkins Freestyle Job

Go to the Jenkins dashboard and select **New Item**.

Configure the job as follows:

| Setting | Value |
|---|---|
| Item Name | `first-job-triggered` |
| Project Type | Freestyle project |
| Description | My first job triggered by GitHub |
| Repository URL | `https://github.com/<your-github-account>/jenkins-first-webhook-project.git` |
| Branch | Your repository's default branch |

Under **Build Triggers**, enable:

`GitHub hook trigger for GITScm polling`

Under **Build Steps**, select **Execute shell** and enter:

```bash
python3 hello-world.py
```

Click **Apply** and **Save**.

### 4. Configure the GitHub Webhook

Open your GitHub repository and navigate to:

**Settings → Webhooks → Add webhook**

Configure the webhook:

| Setting | Value |
|---|---|
| Payload URL | `http(s)://<your-jenkins-public-host>/github-webhook/` |
| Content type | `application/json` |
| Events | Just the push event |
| Active | Enabled |

Replace the Jenkins host with your actual reachable Jenkins address.

**Important:** GitHub must be able to reach the Jenkins webhook endpoint. Configure your network and Jenkins access appropriately. Prefer HTTPS and restrict access to Jenkins administration interfaces.

### 5. Test the Webhook

Modify `hello-world.py`:

```python
print('Hello World for Jenkins Job')
```

Commit and push the update:

```bash
git add .
git commit -m "Update Hello World message"
git push
```

Return to Jenkins and open the `first-job-triggered` job.

Verify the following:

- A new build appears under **Build History**.
- The build is triggered after the GitHub push.
- The expected output appears under **Console Output**.
- Review the GitHub Hook Log on the Jenkins job page.

---

## Part 2 — Integrating a Jenkins Pipeline with a GitHub Webhook

In this exercise, you will configure a Pipeline job to retrieve its pipeline definition from a GitHub repository and trigger automatically when changes are pushed.

### 1. Configure the GitHub Webhook

Open your existing `jenkinsfile-pipeline-project` repository.

Navigate to:

**Settings → Webhooks → Add webhook**

Use the same webhook configuration pattern:

| Setting | Value |
|---|---|
| Payload URL | `http(s)://<your-jenkins-public-host>/github-webhook/` |
| Content type | `application/json` |
| Events | Just the push event |
| Active | Enabled |

### 2. Create a Jenkins Pipeline Job

Go to Jenkins and select **New Item**.

Enter the following name:

`pipeline-with-jenkinsfile-and-webhook`

Select **Pipeline** and click **OK**.

Configure the job:

**General**

Description:

`Simple pipeline configured with Jenkinsfile and GitHub Webhook`

**Build Triggers**

Enable:

`GitHub hook trigger for GITScm polling`

**Pipeline**

Configure the following:

| Setting | Value |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | `https://github.com/<your-github-account>/jenkinsfile-pipeline-project.git` |
| Branch | Your repository's default branch |
| Script Path | `Jenkinsfile` |

Make sure the `Jenkinsfile` is located in the root directory of the repository.

Click **Apply** and **Save**.

### 3. Update the Jenkinsfile

On your local computer, open the `jenkinsfile-pipeline-project` repository.

Replace the existing `Jenkinsfile` content with:

```groovy
pipeline {
    agent any

    stages {
        stage('build') {
            steps {
                echo 'This pipeline script was triggered via GitHub webhook'
                sh 'echo Integrating Jenkins Pipeline with GitHub Webhook using Jenkinsfile'
            }
        }
    }
}
```

Commit and push the changes:

```bash
git add .
git commit -m "Update Jenkinsfile for webhook trigger"
git push
```

### 4. Verify the Pipeline Execution

Return to Jenkins and open:

`pipeline-with-jenkinsfile-and-webhook`

Verify that:

- A new build is triggered after the GitHub push.
- The build appears under **Build History**.
- The Console Output displays the pipeline messages.

Review how GitHub Webhooks and the `Jenkinsfile` work together to automate pipeline execution.

---

## Part 3 — Running Python Code through a Webhook-Triggered Pipeline

In this exercise, you will extend the Pipeline job created in Part 2 to execute Python code.

The pipeline requires:

- A Python source file.
- A Python environment available on the Jenkins build agent.
- A `Jenkinsfile` that defines the pipeline stages.

### 1. Create a Python File

Inside your local `jenkinsfile-pipeline-project` repository, create:

`pipeline.py`

Add the following code:

```python
print('My first Python job, which is run within Jenkinsfile.')
```

### 2. Update the Jenkinsfile

Update the `Jenkinsfile` with the following pipeline:

```groovy
pipeline {
    agent any

    stages {
        stage('run') {
            steps {
                echo 'Welcome to Jenkins'
                sh 'python3 --version'
                sh 'python3 pipeline.py'
            }
        }
    }
}
```

The pipeline performs the following actions:

1. Displays a welcome message.
2. Checks the available Python version.
3. Executes the `pipeline.py` file.

### 3. Commit and Push the Changes

```bash
git add .
git commit -m "Add Python pipeline execution"
git push
```

### 4. Verify the Build

Open the Jenkins Pipeline job and inspect the new build.

Check the Console Output for:

- The Python version.
- The output generated by `pipeline.py`.
- The overall pipeline execution result.

**Note:** The Jenkins agent executing this pipeline must have Python 3 installed and available in its PATH.

---

## Part 4 — Building and Running Java Code through a Webhook-Triggered Pipeline

In this exercise, you will extend the same project to compile and execute a Java application through Jenkins.

### 1. Create a Java File

Inside your local `jenkinsfile-pipeline-project` repository, create:

`Hello.java`

Add the following code:

```java
public class Hello {

    public static void main(String[] args) {
        System.out.println("Hello from Java");
    }
}
```

### 2. Update the Jenkinsfile

Update the `Jenkinsfile` with the following pipeline:

```groovy
pipeline {
    agent any

    stages {
        stage('build') {
            steps {
                echo 'Compiling the Java source code'
                sh 'javac Hello.java'
            }
        }

        stage('run') {
            steps {
                echo 'Running the compiled Java code'
                sh 'java Hello'
            }
        }
    }
}
```

The pipeline contains two stages:

- **Build:** Compiles `Hello.java` using `javac`.
- **Run:** Executes the compiled Java class using `java`.

The build agent must have a compatible JDK installed and both `javac` and `java` available in its PATH.

### 3. Commit and Push the Changes

```bash
git add .
git commit -m "Add Java build and execution pipeline"
git push
```

### 4. Verify the Build

Open Jenkins and inspect the automatically triggered pipeline.

Verify that:

- The Java source code is compiled successfully.
- The generated Java class is executed.
- The Console Output contains `Hello from Java`.

Review the role of the Java environment, `Jenkinsfile`, and GitHub Webhook in this automation.

---

## Part 5 — Creating a Pipeline with Poll SCM

GitHub Webhooks are not the only way to trigger Jenkins jobs.

Jenkins can also periodically check a source code repository for changes by using **Poll SCM**.

### 1. Create a New Pipeline Job

Open the Jenkins dashboard and select **New Item**.

Enter:

`jenkinsfile-pipeline-pollSCM`

Select **Pipeline** and click **OK**.

Set the description:

`This is a pipeline project with Poll SCM`

### 2. Configure Poll SCM

Under **Build Triggers**, enable:

`Poll SCM`

For this hands-on exercise, enter the following schedule:

```text
* * * * *
```

This schedule checks the repository every minute.

**Note:** This frequency is useful for a short demonstration. For regular use, choose a polling interval appropriate to your project and infrastructure.

### 3. Configure the Pipeline

Under the **Pipeline** section, configure:

| Setting | Value |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | `https://github.com/<your-github-account>/jenkinsfile-pipeline-project.git` |
| Branch | Your repository's default branch |
| Script Path | `Jenkinsfile` |

Click **Save**.

### 4. Test Poll SCM

1. Open your GitHub repository.
2. Modify a file in the repository, such as `Jenkinsfile`.
3. Commit and push the change.
4. Return to Jenkins.
5. Observe the automatic build after the next repository polling check.

Review the build history and Console Output to verify that Jenkins detected the repository change.

---

## Key Takeaways

By completing this lesson, you have practiced:

- Connecting Jenkins to GitHub.
- Configuring GitHub Webhooks.
- Triggering Freestyle jobs automatically after Git pushes.
- Integrating Pipeline jobs with GitHub.
- Executing Python code through Jenkins.
- Compiling and running Java applications through Jenkins.
- Configuring Poll SCM as an alternative job-triggering mechanism.

## Lab Security and Configuration Notes

- Use a Jenkins URL that GitHub can reach for webhook delivery.
- Prefer HTTPS for webhook communication.
- Do not expose Jenkins administrative access publicly without suitable access controls.
- Use secure credentials management for private repositories.
- Never commit passwords, private keys, or access tokens to GitHub.
- Ensure the Jenkins build agent has the required tools, such as Python 3 or a JDK, installed.
- Use an appropriate Poll SCM interval to avoid unnecessary repository checks.

---

**Next Step:** Continue with the next Jenkins lesson to build on automated job triggering and pipeline integration.