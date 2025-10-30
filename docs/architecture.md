# Architecture & Decisions

```
Internet
  │
  ├─ IGW (Internet Gateway)
  │     └─ Public Subnets (2 AZ) ── ALB (L7) ── Target Group (HTTP/80)
  │                                   │
  │                                   └─ EC2 in Private Subnets (ASG, UserData=Apache)
  │                                           ├─ RDS (private, SG‑restricted)
  │                                           └─ S3 (static assets)
  │
  └─ NAT Gateway (public) → Private Route Table default route 0.0.0.0/0
```

**Why ALB + ASG?**  
- L7 routing, health checks, sticky/paths, HTTPS termination.
- ASG gives self‑healing and scale‑out/in on metrics.

**HA Rule (exam):** Internet‑facing ALB requires ≥2 public subnets in different AZs.

**Security:**  
- App‑SG inbound: 80 from **ALB‑SG** only.  
- ALB‑SG inbound: 80 from 0.0.0.0/0.  
- NACLs left default (stateless rules can block return ports; keep simple unless required).

**SSM (no SSH):** IAM role + NAT or VPC endpoints (`ssm`, `ssmmessages`, `ec2messages`).

**Cost Controls:**  
- t2.micro/t3.micro, ALB minimal hours, NAT in a single AZ, clean up with `ops/cleanup.md`.
