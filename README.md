# Scalable Auto‑Healing Web App (ALB + ASG + RDS + S3)

Production‑style two‑tier web app on AWS with **Application Load Balancer (ALB)** in public subnets,
**Auto Scaling Group (ASG)** of EC2 instances in private subnets (self‑healing), optional **RDS** for the data tier,
and **S3** for static assets. Designed to be **exam‑relevant (SAA‑C03)** and **cost‑aware**.

---

## 🧩 Architecture (high level)

```
Internet → ALB (public subnets, 2 AZ)
             ↳ Target Group (HTTP 80)
                 ↳ EC2 (private subnets, ASG, UserData = Apache)
                        ↳ RDS (private subnets, security‑restricted)
                        ↳ S3 (static assets)
```

- **Public subnets**: ALB + NAT Gateway
- **Private subnets**: EC2 (app tier), RDS
- **Routes**: public RT → IGW, private RT → NAT
- **Security**: App‑SG inbound 80 **from ALB‑SG**, outbound all; ALB‑SG inbound 80 **from 0.0.0.0/0**

> Self‑healing: ALB health‑checks EC2 on `/` → Unhealthy ⇒ ASG terminates & replaces.

---

## ✅ What’s included

- `scripts/user_data_al2.sh` — Amazon Linux 2 bootstrap (Apache)
- `scripts/user_data_al2023.sh` — Amazon Linux 2023 bootstrap (Apache via dnf)
- `docs/architecture.md` — diagram + decision notes
- `ops/cleanup.md` — safe teardown checklist to avoid charges
- `iac/cloudformation/webapp-alb-asg.yaml` — starter CFN template (parameters + minimal resources)
- `src/index.html` — example landing page (served by Apache)
- `.gitignore`, `LICENSE`

> NOTE: The CFN template is **starter‑level** (safe defaults). Extend with RDS & S3 as needed.

---

## 🚀 Quick start (manual console flow)

1. **VPC** (or reuse): `10.0.0.0/16`, DNS hostnames/support = **enabled**.
2. **Subnets**: public‑a/b; private‑a/b (2 AZ minimum).
3. **IGW**: attach to VPC; public RT: `0.0.0.0/0 → IGW`.
4. **NAT GW**: public subnet + Elastic IP; private RT: `0.0.0.0/0 → NAT`.
5. **Security Groups**:
   - ALB‑SG: inbound **80 from 0.0.0.0/0**, outbound all.
   - App‑SG: inbound **80 from ALB‑SG**, outbound all.
6. **Launch Template** (Amazon Linux 2 recommended): attach IAM role with `AmazonSSMManagedInstanceCore`.
7. **Target Group** (HTTP 80, `/`).  
8. **ALB** (internet‑facing, 2 public subnets) → listener 80 → forward to TG.
9. **ASG** (private subnets, LT) attach TG; health check type = **ELB**; desired=2, min=2, max=4.
10. Test: open ALB DNS; terminate 1 EC2 → observe **self‑healing**.

---

## 🔒 IAM and endpoints (SSM)

To connect via **Session Manager** (no SSH, no public IP):
- EC2 role policy: `AmazonSSMManagedInstanceCore`
- Either **NAT** for outbound **or** VPC interface endpoints: `ssm`, `ssmmessages`, `ec2messages` (+ `logs` optional).

---

## 🧠 SAA‑C03 trigger notes

- **Public vs Private**: IGW only on **public RT**, NAT only on **private RT**.
- **ALB internet‑facing**: requires **≥2 public subnets in different AZs**.
- **ASG self‑healing**: health check type **ELB** (not just EC2 status checks).
- **App‑SG**: source must be **ALB‑SG**, not 0.0.0.0/0 in production.
- **DynamoDB/S3 private access**: gateway/interface endpoints (no internet egress).

---

## 🧰 Deploy via CloudFormation (starter)

Parameters let you plug existing VPC/subnets/SGs. The template provisions:
- Launch Template (with UserData)
- Target Group
- ALB + Listener (HTTP)
- Auto Scaling Group (Desired 2 / Min 2 / Max 4)

Extend with RDS (Subnet Group + DB SG) and S3 (for static assets) as needed.
See `iac/cloudformation/webapp-alb-asg.yaml`.

---

## 🇹🇷 Türkçe Özet

**Amaç**: ALB (public) + ASG (private) ile **auto‑healing**, RDS ve S3 entegrasyonu ile gerçek dünya mimarisi.  
**Kritikler**: Public RT → IGW, Private RT → NAT; App‑SG **yalnızca ALB‑SG’den** trafik alır; Health check **ELB** olmalı.  
**SSM**: `AmazonSSMManagedInstanceCore` + NAT **veya** SSM interface endpoint’leri.

Önce manuel konsol adımlarıyla kur, sonra CFN ile otomatikleştir.

---

## License

MIT © 2025 M. Mustafa Erat
