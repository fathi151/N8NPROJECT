# -*- coding: utf-8 -*-
# vim: ft=yaml

{% from "n8n/map.jinja" import n8n with context %}

# Ensure n8n namespace exists
create-n8n-namespace:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl create namespace {{ n8n.namespace }} --dry-run=client -o yaml | kubectl apply -f -
    - unless: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl get ns {{ n8n.namespace }}

# Install Helm if not present
ensure-helm-installed:
  cmd.run:
    - name: |
        curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
    - unless: which helm

# Wait for ArgoCD to be ready before deploying n8n
wait-argocd-ready:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s
    - require:
      - cmd: create-n8n-namespace

# Apply n8n ApplicationSet to ArgoCD
deploy-n8n-applicationset:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl apply -f /srv/salt/argocd/apps/applicationsets/n8n-app.yaml
    - require:
      - cmd: wait-argocd-ready
    - onlyif: test -f /srv/salt/argocd/apps/applicationsets/n8n-app.yaml

# Display n8n installation info
n8n-install-info:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        echo "=== n8n Installation Status ==="
        echo ""
        echo "Namespace: {{ n8n.namespace }}"
        echo "Service Type: {{ n8n.service_type }}"
        echo "Service Port: {{ n8n.service_port }}"
        echo ""
        echo "Check deployment status with:"
        echo "  kubectl get pods -n {{ n8n.namespace }}"
        echo "  kubectl get svc -n {{ n8n.namespace }}"
    - require:
      - cmd: deploy-n8n-applicationset
