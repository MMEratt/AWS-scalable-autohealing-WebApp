# Safe Teardown (Cost Control)

1) Auto Scaling Group: set Desired=0, Min=0, Max=0 → Wait for instances to terminate.
2) Delete ASG.
3) Delete ALB (wait until state = deleted).
4) Delete Target Group.
5) (If created) Delete VPC Endpoints (ssm/ec2messages/ssmmessages/logs).
6) Delete NAT Gateway (wait), then **Release** Elastic IP.
7) Delete custom Route Tables (leave Main with only `local`).
8) Detach & Delete Internet Gateway.
9) Delete Subnets (private/public).
10) Delete VPC.

Optional: remove CloudWatch log groups created by SSM/EC2 if any.
