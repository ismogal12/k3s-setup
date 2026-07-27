
# K3s Air-Gapped HA Deployment
### Quick Start + Full Documentation
**RHEL 9 | VMware | MetalLB + Keepalived + Traefik**

---

## Quick Start (5 Minutes)

```bash
# 1. Go to the deployment directory
cd \~/k3s-airgap-deploy

# 2. Make scripts executable
chmod +x *.sh

# 3. Edit these variables in the scripts:
#    - MASTERS=(...)
#    - VIP=10.0.0.100
#    - K3S_TOKEN=...
#    - CLUSTER_DOMAIN=k3s.example.gov
#    - METALLB_RANGE=10.0.0.200-10.0.0.210

# 4. Run the full deployment
./deploy-k3s.sh

# 5. Verify
./verify-cluster.sh

# 6. Deploy test application
kubectl apply -f manifests/traefik-config.yaml
kubectl apply -f manifests/whoami.yaml
kubectl apply -f manifests/wildcard-ingress.yaml

# 7. Create TLS secret (Org CA)
kubectl create secret tls wildcard-apps-tls \
  --cert=fullchain.pem \
    --key=privkey.pem