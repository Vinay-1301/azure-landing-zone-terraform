# Azure Landing Zone — Modular Terraform IaC

![Terraform](https://img.shields.io/badge/Terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Azure](https://img.shields.io/badge/Microsoft_Azure-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

Enterprise-grade **Azure Landing Zone** implemented with modular Terraform Infrastructure as Code (IaC), featuring a **Hub-and-Spoke** network topology, **Multi-Region 3-Tier** workload isolation (India & USA behind Azure Front Door), Zero Trust security controls, and environment separation (`nonprod` / `prod`).

---

## Architecture Overview

```mermaid
flowchart TB
    Users(["End Users"]) --> AFD["Azure Front Door"]
    Admin(["Administrator"]) --> Bastion["Azure Bastion"]

    subgraph India["Region: India (Primary)"]
        AGW_IN["Application Gateway + WAF + Firewall"]
        VNet_IN["Spoke VNet (10.10.0.0/16)"]
        FE_IN["Frontend Subnet + NSG"]
        ILB_IN["Internal Load Balancer"]
        BE_IN["Backend Subnet + NSG"]
        DB_IN["Database Subnet + NSG"]
        KV_IN["Azure Key Vault & Storage"]
        AFD --> AGW_IN --> FE_IN --> ILB_IN --> BE_IN --> DB_IN
        Bastion --> VNet_IN
    end

    subgraph USA["Region: USA (Secondary)"]
        AGW_US["Application Gateway + WAF + Firewall"]
        VNet_US["Spoke VNet (10.20.0.0/16)"]
        FE_US["Frontend Subnet + NSG"]
        ILB_US["Internal Load Balancer"]
        BE_US["Backend Subnet + NSG"]
        DB_US["Database Subnet + NSG"]
        AFD --> AGW_US --> FE_US --> ILB_US --> BE_US --> DB_US
    end

    Hub["Hub VNet + VPN Gateway (S2S / ExpressRoute)"] <--> VNet_IN
    Hub <--> VNet_US
    Policy["Azure Policy & Governance"] --> India
    Policy --> USA
```

---

## Repository Structure

```text
azure-landing-zone-terraform/
├── modules/
│   ├── azurerm_resource_group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── azurerm_virtual_network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── azurerm_subnet/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── azurerm_virtual_machine/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── environments/
│   ├── nonprod/
│   │   ├── main.tf
│   │   ├── provider.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars.example
│   └── prod/
│       ├── main.tf
│       ├── provider.tf
│       ├── variables.tf
│       └── terraform.tfvars.example
├── .gitignore
├── LICENSE
└── README.md
```

---

## Quick Start

```bash
# 1. Navigate to target environment
cd environments/nonprod

# 2. Copy example variables and customize
cp terraform.tfvars.example terraform.tfvars

# 3. Initialize, validate, and plan
terraform init
terraform validate
terraform plan -out=tfplan

# 4. Apply infrastructure
terraform apply tfplan
```

---

## Governance & Security Standards
- **Zero Trust Networking**: Micro-segmented subnets (`Frontend`, `Backend`, `Database`, `Bastion`) enforced by NSGs and ASGs.
- **No Public SSH/RDP**: Administrative access strictly via **Azure Bastion**.
- **State Security**: Remote state backend with locking; `.tfstate` and `.tfvars` excluded via `.gitignore`.
