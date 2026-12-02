# Replace this with the name of your existing EC2 key pair.
mykey = "REPLACE_WITH_EC2_KEY_PAIR_NAME"

tags = ["control_node", "db_server", "web_server"]
worker-node-type = "t2.medium"
control-node-type = "t3a.medium"
num = 3
region = "us-east-1"

# Replace with your trusted public IP in CIDR notation (usually /32).
ssh_allowed_cidr = "REPLACE_WITH_YOUR_PUBLIC_IP/32"
