# CloudSphere — High-Availability Web Architecture on AWS

🌐 **Live Application URL:** [http://my-web-app-LB-81663.ap-south-1.elb.amazonaws.com](http://my-web-app-LB-81663.ap-south-1.elb.amazonaws.com)

---

## 📌 Overview

**CloudSphere** is a production-grade, fault-tolerant web infrastructure engineered on Amazon Web Services (AWS). Designed to eliminate single points of failure, the architecture distributes incoming web traffic across multiple physical Availability Zones using an **Application Load Balancer (ALB)** and an elastic **Auto Scaling Group (ASG)**.

Each virtual server instance is provisioned automatically using an EC2 Launch Template, bootstraps with Nginx, and securely pulls production web artifacts from an **Amazon S3 repository** via an **IAM role** without using hardcoded credentials.

---

## 🏗️ Architecture Design

![High-Availability Architecture](docs/architecture.svg)

<details>
<summary><b>Click to view ASCII Topology Diagram</b></summary>

```text
                           Incoming Client Requests
                                      │
                                      ▼
                          [ Internet Gateway (IGW) ]
                                      │
                                      ▼
                     [ Application Load Balancer (ALB) ]
                                      │
                   ┌──────────────────┴──────────────────┐
                   ▼                                     ▼
        Public Subnet (ap-south-1a)           Public Subnet (ap-south-1c)
                   │                                     │
                   ▼                                     ▼
         EC2 Node (t3.micro)                   EC2 Node (t3.micro)
             with Nginx                            with Nginx
                   │                                     │
                   └──────────────────┬──────────────────┘
                                      │
                         IAM Role (Least Privilege)
                                      │
                                      ▼
                        [ Amazon S3 Artifact Store ]
```

</details>

---

## ⚙️ Core Infrastructure Stack

- **Virtual Private Cloud (VPC):** Custom `10.0.0.0/16` isolated network.
- **Multi-AZ Subnets:** 2 Public Subnets distributed across two Availability Zones (`ap-south-1a` and `ap-south-1c`) with auto-assign public IPv4 enabled.
- **Internet Routing:** Internet Gateway (IGW) attached to a public Route Table routing `0.0.0.0/0`.
- **Application Load Balancer (ALB):** Internet-facing load balancer with a Port 80 HTTP listener and target group health checking.
- **Auto Scaling Group (ASG):** Elastic compute cluster maintaining a balanced fleet (`Desired: 2`, `Min: 2`, `Max: 6`) with automated self-healing.
- **Launch Template:** Standardized Amazon Linux 2023 (`t3.micro`) blueprint containing security configurations and automated startup logic.
- **Security Group:** Inbound HTTP (Port 80) and SSH (Port 22) access control with unrestricted outbound egress.
- **IAM Instance Profile:** Secure S3 read access via `AmazonS3ReadOnlyAccess` policy following the principle of least privilege.
- **Artifact Repository:** Amazon S3 bucket hosting production web assets.

---

## 📜 Automated EC2 Bootstrap (User Data)

Each compute instance executes an automated shell bootstrap during initialization to configure the runtime environment and fetch the latest web application assets:

```bash
#!/bin/bash
# Install and start Nginx web server
dnf install -y nginx
systemctl start nginx
systemctl enable nginx

# Securely retrieve production web assets from Amazon S3
aws s3 cp s3://my-web-app-465/index.html /usr/share/nginx/html/index.html

# Set appropriate read permissions
chmod 644 /usr/share/nginx/html/index.html
```

---

## 📸 Deployment & Verification Screenshots

### 1. Live Web Application Interface (ALB Endpoint)
*Demonstrating traffic served across multiple Availability Zones with live server metadata.*

![Live Webapp](docs/webapp-live.png)

### 2. Application Load Balancer & Traffic Routing
*ALB listener on Port 80 actively routing traffic across the target group.*

![ALB Overview](docs/alb-overview.png)

### 3. Multi-AZ Target Group Health Verification
*Target group confirming healthy compute instances registered across `ap-south-1a` and `ap-south-1c`.*

![Target Group Health](docs/target-group-health.png)
