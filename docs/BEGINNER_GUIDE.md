# Absolute beginner guide — HubSpoke project

Yeh guide **zero knowledge** ke liye hai. Har step order mein follow karo.  
Agar kuch samajh na aaye, usi step ko dobara paro — skip mat karo.

Project folder: `d:\HubnSpoke`

---

## Pehle yeh samajh lo (30 seconds)

| Cheez | Simple matlab |
|-------|----------------|
| **Azure** | Microsoft ka cloud jahan apps/database chalengi |
| **Terraform** | Code se Azure resources banane ka tool |
| **Frontend** | Jo website dikhti hai (Next.js + Tailwind) |
| **Backend** | APIs (Python Function App) |
| **SQL** | Database |
| **terraform.tfvars** | **Yahan password aur names** likhe jaate hain |

---

## STEP 1 — Tools install karo (sirf pehli baar)

### 1.1 Azure CLI

1. Browser kholo: https://learn.microsoft.com/cli/azure/install-azure-cli-windows  
2. MSI installer download + install  
3. **PowerShell band karke naya** PowerShell kholo  

Check:

```powershell
az version
```

Agar version dikhe → OK.

### 1.2 Terraform

1. https://developer.hashicorp.com/terraform/install  
2. Windows → zip download  
3. Example: `C:\Terraform\terraform.exe` rakho  
4. PATH mein `C:\Terraform` add karo (Windows Search → “Environment Variables” → Path → New)  
5. **Naya PowerShell** kholo  

Check:

```powershell
terraform version
```

### 1.3 Node.js (frontend ke liye)

1. https://nodejs.org/ → **LTS** install  
2. Install ke dauran “Add to PATH” checked rakho  

Check:

```powershell
node -v
npm -v
```

### 1.4 Python (optional local backend)

1. https://www.python.org/downloads/  
2. Install par **“Add python.exe to PATH”** tick karo  

Check:

```powershell
python --version
```

---

## STEP 2 — Azure account login

```powershell
az login
```

Browser khulega → apna Microsoft/Azure account se login.

Phir subscriptions dekho:

```powershell
az account list --output table
```

Apni subscription choose karo (Name ya ID copy karo):

```powershell
az account set --subscription "YAHAN_SUBSCRIPTION_NAME_YA_ID"
```

Confirm:

```powershell
az account show --output table
```

---

## STEP 3 — Password aur names kahan likhne hain?

### File banao

```powershell
cd d:\HubnSpoke\terraform
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

Notepad mein file khulegi. **Yahi file secrets ki master list hai.**

### Kya change karna hai (zaroori)

| Line / variable | Kya likho | Example |
|-----------------|-----------|---------|
| `sql_admin_password` | Strong password | `"MyS3cure!Pass99"` |
| `sql_admin_login` | SQL username (optional change) | `"sqladminuser"` |
| `sql_server_name` | **Duniya mein unique** hona chahiye | `"sql-hubspoke-zaid01"` |
| `web_app_name` | Unique website name | `"app-hubspoke-zaid01"` |
| `function_app_name` | Unique API name | `"func-hubspoke-zaid01"` |
| `resource_group_name` | Azure group name | `"rg-hubspoke-prod"` |
| `location` | Azure region | `"eastus"` |

### Password rules (SQL)

- Kam az kam 12 characters  
- Upper + lower + number + symbol (`! @ #`)  
- Simple `Password123` mat use karo  

### Important

- `terraform.tfvars` **git mein commit mat karna** (already ignore hai)  
- Password **yahan** likha hai — Azure Portal mein bhi SQL password yahi hoga jo tumne yahan diya  

Save karo → Notepad band.

---

## STEP 4 — Azure pe infrastructure banao (Terraform)

```powershell
cd d:\HubnSpoke\terraform
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### Kitna time?

- Zyada resources: kuch minutes  
- **VPN Gateway**: aksar **30–45 minutes** — wait karo, cancel mat karo  

Jab poochhe `yes` / apply confirm — confirm karo (plan file use kiya to seedha apply ho sakta hai).

### Apply ke baad names/URLs kahan se dekho?

```powershell
cd d:\HubnSpoke\terraform
terraform output
```

Yahan dikhega:

| Output | Matlab |
|--------|--------|
| `resource_group_name` | Azure Resource Group |
| `frontend_url` | Website link (browser mein kholo) |
| `frontend_webapp_name` | Web App ka naam |
| `function_app_name` | Backend Function App naam |
| `function_default_hostname` | Backend hostname |
| `vpn_gateway_public_ip` | VPN public IP (ops) |
| `sql_server_fqdn` | SQL server address |
| `function_private_endpoint_ip` | Private IP |

Ek output alag se:

```powershell
terraform output -raw frontend_url
terraform output -raw resource_group_name
terraform output -raw function_app_name
```

---

## STEP 5 — Backend (Python Function) deploy

```powershell
cd d:\HubnSpoke
powershell -ExecutionPolicy Bypass -File .\scripts\package-function-app.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\deploy-function-app.ps1
```

Script khud Terraform outputs se RG / Function name utha leti hai (agar `terraform output` kaam kar raha ho).

### Verify

```powershell
az functionapp function list --resource-group "YAHAN_RG" --name "YAHAN_FUNCTION_NAME" --output table
```

Dikhna chahiye: `health`, `database`, `appinfo`, `time`.

---

## STEP 6 — Frontend (Next.js + Tailwind) deploy

```powershell
cd d:\HubnSpoke
powershell -ExecutionPolicy Bypass -File .\scripts\deploy-frontend.ps1
```

Pehli baar `npm` packages download honge + build hoga — thoda time lagega.

Phir browser:

```powershell
cd d:\HubnSpoke\terraform
terraform output -raw frontend_url
```

Us URL ko Chrome/Edge mein kholo → dashboard dikhega → **Refresh all**.

---

## STEP 7 — Azure Portal se bhi dekhna (optional)

1. https://portal.azure.com  
2. Search → apna **Resource Group** (`rg-hubspoke-prod` ya jo tfvars mein hai)  
3. Andar dikhenge: VNets, VPN Gateway, Web App, Function App, SQL, etc.  

**SQL password Portal mein “dekh” nahi sakte** (hidden). Jo password tumne `terraform.tfvars` mein likha, wahi use hota hai. Bhool gaye to naya password set karke `terraform apply` dubara (password change carefully).

---

## Local pe sirf UI test (bina Azure deploy)

Backend Azure pe deploy ke baghair UI dekhni ho:

```powershell
cd d:\HubnSpoke\frontend
Copy-Item .env.example .env.local
notepad .env.local
```

`BACKEND_API_BASE_URL` ko apne Function URL pe set karo (agar Function publicly reachable / local `func start` ho).

Phir:

```powershell
npm install
npm run dev
```

Browser: http://localhost:3000

---

## Common errors (simple fixes)

| Problem | Fix |
|---------|-----|
| `terraform` not recognized | Terraform install + PATH + **naya** PowerShell |
| `az` not recognized | Azure CLI install + naya PowerShell |
| SQL name already exists | `sql_server_name` change karo (unique) |
| Web App name taken | `web_app_name` change |
| App Service quota 0 | Region/`app_service_sku` change, ya quota request |
| VPN bohot der se Creating | Normal — 30–45 min wait |
| Function list empty `[]` | Package/deploy dubara; zip mein `function_app.py` + `shared/` hona chahiye |
| Frontend panels error | Pehle Function deploy confirm; phir frontend redeploy |

---

## Bill / band karna

VPN Gateway aur App Service paise khate hain. Kaam khatam:

```powershell
cd d:\HubnSpoke\terraform
terraform destroy
```

`yes` likho jab poochhe.

---

## Short cheatsheet (order yaad rakho)

1. Tools install → `az login`  
2. `terraform.tfvars` mein password + unique names  
3. `terraform apply` (VPN wait)  
4. `package-function-app` → `deploy-function-app`  
5. `deploy-frontend`  
6. `terraform output frontend_url` open karo  

Zyada detail networking ke liye: [ARCHITECTURE.md](ARCHITECTURE.md)  
Security checklist: [SECURITY.md](SECURITY.md)
