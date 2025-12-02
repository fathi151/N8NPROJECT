#!jinja|yaml
# -*- coding: utf-8 -*-
# vim: ft=yaml
---
# n8n service pillar configuration

n8n:
  # Namespace for n8n deployment
  namespace: core-n8n
  
  # Service configuration
  service_type: ClusterIP
  service_port: 5678
  
  # Image configuration
  image:
    repository: n8nio/n8n
    tag: latest
    pull_policy: IfNotPresent
  
  # Resource limits
  resources:
    limits:
      cpu: 1000m
      memory: 1024Mi
    requests:
      cpu: 100m
      memory: 256Mi
  
  # Persistence
  persistence:
    enabled: true
    size: 5Gi
    storage_class: ""
  
  # Database configuration
  database:
    type: sqlite
    # PostgreSQL settings (uncomment to use)
    # postgresdb:
    #   host: "postgres.core-database.svc.cluster.local"
    #   port: 5432
    #   database: "n8n"
    #   user: "n8n"
    #   password: "changeme"
  
  # Environment
  timezone: UTC
  encryption_key: ""  # Set in production
  
  # ArgoCD integration
  argocd:
    enabled: true
    project: tenants
    repo_url: "http://gitlab.services.core.sb.eu.ifriqya.cloud/fmaddeh/fathiproj.git"
    target_revision: master
    apps_path: apps/charts/n8n
    tenants_path: apps/tenants/n8n
  
  # Local development settings
  local:
    enabled: true  # Enable local mode
    service_type: NodePort
    service_nodeport: 30678
