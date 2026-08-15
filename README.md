# Azure Hub-Spoke Production Project

Production-style **Hub-and-Spoke** architecture on Azure, fully managed with **Terraform**.

| Layer | Technology |
|-------|------------|
| Frontend | Next.js on Azure Web App (App Service) |
| Backend | Python Azure Function App (v2 programming model) |
| Database | Azure SQL Database |
| Networking | Hub VNet + VPN Gateway + Frontend/Backend Spokes |
| Peering | **Spoke ↔ Hub only** (no spoke-to-spoke) |
| Private access | Private Endpoint + Private DNS for Function App (+ SQL PE) |

> This is a practice/evaluation-sized project, but code, Terraform, and security follow production patterns.

## Quick links

- **[Beginner guide (start here if new)](docs/BEGINNER_GUIDE.md)**
- [Architecture](docs/ARCHITECTURE.md)
- [Deployment](docs/DEPLOYMENT.md)
- [Security](docs/SECURITY.md)

## Repository layout

```text
HubnSpoke/
├── terraform/          # Infrastructure as Code
├── frontend/           # Next.js App Router app
├── backend/function-app/  # Python Azure Functions
├── scripts/            # Deploy / package helpers
└── docs/               # Guides
```

## High-level flow

1. User opens the **Frontend Web App** (public HTTPS).
2. Next.js server routes call Backend APIs (`/health`, `/database`, `/appinfo`, `/time`).
3. Function hostname resolves via **Private DNS** → **Private Endpoint in Hub** (so Frontend Spoke can reach it without spoke-to-spoke peering).
4. Function App (VNet-integrated in Backend Spoke) queries **Azure SQL** (SQL PE in Backend Spoke).
5. Hub **VPN Gateway** is for private ops connectivity (not the public user path).

## Prerequisites (summary)

- Azure subscription with quota for App Service, VPN Gateway (`VpnGw1`), Function plan, and SQL
- Azure CLI, Terraform >= 1.5, Node.js 20+, Python 3.11+

Full step-by-step instructions: **[docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)**.

## Deploy in 4 commands (after tools + tfvars)

```powershell
cd d:\HubnSpoke\terraform
terraform init
terraform apply

cd d:\HubnSpoke
.\scripts\package-function-app.ps1
.\scripts\deploy-function-app.ps1
.\scripts\deploy-frontend.ps1
```

Then open `terraform output frontend_url`.
