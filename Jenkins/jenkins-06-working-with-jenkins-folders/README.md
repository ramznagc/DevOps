# Jenkins 06 — Organizing Jenkins with Folders

## Overview

This hands-on lesson introduces Jenkins Folders and explains how they help organize Jenkins jobs and pipelines.

You will create folders, organize jobs into hierarchical structures, configure folder-level options, and explore how credentials, permissions, and environment variables are scoped and inherited.

## Learning Objectives

By the end of this lesson, you will be able to:

- Understand the purpose of Jenkins Folders.
- Create and configure Jenkins Folders.
- Organize Freestyle jobs and Pipeline projects.
- Create nested folder structures.
- Configure folder-level credentials.
- Understand folder-level permissions.
- Create views inside folders.
- Explore configuration inheritance and scope.

## Prerequisites

- A running Jenkins server.
- Basic knowledge of Jenkins jobs and pipelines.
- Familiarity with Git and GitHub.
- Basic understanding of Jenkins credentials and permissions.

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Understanding Jenkins Folders |
| 2 | Creating Your First Folder |
| 3 | Exploring Folder Configuration |
| 4 | Creating Items Inside a Folder |
| 5 | Creating Nested Folder Structures |
| 6 | Creating Folder-Level Views |
| 7 | Understanding Inheritance |
| 8 | Hands-On Exercise |

---

## Part 1 — What Is a Jenkins Folder?

A Jenkins Folder is a container used to organize Jenkins items.

Folders can contain:

- Freestyle jobs.
- Pipeline jobs.
- Multibranch Pipeline jobs.
- Other folders.

They help group related projects and provide a structured way to navigate and manage a Jenkins installation.

### Why use Jenkins Folders?

As the number of Jenkins jobs increases, managing every job from a single dashboard can become difficult.

Folders help keep Jenkins installations:

- Organized.
- Easier to navigate.
- Easier to maintain.
- Structured by project, team, or environment.
- Better organized for access control and credentials management.

## Part 2 — Create Your First Jenkins Folder

Follow these steps:

1. Open the Jenkins dashboard.
2. Click **New Item**.
3. Enter a folder name.
4. Select **Folder** as the item type.
5. Click **OK**.

Your new folder will appear on the Jenkins dashboard.

Open the folder to explore its contents and configuration options.

## Part 3 — Explore Folder Configuration

Open your newly created folder and select **Configure**.

Explore the available folder-level configuration options. Depending on the installed plugins and Jenkins configuration, folders can support:

- **Description:** Documents the purpose of the folder.
- **Folder icons:** Helps visually identify folders.
- **Credentials:** Stores credentials within a folder's scope.
- **Permissions:** Controls access to folder items.
- **Environment variables:** Provides shared configuration when the relevant plugin or feature is installed.

Review the available settings and understand how they affect jobs inside the folder.

## Part 4 — Create Items Inside a Folder

Open a folder and select **New Item**.

You can create different Jenkins items inside a folder, including:

- Pipeline jobs.
- Multibranch Pipeline jobs.
- Freestyle jobs.
- Nested folders.

This makes it possible to group related jobs under a common project or team structure.

For example, backend application pipelines can be grouped inside a `Backend` folder while frontend jobs are grouped inside a `Frontend` folder.

## Part 5 — Create a Nested Folder Structure

Jenkins supports nested folders, allowing you to build a hierarchical CI/CD structure.

Use the following example:

```text
Company/
├── Backend/
│   ├── login-mb
│   └── payment-mb
└── Frontend/
    └── webapp-build
```

Suggested organization:

- `Company`: Top-level organizational folder.
- `Backend`: Contains backend application jobs.
- `login-mb`: Login application Multibranch Pipeline.
- `payment-mb`: Payment application Multibranch Pipeline.
- `Frontend`: Contains frontend application jobs.
- `webapp-build`: Frontend build job.

Create the folders and jobs through the Jenkins dashboard.

## Part 6 — Create Views Inside a Folder

Views help organize and display Jenkins jobs.

Depending on the installed view plugins, you may be able to create views such as:

- List Views.
- Dashboard Views.
- Build Monitor Views.

To create a view:

1. Open the target folder.
2. Select the option to create a new view.
3. Enter a view name.
4. Select the available view type.
5. Configure the jobs that should be displayed.
6. Save the view.

Use views to make related jobs easier to find and monitor.

## Part 7 — Understand Folder Inheritance and Scope

Jenkins folders can provide configuration and organizational scope to the items they contain.

The original lab focuses on three areas.

### 1. Credentials

Folder-level credentials can be made available to jobs within the applicable folder scope.

This helps organize credentials by project or team rather than placing all credentials in a single global location.

### 2. Environment variables

Folder-level environment variables can provide shared configuration to jobs within a folder when the required plugin or configuration is available.

### 3. Permissions

Folder-level permissions can control which users or groups can access and manage the folder and its items.

**Important:** Exact inheritance behavior depends on Jenkins security configuration and installed plugins. Configure and test permissions, credential visibility, and environment variables rather than assuming every setting is automatically inherited in every environment.

## Part 8 — Hands-On Exercise

In this exercise, you will create a nested folder structure and test folder-level credentials, views, and configuration scope.

### 1. Create a GitHub Repository

Create a private GitHub repository named:

```text
folder-demo
```

This repository will be used to test credential configuration.

### 2. Create the Folder Hierarchy

In Jenkins, create the following structure:

```text
Company/
├── Backend/
│   ├── login-mb
│   └── payment-mb
└── Frontend/
    └── webapp-build
```

Create the folders and jobs in their corresponding locations.

### 3. Configure Folder Credentials

Open the `Backend` folder configuration.

Add the required folder-level credentials for the exercise.

Use the private `folder-demo` GitHub repository to test repository access.

Do not place passwords or tokens directly in pipeline scripts.

### 4. Configure the Pipelines and Freestyle Job

- Configure the `login-mb` and `payment-mb` items under `Backend`.
- Configure the `webapp-build` Freestyle job under `Frontend`.
- Use the `folder-demo` private GitHub repository where required.

Verify that the jobs can access credentials available in their appropriate scope.

### 5. Create a Folder-Level View

Create a view inside one of the folders.

Configure the view to display the relevant jobs.

Verify that the view helps organize and monitor the folder's items.

### 6. Validate Configuration Scope and Inheritance

Test the folder-level configuration and verify:

- Which credentials are available to the jobs.
- How folder permissions affect access.
- Whether environment variables are available to the relevant items.
- Whether nested folders and jobs follow the expected configuration scope.

Record your observations and confirm that the behavior matches your Jenkins configuration and installed plugins.

## Key Takeaways

By completing this lesson, you have practiced:

- Creating and configuring Jenkins Folders.
- Organizing Freestyle and Pipeline jobs.
- Creating nested folder structures.
- Managing folder-level credentials.
- Configuring folder-level views.
- Understanding permissions and configuration scope.
- Structuring Jenkins environments for better maintainability.

## Lab Security Notes

- Use folder-level credentials to organize access where appropriate.
- Avoid storing secrets in pipeline scripts or source control.
- Grant users only the permissions required for their responsibilities.
- Verify credential visibility and permission scope.
- Use private repositories for exercises involving credentials.
- Review installed plugins because some folder features depend on plugin functionality.

---

**Next Step:** Continue with the next Jenkins lesson to explore additional Jenkins administration and CI/CD organization techniques.
