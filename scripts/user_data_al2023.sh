#!/bin/bash -xe
exec > >(tee /var/log/userdata.log|logger -t user-data -s 2>&1) 2>&1
dnf update -y
dnf install -y httpd
systemctl enable httpd
systemctl start httpd
echo "<h1>Hello from Auto Scaling WebApp (AL2023) - $(hostname)</h1>" > /var/www/html/index.html
