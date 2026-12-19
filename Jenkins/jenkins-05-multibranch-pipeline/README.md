# Jenkins 05 — Multibranch Pipelines with GitHub

## Overview

This hands-on lesson introduces Jenkins Multibranch Pipelines and their integration with GitHub.

You will create a GitHub repository with multiple branches, define a separate `Jenkinsfile` for each branch, and configure Jenkins to discover branches and pull requests automatically. You will also explore GitHub credentials, branch discovery, pull request strategies, scan triggers, and orphaned item cleanup.

## Learning Objectives

By the end of this lesson, you will be able to:

- Understand the purpose of Jenkins Multibranch Pipelines.
- Create and manage multiple branches in a GitHub repository.
- Define branch-specific pipelines using a `Jenkinsfile`.
- Configure a Multibranch Pipeline in Jenkins.
- Connect Jenkins to GitHub using credentials.
- Discover branches and pull requests automatically.
- Configure branch scanning and orphaned item strategies.
- Verify builds for branches and pull requests.

## Prerequisites

- A running Jenkins controller.
- A GitHub account and a repository you can administer.
- Basic Git, branching, and pull request knowledge.
- Familiarity with Jenkins Pipeline syntax.
- The GitHub Branch Source plugin (install it if it is not already available).

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Create a GitHub repository and branches |
| 2 | Define branch-specific Jenkinsfiles |
| 3 | Create a Multibranch Pipeline in Jenkins |
| 4 | Configure GitHub as a branch source |
| 5 | Configure branch and pull request discovery |
| 6 | Configure the Jenkinsfile build definition |
| 7 | Configure scan triggers |
| 8 | Configure orphaned item strategy |
| 9 | Scan branches and verify builds |
| 10 | Test pull request discovery |
| 11 | Test branch deletion |
| 12 | Additional exercises |

---

## Part 1 — Create a GitHub Repository

Create a public repository on your GitHub account named:

```text
multibranch-demo
```

Initialize it with a `README.md`.

Create these branches:

- `main`
- `feature/login`
- `feature/payment`

Each branch must contain a `Jenkinsfile` in the repository root. The contents will be different for each branch.

A simple way to create and switch branches locally is:

```bash
git switch -c feature/login
```

After adding the branch-specific file, commit and push the branch:

```bash
git add Jenkinsfile
git commit -m "Add login feature pipeline"
git push -u origin feature/login
```

Repeat the process for `feature/payment`. Ensure that all three branches are present on GitHub.

## Part 2 — Define Branch-Specific Jenkinsfiles

### 1. Main branch

Switch to `main` and create or update the root-level `Jenkinsfile`:

```groovy
pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                echo "Building main branch..."
            }
        }

        stage('Test') {
            steps {
                echo "Running tests on main branch..."
            }
        }
    }
}
```

### 2. Login feature branch

Switch to `feature/login` and add:

```groovy
pipeline {
    agent any

    stages {
        stage('Login Feature Build') {
            steps {
                echo "Building Login Feature..."
            }
        }
    }
}
```

### 3. Payment feature branch

Switch to `feature/payment` and add:

```groovy
pipeline {
    agent any

    stages {
        stage('Payment Feature Build') {
            steps {
                echo "Building Payment Feature..."
            }
        }
    }
}
```

Commit and push each branch's `Jenkinsfile`. Confirm that the file exists in the root of all required branches.

## Part 3 — Create a Multibranch Pipeline in Jenkins

1. Open the Jenkins Dashboard.
2. Select **New Item**.
3. Enter `multibranch-demo` as the item name.
4. Select **Multibranch Pipeline**.
5. Click **OK**.

Jenkins will use the branch source configuration to discover repository branches and create a child job for each branch that contains a valid Jenkinsfile.

## Part 4 — Configure GitHub as a Branch Source

In the **Branch Sources** section, add GitHub (or the applicable GitHub branch source) and provide the repository URL:

```text
https://github.com/<your-username>/multibranch-demo.git
```

Replace `<your-username>` with your GitHub username.

### Add GitHub credentials

For authenticated repository discovery:

1. Create a GitHub Personal Access Token with only the permissions needed to read the repository and its metadata. Private repositories and pull request discovery may require additional permissions.
2. In Jenkins, add the token under **Manage Jenkins → Credentials**.
3. Use the credential type supported by your GitHub Branch Source configuration. The original lab uses **Username with password**:
   - **Username:** Your GitHub username.
   - **Password:** Your GitHub Personal Access Token.
4. Select the saved credential from the branch source **Credentials** dropdown.

GitHub authentication can increase the available API rate limit compared with anonymous API requests. The precise limit depends on the token type and GitHub's current policies.

**Security:** Store the token only in Jenkins Credentials. Never place it in a Jenkinsfile, repository URL, or source-controlled file. Use the minimum required token permissions.

## Part 5 — Configure Branch and Pull Request Discovery

Under **Behaviors**, configure the discovery strategies available in your installed GitHub Branch Source plugin.

### 1. Discover branches

Select:

```text
All branches
```

This instructs Jenkins to discover repository branches.

### 2. Discover pull requests from origin

Enable pull request discovery from the origin repository.

A pull request can be built using different revisions, depending on the selected strategy:

- The pull request's current head revision.
- A merge revision representing the pull request merged with its target branch.

For this lab, select:

```text
The current pull request revision
```

### 3. Discover pull requests from forks

Enable fork pull request discovery for the exercise and select:

```text
The current pull request revision
```

For the trust strategy, the source exercise uses:

```text
From users with Admin or Write permission
```

The exact labels available may differ by plugin version.

**Security note:** Pull request builds may execute code submitted by contributors. Treat fork-based pull requests as untrusted. Do not expose production credentials or privileged agents to untrusted pipeline code. Review the trust strategy and credential scope before enabling fork discovery.

## Part 6 — Configure the Build Definition

Under **Build Configuration**, select the Jenkinsfile-based definition.

Use the following path:

| Setting | Value |
|---|---|
| Mode / Definition | by Jenkinsfile |
| Script Path | `Jenkinsfile` |

Jenkins will search for a `Jenkinsfile` at the root of each discovered branch. Make sure each branch contains the file.

## Part 7 — Configure Scan Triggers

Under **Scan Multibranch Pipeline Triggers**, enable:

```text
Periodically if not otherwise run
```

For this hands-on exercise, use an interval of:

```text
1 minute
```

This makes it easier to observe branch and pull request discovery during the lab.

**Note:** A one-minute interval is intended for demonstration. Choose a less frequent interval for normal environments, or configure webhook-based notifications where supported to avoid unnecessary periodic scans.

## Part 8 — Configure Orphaned Item Strategy

Orphaned items are child jobs for branches or pull requests that Jenkins previously discovered but that are no longer present in the source repository.

Enable:

```text
Discard old items
```

For this exercise, use:

| Setting | Value |
|---|---:|
| Days to keep | 1 |
| Max builds to keep | 3 |

This allows Jenkins to clean up old child jobs according to the configured retention policy.

## Part 9 — Run the First Branch Scan

Open the Multibranch Pipeline job and select:

```text
Scan Multibranch Pipeline Now
```

Jenkins should discover the branches containing a `Jenkinsfile` and create corresponding child jobs.

Expected branches:

```text
main
feature/login
feature/payment
```

Depending on the Jenkins UI, branch names containing slashes may be displayed in an encoded or normalized form.

### Verify build output

Open each branch job and select **Console Output**.

Expected output for `main`:

```text
Building main branch...
Running tests on main branch...
```

Expected output for `feature/login`:

```text
Building Login Feature...
```

Expected output for `feature/payment`:

```text
Building Payment Feature...
```

Confirm that each branch runs its own Jenkinsfile.

## Part 10 — Test Pull Request Discovery

In GitHub, create a pull request with:

| Setting | Value |
|---|---|
| Source branch | `feature/login` |
| Target branch | `main` |

After Jenkins scans the repository, it should discover the pull request and create a corresponding child job.

For example, the job may appear as:

```text
PR-1
```

The actual number depends on the pull request number in your repository.

Open the pull request job and inspect its build output. Verify that Jenkins builds the revision selected in the pull request discovery strategy.

## Part 11 — Test Branch Deletion

In GitHub, delete the branch:

```text
feature/payment
```

Return to Jenkins and select:

```text
Scan Multibranch Pipeline Now
```

Jenkins should detect that the branch no longer exists. Its child job will be handled according to the configured orphaned item strategy.

Verify the result in the Multibranch Pipeline job.

## Part 12 — Additional Exercises

### Exercise 1 — Add a new branch

Create `feature/profile` and add a branch-specific `Jenkinsfile`. Push the branch to GitHub, scan the Multibranch Pipeline, and confirm that Jenkins discovers it.

### Exercise 2 — Modify the main Jenkinsfile

Add a new stage to the `main` branch Jenkinsfile. Commit and push the change, then verify that Jenkins detects the update and builds the branch again.

### Exercise 3 — Create another pull request

Create another pull request from a feature branch and observe Jenkins discovering it and creating a corresponding job.

## Key Takeaways

By completing this lesson, you have practiced:

- Creating a GitHub repository with multiple branches.
- Defining separate Jenkinsfiles for different branches.
- Configuring Jenkins Multibranch Pipelines.
- Connecting Jenkins to GitHub using credentials.
- Discovering branches and pull requests.
- Configuring pull request revision and trust strategies.
- Scanning repositories and managing orphaned items.
- Using Jenkinsfile-based CI/CD automation.

## Lab Security Notes

- Store GitHub Personal Access Tokens in Jenkins Credentials.
- Never commit credentials or tokens to source control.
- Grant tokens only the permissions required for the lab.
- Treat pull request code from forks as untrusted.
- Review trust strategies and credential exposure before enabling pull request builds.
- Use an appropriate repository scanning interval.

---

**Next Step:** Continue with the next Jenkins lesson to explore Jenkins job organization and folder-level configuration.
