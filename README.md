# WebAppAuto Frappe v16 Suite

Image Docker multi-applications **Frappe v16** et configuration **Docker Compose** prête pour déploiement multi-tenant derrière Traefik (SSL Let's Encrypt).

## Applications incluses

| Application | Branche | Rôle |
| :--- | :--- | :--- |
| **Frappe Framework** | `version-16` | Socle low-code, API REST, RBAC, multi-tenant |
| **ERPNext** | `version-16` | Devis, contrats, facturation, comptabilité, projets |
| **Frappe HR (`hrms`)** | `version-16` | Employés, congés, absences, notes de frais |
| **Frappe Telephony** | `develop` | Dépendance requise par Helpdesk |
| **Frappe CRM** | `version-16` | Pipeline commercial, leads, opportunités |
| **Frappe Helpdesk** | `version-16` | Support client par tickets, SLA, base de connaissances |
| **Frappe Insights** | `version-3` | BI et tableaux de bord multi-sources |

## Construction automatique de l'image

Le workflow `.github/workflows/build-image.yml` compile l'image à partir du `Containerfile` officiel `frappe/frappe_docker` et publie `ghcr.io/melloul/webappauto-frappe:v16`.

## Déploiement

1. Copier `.env.example` en `.env` et renseigner des mots de passe forts (`DB_PASSWORD`, `ADMIN_PASSWORD`) ainsi que `SITE_NAME`.
2. Vérifier que le réseau externe `traefik_default` existe sur l'hôte.
3. Lancer :

```bash
docker compose up -d
```

## Ajout d'un nouveau site tenant (Multi-Tenant)

```bash
docker compose exec backend bench new-site erp.nouveau-client.be \
  --mariadb-user-host-login-scope='%' \
  --admin-password="<MOT_DE_PASSE>" \
  --db-root-username=root \
  --db-root-password="<DB_PASSWORD>" \
  --install-app erpnext \
  --install-app hrms
```

Puis ajouter le domaine dans la règle `Host(...)` Traefik du service `frontend`.
