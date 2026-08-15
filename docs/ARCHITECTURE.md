# Architecture

See [DEPLOYMENT.md](DEPLOYMENT.md) for how to deploy. This document explains **what** is built and **why**.

## Topology

```text
                    Internet users
                          |
                          v
                 Frontend Web App (Next.js)
                 Frontend Spoke 10.1.0.0/16
                          |
              (VNet integration + Private DNS)
                          |
                          v
              Hub shared subnet Private Endpoint
              (Function App sites PE)
                          |
                          v
              Function App (Python APIs)
              Backend Spoke VNet integration
                          |
                          v
              Azure SQL Private Endpoint
              (Backend Spoke PE subnet)
```

```text
        Hub 10.0.0.0/16  <--- peering --->  Frontend Spoke
             |           <--- peering --->  Backend Spoke
             |
        VPN Gateway (ops / hybrid path)
```

## Why Function PE is in the Hub

Azure VNet peering is **not transitive**. With **spoke↔hub only** (no spoke↔spoke), the Frontend Spoke cannot reach a Private Endpoint that lives only in the Backend Spoke.

So the Function App **Private Endpoint NIC is placed in Hub `snet-hub-shared`**. The Frontend Web App (peered to Hub) reaches that PE. The Function App still uses **Backend Spoke** for VNet integration and talks to **SQL PE in the Backend Spoke**.

## Peering rule

- **Allowed:** Hub ↔ Frontend, Hub ↔ Backend (both directions).
- **Forbidden:** Frontend Spoke ↔ Backend Spoke direct peering.
- Hub side: `allow_gateway_transit = true`.
- Spoke side: `use_remote_gateways = true` so spokes can use the Hub VPN Gateway (after gateway exists).

## CIDR plan

| Network | CIDR | Subnets |
|---------|------|---------|
| Hub | `10.0.0.0/16` | `GatewaySubnet` `10.0.0.0/27`, `snet-hub-shared` `10.0.1.0/24` |
| Frontend Spoke | `10.1.0.0/16` | `snet-frontend-app` `10.1.1.0/24`, `snet-frontend-pe` `10.1.2.0/24` |
| Backend Spoke | `10.2.0.0/16` | `snet-func-integration` `10.2.1.0/24`, `snet-backend-pe` `10.2.2.0/24` |

## Components

| Component | Role |
|-----------|------|
| Hub VNet + VPN Gateway | Shared connectivity; VPN ops path |
| Frontend Spoke | Next.js Web App VNet integration |
| Backend Spoke | Function VNet integration + SQL private endpoint |
| Private DNS | `privatelink.azurewebsites.net` + `privatelink.database.windows.net` linked to all three VNets |
| Monitoring | Log Analytics + Application Insights + diagnostic settings |

## Request path (runtime)

1. Browser → public Frontend Web App HTTPS.
2. Browser → Next.js route handlers (`/api/health`, etc.) on the Web App.
3. Web App server-side fetch → `https://<function>.azurewebsites.net/api/...`.
4. Private DNS resolves hostname → Hub PE IP.
5. Function executes Python handler → Azure SQL via SQL PE.

## API surface

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/api/health` | Function liveness |
| GET | `/api/database` | SQL connectivity check |
| GET | `/api/appinfo` | App metadata |
| GET | `/api/time` | UTC server time |
