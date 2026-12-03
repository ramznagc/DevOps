# Verify these region-specific AMI IDs: Amazon Linux 2023, RHEL 9, Ubuntu 22.04.
myami = ["ami-0453ec754f44f9a4a", "ami-0583d8c7a9c35822c", "ami-0866a3c8686eaeeba"]
# Replace with an existing EC2 key-pair name.
mykey = "REPLACE_WITH_EC2_KEY_PAIR_NAME"
tags = ["control_node", "web_server_1", "web_server_2"]
worker-node-type = "t2.micro"
control-node-type = "t2.micro"
num = 3
region = "us-east-1"
mysecgr = "ansible-session5-sec-gr"
# Replace with your trusted public IP in CIDR notation (usually /32).
ssh_allowed_cidr = "REPLACE_WITH_YOUR_PUBLIC_IP/32"
