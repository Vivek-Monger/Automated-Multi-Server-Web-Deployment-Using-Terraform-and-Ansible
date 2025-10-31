#!/usr/bin/env python3
import json
import sys
import subprocess

# Run Terraform output and capture JSON
tf_output = subprocess.check_output(["terraform", "output", "-json"], cwd="../Terraform")
data = json.loads(tf_output)

# Extract container IPs or names
container_ips = data.get("container_ips", {}).get("value", {})

# Start writing inventory
print("[webservers]")

for name, ip in container_ips.items():
    print(f"{name} ansible_host={name} ansible_connection=docker ansible_python_interpreter=/usr/bin/python3")

