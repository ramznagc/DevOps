# Maven 01 — Java Application Basics and Command-Line Arguments

## Overview

This lesson introduces the fundamentals of Java application development with Maven. You will learn how to organize a basic Maven project, compile and package Java applications, and pass command-line arguments to a Java program.

## Learning Objectives

By the end of this lesson, you will be able to:

- Understand the basic structure of a Maven project.
- Identify the purpose of the `pom.xml` file.
- Create and run a basic Java application.
- Compile and package a Java application using Maven.
- Use the Maven Exec Plugin to run Java applications.
- Pass command-line arguments to a Java program.

## Project Structure

```text
maven-01-java-application-basics/
├── pom.xml
├── README.md
└── src/
    └── main/
        └── java/
            └── com/
                └── example/
                    ├── Hello1.java
                    └── TestArgs.java
```

## Prerequisites

Make sure the following tools are installed:

- Java JDK 17 or later
- Apache Maven 3.8 or later

Verify your installations:

```bash
java -version
mvn -version
```

## 1. Build the Project

Navigate to the project directory and run:

```bash
mvn clean package
```

This command:

- Removes previously generated build files.
- Compiles the Java source code.
- Packages the application into a JAR file.

## 2. Run the First Java Application

Run the `Hello1` class using the Maven Exec Plugin:

```bash
mvn exec:java -Dexec.mainClass="com.example.Hello1"
```

## 3. Work with Command-Line Arguments

The `TestArgs` class demonstrates how Java applications receive command-line arguments through the `String[] args` parameter.

Run the application with arguments:

```bash
mvn exec:java -Dexec.mainClass="com.example.TestArgs" -Dexec.args="Maven Java DevOps"
```

The application receives the provided values as separate arguments.

**Important:** The Java entry point must be declared as:

```java
public static void main(String[] args)
```

## 4. Useful Maven Commands

| Command | Description |
|---|---|
| `mvn clean` | Removes generated build files. |
| `mvn compile` | Compiles the source code. |
| `mvn test` | Runs project tests. |
| `mvn package` | Packages the application. |
| `mvn clean package` | Cleans, compiles, tests, and packages the project. |

## Practice Tasks

1. Build the project using `mvn clean package`.
2. Run the `Hello1` application.
3. Run `TestArgs` with at least three different arguments.
4. Modify the application to print each argument on a separate line.
5. Experiment with different command-line argument values.

## Key Takeaways

- Maven simplifies Java project management and builds.
- The `pom.xml` file defines project configuration and dependencies.
- Java applications use the `main` method as their entry point.
- Command-line arguments allow users to provide input when starting an application.
- The Maven Exec Plugin makes it easy to run Java classes directly through Maven.</WritingBlock