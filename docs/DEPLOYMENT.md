# Deployment guide

**Agar tumhe bilkul shuru se samajhna hai (install, password kahan, har command), pehle yeh padho:**

👉 **[BEGINNER_GUIDE.md](BEGINNER_GUIDE.md)** — zero-knowledge step-by-step

Neeche short technical deployment summary hai.

---

You do **not** need to be an Azure expert — copy/paste carefully and read each note.

---

## 0. What you will end up with

| Piece | Where |
|-------|--------|
| Resource group | `rg-hubspoke-prod` (or your tfvars name) |
| Hub + VPN Gateway | Hub VNet |
| Frontend / Backend spokes | Peered **only** to Hub |
| Next.js site | Azure Web App |
| Python APIs | Azure Function App (private) |
| Database | Azure SQL (private) |

---

## 1. Install tools

Install each of these on your Windows machine:

1. [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
2. [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5  
   - After install, **open a new PowerShell** window so `terraform` is on PATH.
3. [Node.js 20 LTS](https://nodejs.org/) (or newer)
4. [Python 3.11+](https://www.python.org/) (3.11 preferred for Functions locally)
5. (Optional) [Git](https://git-scm.com/)

Verify in PowerShell:

```powershell
az version
terraform version
node -v
npm -v
python --version
```

If `terraform` is not recognized, reopen the terminal or add Terraform’s folder to PATH.

---

## 2. Login to Azure

```powershell
az login
az account list --output table
az account set --subscription "<YOUR_SUBSCRIPTION_ID_OR_NAME>"
az account show --output table
```

### Quota checklist (important)

In your target region (default `eastus`), confirm you can create:

- App Service Plan (SKU `B1` or change in tfvars)
- VPN Gateway SKU `VpnGw1`
- Elastic Premium / Function plan `EP1` (or change `function_app_sku`)
- Azure SQL

If App Service quota is 0, Terraform will fail on the Web App plan — change region or SKU, or request quota.

---

## 3. Configure Terraform variables

```powershell
cd d:\HubnSpoke\terraform
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

**Must change:**

| Variable | Why |
|----------|-----|
| `sql_admin_password` | Strong password (12+ chars, upper/lower/number/symbol) |
| `sql_server_name` | Must be **globally unique** (add your initials/numbers) |
| `web_app_name` / `function_app_name` | Must be globally unique DNS names |

**Never commit** `terraform.tfvars` (already gitignored).

---

## 4. Deploy infrastructure with Terraform

```powershell
cd d:\HubnSpoke\terraform
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### What to expect

1. Resource group, VNets, NSGs, Private DNS — relatively fast.
2. **VPN Gateway** — long wait (often 30–45 minutes). Do not cancel.
3. SQL, Function App, Web App, Private Endpoints — after networking.

When finished:

```powershell
terraform output
```

Copy these values somewhere safe:

- `resource_group_name`
- `frontend_webapp_name`
- `frontend_url`
- `function_app_name`
- `function_default_hostname`
- `function_private_endpoint_ip`
- `vpn_gateway_public_ip`
- `sql_server_fqdn`

Confirm peerings are only hub-related:

```powershell
terraform output peering_names
```

You should see four names: `peer-hub-to-frontend`, `peer-frontend-to-hub`, `peer-hub-to-backend`, `peer-backend-to-hub`.  
There must be **no** frontend↔backend peering.

---

## 5. Package and deploy the Function App

```powershell
cd d:\HubnSpoke
powershell -ExecutionPolicy Bypass -File .\scripts\package-function-app.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\deploy-function-app.ps1
```

The deploy script:

1. Temporarily sets Function **public network access = Enabled** (so your PC can upload).
2. Runs `az webapp deploy` with the zip.
3. Sets public network access back to **Disabled**.

### Verify functions are discovered

```powershell
az functionapp function list `
  --resource-group <rg-from-output> `
  --name <function-app-name> `
  --output table
```

You should see: `health`, `database`, `appinfo`, `time`.

If the list is empty:

- Re-run the package script and confirm zip root contains `function_app.py`, `host.json`, `requirements.txt`.
- Check Function Log stream / Application Insights for indexing errors.
- Do **not** put `.venv` inside the zip.

---

## 6. Deploy the Next.js frontend

```powershell
cd d:\HubnSpoke
powershell -ExecutionPolicy Bypass -File .\scripts\deploy-frontend.ps1
```

This script:

1. Runs `npm ci` / `npm run build` with `output: 'standalone'`
2. Zips the standalone server
3. Sets `BACKEND_API_BASE_URL` on the Web App
4. Deploys with `az webapp deploy`

Open the URL from:

```powershell
cd d:\HubnSpoke\terraform
terraform output frontend_url
```

---

## 7. End-to-end checks

1. Open the frontend URL in a browser.
2. Click **Refresh all**.
3. Panels should show JSON for:
   - Backend status
   - Database status
   - Application info
   - Server time

### How calls work

Browser → Next.js `/api/*` (same origin) → server-side call to Function App over VNet/Private DNS → Python → SQL.

Public `curl` to the Function hostname from your laptop may fail (by design — public access disabled). That is expected.

---

## 8. Optional: VPN (ops path)

1. Note `vpn_gateway_public_ip`.
2. Configure Point-to-Site (P2S) in Azure Portal on the VPN Gateway if you need laptop access into the Hub.
3. From the VPN-connected machine, DNS for `*.azurewebsites.net` should resolve to the Function PE IP (Private DNS linked to Hub).

VPN is **not** required for the public frontend demo path.

---

## 9. Destroy (when you are done)

To avoid ongoing VPN Gateway / App Service cost:

```powershell
cd d:\HubnSpoke\terraform
terraform destroy
```

Type `yes` when prompted.

---

## App Service quota (common blocker on new subscriptions)

If `terraform apply` fails with **Total VMs: 0** / App Service Unauthorized:

1. Portal → **Help + support** → **Create a support request**
2. Issue type: **Service and subscription limits (quotas)**
3. Quota type: **App Service / Microsoft.Web**
4. Region: same as `location` in `terraform.tfvars` (e.g. `centralus`)
5. Request limit **at least 1–2** (we use **one shared B1 plan** for Web + Function)

Also register providers (because Terraform skips auto-register):

```powershell
az provider register --namespace Microsoft.OperationalInsights --wait
az provider register --namespace Microsoft.Insights --wait
az provider register --namespace Microsoft.Web --wait
az provider register --namespace Microsoft.Sql --wait
az provider register --namespace Microsoft.Network --wait
```

Then:

```powershell
cd d:\HubnSpoke\terraform
terraform plan -out=tfplan
terraform apply tfplan
```

---

## App Service quota (common on new subscriptions)

If apply fails with **Total VMs: 0** / App Service Unauthorized:

1. Portal → **Help + support** → **Create a support request**
2. Issue type: **Service and subscription limits (quotas)**
3. Quota: **App Service / Microsoft.Web**, region = your `location` (e.g. `centralus`)
4. Request limit **at least 1–2** (project uses **one shared B1** plan for Web + Function)

Register providers (Terraform uses `skip_provider_registration`):

```powershell
az provider register --namespace Microsoft.OperationalInsights --wait
az provider register --namespace Microsoft.Insights --wait
az provider register --namespace Microsoft.Web --wait
az provider register --namespace Microsoft.Sql --wait
az provider register --namespace Microsoft.Network --wait
```

| Symptom | Likely cause | What to do |
|---------|----------------|------------|
| `terraform` not found | PATH / new shell | Reinstall or reopen PowerShell |
| App Service plan fail | Regional quota | Request Microsoft.Web quota; see section above |
| VPN stuck Creating | Normal duration | Wait; confirm subnet name is exactly `GatewaySubnet` |
| SQL name unavailable | Not globally unique | Change `sql_server_name` |
| SQL ProvisioningDisabled | Region restricted for new subs | Change `location` (e.g. `centralus`, `westus2`) |
| VpnGw1 not allowed | Non-AZ SKU blocked | Use `vpn_gateway_sku = "VpnGw1AZ"` |
| `function list` → `[]` | Bad package / index | Repackage; check logs; ensure v2 `function_app.py` |
| Frontend panels error | Backend URL / PE / deploy | Confirm Function deployed; Web App `BACKEND_API_BASE_URL`; VNet integration |
| SQL panel error | PE / connection string | Confirm SQL PE; Function VNet integration; app setting `SQL_CONNECTION_STRING` |

---

## Local development (optional)

### Backend

```powershell
cd d:\HubnSpoke\backend\function-app
Copy-Item local.settings.json.example local.settings.json
# edit SQL connection if testing DB locally
pip install -r requirements.txt
func start
```

Requires [Azure Functions Core Tools](https://learn.microsoft.com/azure/azure-functions/functions-run-local).

### Frontend

```powershell
cd d:\HubnSpoke\frontend
Copy-Item .env.example .env.local
npm install
npm run dev
```

Open `http://localhost:3000`.
