#!/bin/bash -xe
exec > >(tee /var/log/userdata.log|logger -t user-data -s 2>/dev/console) 2>&1
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
echo "<h1>Hello from Auto Scaling WebApp (AL2) - $(hostname)</h1>" > /var/www/html/index.html
