# -*- coding: utf-8 -*-
# vim: ft=yaml

{% from "n8n/map.jinja" import n8n with context %}
{% set local_mode = salt['pillar.get']('n8n:local:enabled', False) %}

# Configure n8n service exposure
configure-n8n-service:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        {% if local_mode %}
        # Local mode - expose via NodePort
        kubectl patch svc n8n -n {{ n8n.namespace }} \
          -p '{"spec": {"type": "NodePort", "ports": [{"port": {{ n8n.service_port }}, "nodePort": {{ n8n.local.service_nodeport | default(30678) }}}]}}'
        {% else %}
        # Production mode - use configured service type
        kubectl patch svc n8n -n {{ n8n.namespace }} \
          -p '{"spec": {"type": "{{ n8n.service_type }}"}}'
        {% endif %}
    - onlyif: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl get svc n8n -n {{ n8n.namespace }}

# Wait for n8n deployment to be ready
wait-n8n-ready:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=n8n -n {{ n8n.namespace }} --timeout=300s
    - require:
      - cmd: configure-n8n-service

# Display n8n access info
n8n-access-info:
  cmd.run:
    - name: |
        export KUBECONFIG=${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}
        echo "=== n8n Configured ==="
        echo ""
        {% if local_mode %}
        NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
        echo "Access n8n (local mode):"
        echo "  http://${NODE_IP}:{{ n8n.local.service_nodeport | default(30678) }}"
        {% else %}
        echo "Access n8n at the configured service endpoint"
        kubectl get svc n8n -n {{ n8n.namespace }}
        {% endif %}
    - require:
      - cmd: wait-n8n-ready
