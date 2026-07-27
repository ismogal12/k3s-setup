#!/bin/bash
set -euo pipefail

# ============== CONFIGURATION ==============
MASTERS=("10.0.0.11" "10.0.0.12" "10.0.0.13")
PRIORITIES=(100 90 80)                 # Higher = more preferred
INTERFACE="eth0"                       # Change to your interface name
VIP="10.0.0.100"                       # API Virtual IP
AUTH_PASS="k3s-api-secret-2026"
# ==========================================

echo "=== Configuring Keepalived VIP on Masters ==="

for i in "${!MASTERS[@]}"; do
    ip=${MASTERS[$i]}
        prio=${PRIORITIES[$i]}
            state="BACKUP"
                if [ $i -eq 0 ]; then state="MASTER"; fi

                    echo "Configuring $ip (priority $prio, state $state)..."

                        ssh -o StrictHostKeyChecking=no "$ip" "
                            sudo tee /etc/keepalived/keepalived.conf > /dev/null <<EOF
                            global_defs {
                                router_id K3S_API
                                }

                                vrrp_instance VI_API {
                                    state $state
                                        interface $INTERFACE
                                            virtual_router_id 51
                                                priority $prio
                                                    advert_int 1
                                                        authentication {
                                                                auth_type PASS
                                                                        auth_pass $AUTH_PASS
                                                                            }
                                                                                virtual_ipaddress {
                                                                                        $VIP
                                                                                            }
                                                                                            }
                                                                                            EOF

                                                                                                sudo systemctl enable --now keepalived
                                                                                                    sudo systemctl restart keepalived
                                                                                                        "

                                                                                                        done

                                                                                                        echo "Keepalived VIP $VIP configured on all masters."
                                                                                                        echo "Check with: ip addr show $INTERFACE | grep $VIP"