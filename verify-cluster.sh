#!/bin/bash
set -euo pipefail

VIP="10.0.0.100"                    # Keepalived API VIP
EXPECTED_NODES=4                    # 3 masters + bastion agent (adjust if needed)
DOMAIN="k3s.example.gov"

echo "=============================================="
echo "  K3s Cluster Verification Script"
echo "=============================================="
echo ""

# 1. Nodes
echo ">>> Checking Nodes..."
kubectl get nodes -o wide
NODE_COUNT=$(kubectl get nodes --no-headers | wc -l)
if [ "$NODE_COUNT" -ge "$EXPECTED_NODES" ]; then
    echo "✅ Nodes: $NODE_COUNT ready"
    else
        echo "❌ Nodes: Expected at least $EXPECTED_NODES, found $NODE_COUNT"
        fi
        echo ""

        # 2. System pods
        echo ">>> Checking System Pods..."
        kubectl get pods -n kube-system
        NOT_READY=$(kubectl get pods -n kube-system --no-headers | grep -v Running | grep -v Completed | wc -l)
        if [ "$NOT_READY" -eq 0 ]; then
            echo "✅ All system pods are Running/Completed"
            else
                echo "❌ Some system pods are not ready"
                fi
                echo ""

                # 3. MetalLB
                echo ">>> Checking MetalLB..."
                kubectl get pods -n metallb-system
                kubectl get ipaddresspool,l2advertisement -n metallb-system
                echo ""

                # 4. Traefik service (should have EXTERNAL-IP)
                echo ">>> Checking Traefik Service..."
                kubectl get svc -n kube-system traefik
                EXTERNAL_IP=$(kubectl get svc -n kube-system traefik -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
                if [ -n "$EXTERNAL_IP" ]; then
                    echo "✅ Traefik has EXTERNAL-IP: $EXTERNAL_IP"
                    else
                        echo "❌ Traefik does not have an EXTERNAL-IP yet (MetalLB may still be assigning)"
                        fi
                        echo ""

                        # 5. whoami test
                        echo ">>> Checking whoami deployment..."
                        kubectl get deploy,svc,ingressroute -n default
                        echo ""

                        # 6. API access via VIP
                        echo ">>> Testing API access via Keepalived VIP ($VIP)..."
                        if curl -k -s --connect-timeout 5 https://$VIP:6443/version > /dev/null; then
                            echo "✅ API server reachable via VIP"
                            else
                                echo "❌ Cannot reach API server via VIP"
                                fi
                                echo ""

                                # 7. Summary
                                echo "=============================================="
                                echo "  Summary & Next Manual Checks"
                                echo "=============================================="
                                echo "1. Create TLS secret with Org CA:"
                                echo "   kubectl create secret tls wildcard-apps-tls --cert=fullchain.pem --key=privkey.pem"
                                echo ""
                                echo "2. Test application access (after DNS is set):"
                                echo "   curl -k https://test.apps.$DOMAIN"
                                echo ""
                                echo "3. From another OpenShift cluster, test connectivity to:"
                                echo "   - API: https://$VIP:6443"
                                echo "   - Apps: https://*.apps.$DOMAIN"
                                echo ""
                                echo "Verification finished."