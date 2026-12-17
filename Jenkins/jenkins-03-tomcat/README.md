# Jenkins 03 — Installing and Configuring Apache Tomcat on Amazon Linux 2023

## Overview

This hands-on lesson covers the installation and configuration of Apache Tomcat on an Amazon Linux 2023 EC2 instance.

You will prepare a Java environment, install Tomcat, configure its server and management settings, and create a systemd service to automatically start Tomcat when the operating system boots.

The exercises introduce the Tomcat configuration required for staging and production deployment environments.

## Learning Objectives

By the end of this lesson, you will be able to:

- Launch and connect to an Amazon Linux 2023 EC2 instance.
- Install Java JDK 17.
- Download and install Apache Tomcat.
- Configure the Tomcat server port.
- Configure Tomcat Manager and Host Manager access.
- Understand Tomcat configuration files.
- Create a systemd service for Tomcat.
- Enable and start Tomcat automatically at system boot.
- Verify that the Tomcat server is running.

## Prerequisites

Before starting this lesson, make sure you have:

- An AWS account.
- Basic Linux command-line knowledge.
- Familiarity with EC2 instances and SSH.
- Basic understanding of Java and web application servers.
- An EC2 Key Pair for SSH access.

## Lesson Outline

| Part | Topic |
|---|---|
| 1 | Launch an EC2 Instance and Connect Using SSH |
| 2 | Install Java JDK |
| 3 | Install Apache Tomcat |
| 4 | Configure Tomcat |
| 5 | Configure Tomcat as a systemd Service |

---

## Part 1 — Launch an EC2 Instance and Connect Using SSH

### 1. Launch an EC2 Instance

Launch an EC2 instance using the **Amazon Linux 2023 AMI**.

Configure its security group with the following inbound access:

| Protocol | Port | Purpose |
|---|---:|---|
| SSH | 22 | Remote administration |
| TCP | 8080 | Tomcat web interface |

Restrict SSH access to your trusted public IP address. Do not expose administrative services to the entire internet.

### 2. Connect to the Instance

Connect to your EC2 instance using SSH:

```bash
ssh -i <your-key-pair.pem> ec2-user@<EC2-PUBLIC-DNS>
```

Replace the key pair filename and public DNS address with your own values.

---

## Part 2 — Install Java JDK

Tomcat requires a Java runtime environment.

### 1. Update the System

Update the installed packages:

```bash
sudo dnf update -y
```

### 2. Install Java 17

Install Amazon Corretto Java 17:

```bash
sudo dnf install java-17-amazon-corretto-devel -y
```

### 3. Verify the Installation

Check the installed Java version:

```bash
java -version
```

The output should indicate that Java 17 is installed.

---

## Part 3 — Install Apache Tomcat

### 1. Select the Tomcat Distribution

Visit the official Apache Tomcat download page:

https://tomcat.apache.org/download-90.cgi

Review the available binary distributions and select the appropriate Linux archive.

The original lab uses the Tomcat 10.1.x distribution. The following commands demonstrate the installation using version `10.1.57`; select an appropriate maintained release when performing the exercise.

### 2. Download Tomcat

Navigate to the temporary directory:

```bash
cd /tmp
```

Download the example Tomcat archive:

```bash
wget https://dlcdn.apache.org/tomcat/tomcat-10/v10.1.57/bin/apache-tomcat-10.1.57.zip
```

### 3. Extract and Install Tomcat

Extract the downloaded archive:

```bash
unzip apache-tomcat-*.zip
```

Move the extracted directory to `/opt/tomcat`:

```bash
sudo mv apache-tomcat-10.1.57 /opt/tomcat
```

Tomcat is now located at:

```text
/opt/tomcat
```

---

## Part 4 — Configure Tomcat

### 1. Configure the Tomcat Server Port

Open the Tomcat configuration file:

```bash
sudo vi /opt/tomcat/conf/server.xml
```

Locate the HTTP Connector configuration and verify the port.

The lab uses port `8080`:

```xml
<Connector port="8080" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443" />
```

Save the configuration file.

### 2. Set Permissions for Tomcat Scripts

Navigate to the Tomcat binary directory:

```bash
cd /opt/tomcat/bin
```

Inspect the available scripts:

```bash
ls -la
```

Make the scripts executable:

```bash
sudo chmod +x *.sh
```

### 3. Configure Tomcat Users and Roles

Open the Tomcat configuration directory:

```bash
cd /opt/tomcat/conf
```

Edit the `tomcat-users.xml` file:

```bash
sudo vi tomcat-users.xml
```

The lab requires the following roles for the Tomcat management interfaces:

- `manager-script`
- `manager-gui`
- `admin-gui`

Add a user configuration similar to the following:

```xml
<role rolename="manager-script"/>
<role rolename="manager-gui"/>
<role rolename="admin-gui"/>

<user username="tomcat"
      password="CHANGE_THIS_TO_A_STRONG_PASSWORD"
      roles="manager-script,manager-gui,admin-gui"/>
```

Make sure the entries are placed inside the `tomcat-users` XML element.

**Important security notes:**

- Replace the example password with a strong, unique password.
- Do not use the example credentials in a real environment.
- Do not commit credentials to GitHub.
- Grant only the roles required by the intended integration.
- Restrict access to Tomcat management interfaces.

### 4. Review the Host Manager Configuration

Navigate to:

```bash
cd /opt/tomcat/webapps/host-manager/META-INF