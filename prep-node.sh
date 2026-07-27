#!/bin/bash
set -euo pipefail

echo "=== Preparing RHEL 9 node for K3s + Keepalived ==="

sudo dnf update -y
sudo dnf install -y curl iptables iproute container-selinux selinux-policy \
    policycoreutils firewalld keepalived

    # SELinux
    if ls /root/k3s-selinux-*.el9.noarch.rpm 1>/dev/null 2>&1; then
        sudo dnf install -y /root/k3s-selinux-*.el9.noarch.rpm
        fi

        sudo swapoff -a
        sudo sed -i '/ swap / s/^/#/' /etc/fstab

        # Firewall rules
        sudo systemctl enable --now firewalld
        sudo firewall-cmd --permanent --add-port=6443/tcp
        sudo firewall-cmd --permanent --add-port=80/tcp
        sudo firewall-cmd --permanent --add-port=443/tcp
        sudo firewall-cmd --permanent --add-port=8472/udp
        sudo firewall-cmd --permanent --add-port=10250/tcp
        sudo firewall-cmd --permanent --add-port=2379-2380/tcp
        sudo firewall-cmd --permanent --add-port=7946/tcp
        sudo firewall-cmd --permanent --add-port=7946/udp
        sudo firewall-cmd --permanent --add-protocol=112          # VRRP (Keepalived)
        sudo firewall-cmd --permanent --zone=trusted --add-source=10.42.0.0/16
        sudo firewall-cmd --permanent --zone=trusted --add-source=10.43.0.0/16
        sudo firewall-cmd --reload

        # Dummy route if needed
        if ! ip route | grep -q default; then
            sudo ip link add dummy0 type dummy || true
                sudo ip link set dummy0 up || true
                    sudo ip addr add 203.0.113.254/31 dev dummy0 || true
                        sudo ip route add default via 203.0.113.255 dev dummy0 metric 1000 || true
                        fi

                        sudo cp /root/k3s /usr/local/bin/k3s 2>/dev/null || true
                        sudo chmod +x /usr/local/bin/k3s
                        cp /root/install.sh \~/install.sh && chmod +x \~/install.sh

                        sudo mkdir -p /var/lib/rancher/k3s/agent/images
                        cp /root/k3s-airgap-images-amd64.tar.zst /var/lib/rancher/k3s/agent/images/ 2>/dev/null || true

                        echo "Node prepared."