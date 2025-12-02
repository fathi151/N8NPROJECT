# sre-n8n - Service n8n Automatisé via ArgoCD

## Structure du Projet

```
sre-n8n/
├── apps/
│   ├── charts/
│   │   └── n8n/
│   │       ├── Chart.yaml           # Définition du chart Helm
│   │       ├── values.yaml          # Valeurs par défaut
│   │       └── templates/
│   │           ├── _helpers.tpl     # Fonctions helper
│   │           ├── deployment.yaml  # Déploiement Kubernetes
│   │           ├── service.yaml     # Service Kubernetes
│   │           ├── ingress.yaml     # Ingress (optionnel)
│   │           └── pvc.yaml         # PersistentVolumeClaim
│   └── tenants/
│       └── n8n/
│           └── values.yaml          # Configuration du tenant
├── pillars/
│   └── n8n/
│       └── init.sls                 # Configuration pillar Salt
├── states/
│   └── n8n/
│       ├── init.sls                 # Point d'entrée state
│       ├── install.sls              # Installation du service
│       ├── config.sls               # Configuration du service
│       ├── defaults.yaml            # Valeurs par défaut
│       └── map.jinja                # Mapping des variables
└── README.md                        # Cette documentation
```

## Déploiement Automatisé via ArgoCD

### ApplicationSet
Le fichier `sre-ops/apps/applicationsets/n8n-app.yaml` configure ArgoCD pour :
1. Scanner automatiquement les tenants dans `apps/tenants/*`
2. Déployer le chart Helm depuis `apps/charts/n8n`
3. Appliquer les values spécifiques de chaque tenant
4. Créer automatiquement les namespaces

### Workflow
```
GitLab Repo (fathiproj.git)
       │
       ▼
ArgoCD ApplicationSet
       │
       ├── Détecte apps/tenants/n8n/
       │
       ▼
Déploie Chart Helm → Namespace core-n8n
```

## Utilisation Salt

### Appliquer le state sur un minion
```bash
# Appliquer le state n8n
salt 'minion-name' state.apply n8n

# Appliquer uniquement l'installation
salt 'minion-name' state.apply n8n.install

# Appliquer uniquement la configuration
salt 'minion-name' state.apply n8n.config
```

### Configuration Pillar
Le pillar `pillars/n8n/init.sls` doit être référencé dans le `top.sls` du Salt Master :

```yaml
# /srv/pillar/top.sls
base:
  'minion-pattern':
    - n8n
```

### Configuration State
Le state `states/n8n/` doit être référencé dans le `top.sls` des states :

```yaml
# /srv/salt/top.sls
base:
  'minion-pattern':
    - n8n
```

## Ajouter un Nouveau Tenant

1. Créer un dossier dans `apps/tenants/` :
```bash
mkdir -p apps/tenants/nouveau-tenant
```

2. Créer le fichier `values.yaml` avec la configuration :
```yaml
# apps/tenants/nouveau-tenant/values.yaml
service:
  type: NodePort
  port: 5678
  nodePort: 30679

resources:
  limits:
    cpu: 500m
    memory: 512Mi

env:
  GENERIC_TIMEZONE: "Europe/Paris"
  N8N_ENCRYPTION_KEY: "unique-key-for-tenant"
```

3. ArgoCD détectera automatiquement le nouveau tenant et le déploiera.

## Variables Importantes

| Variable | Description | Défaut |
|----------|-------------|--------|
| `n8n.namespace` | Namespace Kubernetes | `core-n8n` |
| `n8n.service_type` | Type de service | `ClusterIP` |
| `n8n.service_port` | Port du service | `5678` |
| `n8n.local.enabled` | Mode développement local | `false` |
| `n8n.database.type` | Type de base de données | `sqlite` |

## Accès au Service

### Mode Local (NodePort)
```bash
# Obtenir l'IP du node
kubectl get nodes -o wide

# Accéder à n8n
http://<NODE_IP>:30678
```

### Mode Production
Le service est accessible via le LoadBalancer ou l'Ingress configuré.

## Dépendances

- ArgoCD installé et configuré (via `sre-ops/states/argocd`)
- K3s/Kubernetes cluster opérationnel
- Accès au repository GitLab
