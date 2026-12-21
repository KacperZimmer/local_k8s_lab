# EKS Cluster Infrastructure

Terraform codebase for provisioning a high-availability Amazon EKS (Elastic Kubernetes Service) cluster on AWS using a **layered architecture** that separates AWS infrastructure from in-cluster Kubernetes/Helm add-ons.

---

## Infrastructure Architecture Diagram

```mermaid
flowchart TD
    User["Internet Traffic / Users"]

    subgraph AWSCloud["AWS Cloud (Region: eu-central-1)"]
        IGW["Internet Gateway (main-igw)"]
        PublicRT["Public Route Table (0.0.0.0/0 -> IGW)"]

        subgraph VPC["VPC: main-vpc (10.0.0.0/16)"]

            subgraph AZ1["Availability Zone 1: eu-central-1a"]
                direction TB
                subgraph PubSubnet1["Public Subnet 1 (10.0.1.0/24)"]
                    NAT1["NAT Gateway 1 (nat-gw-1) + EIP"]
                end

                subgraph PrivSubnet1["Private Subnet 1 (10.0.2.0/24)"]
                    PrivRT1["Private Route Table 1 (0.0.0.0/0 -> NAT-GW-1)"]
                    Workloads1["Private Workloads / Nodes"]
                end
            end

            subgraph AZ2["Availability Zone 2: eu-central-1b"]
                direction TB
                subgraph PubSubnet2["Public Subnet 2 (10.0.3.0/24)"]
                    NAT2["NAT Gateway 2 (nat-gw-2) + EIP"]
                end

                subgraph PrivSubnet2["Private Subnet 2 (10.0.4.0/24)"]
                    PrivRT2["Private Route Table 2 (0.0.0.0/0 -> NAT-GW-2)"]
                    Workloads2["Private Workloads / Nodes"]
                end
            end

            subgraph EKSControlPlane["Amazon EKS Control Plane (dev-01)"]
                EKSCluster["EKS Cluster: dev-01"]
                IAMRole["IAM Role: dev-01-cluster-role\nPolicy: AmazonEKSClusterPolicy"]
                IAMRole --> EKSCluster
            end

        end
    end

    User <--> IGW
    IGW <--> PublicRT
    PublicRT --- PubSubnet1
    PublicRT --- PubSubnet2

    PubSubnet1 --> NAT1
    NAT1 --> PrivRT1
    PrivRT1 --> PrivSubnet1

    PubSubnet2 --> NAT2
    NAT2 --> PrivRT2
    PrivRT2 --> PrivSubnet2

    EKSCluster -. manages .-> PrivSubnet1
    EKSCluster -. manages .-> PrivSubnet2
```

---

## Layered Architecture

The repository separates **reusable modules** (`modules/`) from **independent root stacks** (`stacks/`), each with its own Terraform state:

1. **Layer 1 — `stacks/01-infra`** (AWS provider only)
   - Invokes `modules/vpc` and `modules/eks`.
   - Provisions the VPC, subnets, NAT Gateways, routing, IAM roles, EKS control plane, and managed node group.
2. **Layer 2 — `stacks/02-addons`** (AWS + Kubernetes + Helm providers)
   - Looks up the already-created EKS cluster via `data "aws_eks_cluster"`.
   - Invokes `modules/addons` to install cluster add-ons (currently Argo CD via Helm).

Keeping these layers in separate states avoids configuring `kubernetes`/`helm` providers from a cluster created in the same apply/destroy lifecycle.

---

## Repository Structure

```text
.
├── modules/
│   ├── vpc/                    # VPC, subnets, NAT Gateways, routing
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── eks/                    # EKS cluster, node group, and IAM roles
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   └── addons/                 # In-cluster Helm/Kubernetes add-ons (Argo CD)
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── versions.tf
└── stacks/
    ├── 01-infra/               # Layer 1: AWS infrastructure (VPC + EKS)
    │   ├── main.tf
    │   ├── provider.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── versions.tf
    │   └── dev_values.tfvars
    └── 02-addons/              # Layer 2: Kubernetes & Helm add-ons
        ├── main.tf
        ├── provider.tf
        ├── variables.tf
        ├── outputs.tf
        ├── versions.tf
        └── dev_values.tfvars
```

---

## Deployment Instructions

### Prerequisites
- [Terraform](https://www.terraform.io/) >= 1.5
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate AWS credentials

### Apply (Layer 1 → Layer 2)

1. **Provision AWS Infrastructure (`01-infra`)**:
   ```bash
   cd stacks/01-infra
   terraform init
   terraform plan -var-file="dev_values.tfvars"
   terraform apply -var-file="dev_values.tfvars"
   ```

2. **Install Cluster Add-ons (`02-addons`)**:
   ```bash
   cd ../02-addons
   terraform init
   terraform plan -var-file="dev_values.tfvars"
   terraform apply -var-file="dev_values.tfvars"
   ```

### Destroy (Reverse Order: Layer 2 → Layer 1)

1. **Remove Cluster Add-ons first**:
   ```bash
   cd stacks/02-addons
   terraform destroy -var-file="dev_values.tfvars"
   ```

2. **Destroy AWS Infrastructure**:
   ```bash
   cd ../01-infra
   terraform destroy -var-file="dev_values.tfvars"
   ```
