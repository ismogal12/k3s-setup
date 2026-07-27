#!/bin/bash
set -euo pipefail

# ============== CONFIGURATION ==============
MASTERS=("10.0.0.11" "10.0.0.12" "10.0.0.13")
VIP="10.0.0.100"                         # Keepalived API VIP
K3S_TOKEN="SuperSecretTokenChangeMe2026"
CLUSTER_DOMAIN="k3s.example.gov"
METALLB_RANGE="10.0.0.200-10.0.0.210"
# ==========================================

echo "=== K3s HA + MetalLB + Keepalived Deployment ==="

run_remote() {
    ssh -o StrictHostKeyChecking=no "$1" "$@"
    }

    # 1. Prepare nodes
    echo "Preparing nodes..."
    for ip in "${MASTERS[@]}"; do
        scp -o StrictHostKeyChecking=no prepare-node.sh files/* "$ip":/root/
            run_remote "$ip" "bash /root/prepare-node.sh"
            done
            bash prepare-node.sh

            # 2. Deploy First Master (with VIP in tls-san)
            echo "Deploying First Master (${MASTERS[0]})..."
            ssh "${MASTERS[0]}" "
            export INSTALL_K3S_SKIP_DOWNLOAD=true
            export K3S_TOKEN=$K3S_TOKEN
            /root/install.sh server \
                --cluster-init \
                    --tls-san=$VIP \
                        --cluster-dns 10.43.0.10 \
                            --cluster-domain $CLUSTER_DOMAIN \
                                --write-kubeconfig-mode 644
                                "

                                # 3. Join remaining masters
                                for ((i=1; i<${#MASTERS[@]}; i++)); do
                                    ip=${MASTERS[$i]}
                                        echo "Joining Master $ip..."
                                            ssh "$ip" "
                                                export INSTALL_K3S_SKIP_DOWNLOAD=true
                                                    export K3S_TOKEN=$K3S_TOKEN
                                                        export K3S_URL=https://$VIP:6443
                                                            /root/install.sh server --server https://$VIP:6443 --tls-san=$VIP
                                                                "
                                                                done

                                                                # 4. Setup Keepalived VIP
                                                                bash setup-keepalived.sh

                                                                # 5. Join Bastion as Agent (optional)
                                                                echo "Joining Bastion as Agent..."
                                                                export INSTALL_K3S_SKIP_DOWNLOAD=true
                                                                export K3S_TOKEN=$K3S_TOKEN
                                                                export K3S_URL=https://$VIP:6443
                                                                \~/install.sh agent

                                                                # 6. Kubeconfig pointing to VIP
                                                                mkdir -p \~/.kube
                                                                scp "${MASTERS[0]}":/etc/rancher/k3s/k3s.yaml \~/.kube/config
                                                                sed -i "s|https://127.0.0.1:6443|https://$VIP:6443|" \~/.kube/config
                                                                chmod 600 \~/.kube/config

                                                                # 7. Install MetalLB
                                                                bash setup-metallb.sh

                                                                echo "=== DEPLOYMENT COMPLETE ==="
                                                                echo ""
                                                                kubectl get nodes
                                                                echo ""
                                                                echo "API access (kubectl): https://$VIP:6443"
                                                                echo "Application traffic : MetalLB range $METALLB_RANGE"
                                                                echo ""
                                                                echo "Next steps:"
                                                                echo "1. Create wildcard DNS: *.apps.$CLUSTER_DOMAIN → one MetalLB IP (e.g. 10.0.0.200)"
                                                                echo "2. kubectl create secret tls wildcard-apps-tls --cert=fullchain.pem --key=privkey.pem"
                                                                echo "3. Apply Traefik config + wildcard IngressRoute"