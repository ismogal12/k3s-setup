#!/bin/bash
set -euo pipefail

echo "=== Installing MetalLB ==="

# In air-gap: transfer the file first
# kubectl apply -f /root/metallb-native.yaml

kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.9/config/manifests/metallb-native.yaml

kubectl wait --namespace metallb-system \
  --for=condition=ready pod \
    --selector=app=metallb \
      --timeout=120s

      cat <<EOF | kubectl apply -f -
      apiVersion: metallb.io/v1beta1
      kind: IPAddressPool
      metadata:
        name: default-pool
          namespace: metallb-system
          spec:
            addresses:
              - 10.0.0.200-10.0.0.210
              ---
              apiVersion: metallb.io/v1beta1
              kind: L2Advertisement
              metadata:
                name: default
                  namespace: metallb-system
                  spec:
                    ipAddressPools:
                      - default-pool
                      EOF

                      echo "MetalLB ready."