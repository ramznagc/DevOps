#! /bin/bash
dnf update -y
dnf install java-17-amazon-corretto-devel -y
cd /tmp && wget https://dlcdn.apache.org/tomcat/tomcat-10/v10.1.57/bin/apache-tomcat-10.1.57.zip
unzip apache-tomcat-*.zip
mv apache-tomcat-10.1.57 /opt/tomcat
chmod +x /opt/tomcat/bin/*
