# Security

## Secrets handling

| Secret | Where it lives | Never do this |
|--------|----------------|---------------|
| SQL admin password | `terraform.tfvars` or `TF_VAR_sql_admin_password` | Commit to git / paste in tickets forever |
| Publishing profiles | Azure only | Commit `*.PublishSettings` |
| Local Function settings | `local.settings.json` (gitignored) | Commit real connection strings |

Files already ignored: `*.tfvars` (except `*.tfvars.example`), `.env*`, `local.settings.json`.

## Network controls

- Function App: `public_network_access_enabled = false` + Private Endpoint in Hub shared subnet.
- Azure SQL: `public_network_access_enabled = false` + Private Endpoint in Backend PE subnet.
- Deploy scripts temporarily enable Function public access **only during zip deploy**, then disable again.
- NSGs on spoke/hub shared subnets; deny raw Internet inbound to app subnets.
- Peering is Hub↔Spoke only (smaller lateral movement surface than full mesh).

## Application controls

- Web App / Function: HTTPS only, TLS 1.2 minimum, FTPS disabled.
- Storage account for Functions: TLS 1.2+, public blob access disabled.
- Frontend never embeds SQL credentials — only server-side `BACKEND_API_BASE_URL`.
- API routes on Next.js proxy to the Function App (browser talks to same origin).

## Monitoring

- Application Insights + Log Analytics for Web App and Function App.
- Diagnostic settings forward HTTP / Function logs for incident response.

## Post-deploy checklist

- [ ] `terraform.tfvars` not committed
- [ ] Function public access is Disabled after deploy
- [ ] SQL not open to the entire Internet
- [ ] Rotate SQL password if it appeared in chat/screenshares
- [ ] Review Azure RBAC on the resource group
- [ ] Remember: VPN Gateway public IP is **ops**, not an application URL

## Cost / blast-radius note

VPN Gateway (`VpnGw1`) and Elastic Premium Function plans incur ongoing cost. Run `terraform destroy` when the evaluation is finished.
