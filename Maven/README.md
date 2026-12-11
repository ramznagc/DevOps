# Maven

This section contains hands-on lessons that introduce Maven-based Java builds and progress toward containerizing and deploying Java applications.

## Learning Path

| Lesson | Topic | What You Will Practice |
|---|---|---|
| [Maven 01 — Java Application Basics and Command-Line Arguments](./maven-01-java-application-basics/) | Maven fundamentals | Understand a basic Maven project structure, the `pom.xml` file, build and package a Java application, use the Maven Exec Plugin, and pass command-line arguments. |
| [Maven 02 — Dockerize a Maven Project](./maven-02-dockerize-maven-project/) | Containerizing a Java application | Launch a prepared EC2 environment, build and run Spring Petclinic, connect it to MySQL, build and run a Docker image, use Docker Compose, and prepare Kubernetes manifests. |

## Prerequisites

- Basic familiarity with Java and the command line.
- An AWS account for the EC2-based exercises in Maven 02.
- Java and Apache Maven for local Maven development.
- Docker and Docker Compose for containerization exercises.
- Basic familiarity with Docker networking and Kubernetes resources is helpful for the final part of Maven 02.

## Suggested Study Order

Complete the lessons in numerical order. Maven 01 establishes the Java and Maven build workflow. Maven 02 builds on that foundation by packaging a Spring application and running it with MySQL, Docker, Docker Compose, and Kubernetes manifests.

## Important Lab Notes

- Review the AWS infrastructure templates before deployment. Confirm the AMI and key pair for your region and account.
- Restrict SSH access to your own trusted IP address rather than exposing port 22 to the internet.
- Treat the database credentials shown in the exercises as lab examples only. Do not reuse them in real environments; use appropriate secrets management.
- The Maven 02 Kubernetes section is an exercise in preparing manifest files. Review the manifests and adapt credentials and image references before applying them to a cluster.

---

Return to the [DevOps repository](../README.md).
