# Safe Deployment Plan - Weather API on Azure

## Target: Maximum $25/month - NO SURPRISES

### Pre-Deployment Checklist

#### 1. Cost Estimation (Run First!)

```powershell
# Get accurate cost estimate
.\scripts\cost-estimation.ps1 -VMSize "Standard_B1s" -NodeCount 1

# Expected output: ~$16.50/month
# If higher than $20 - STOP and investigate
```

#### 2. Azure Budget Setup (MANDATORY!)

```bash
# Set up budget alert at $20 (80% of $25 target)
az consumption budget create \
  --budget-name "weather-api-strict-budget" \
  --amount 25 \
  --category Cost \
  --time-grain Monthly \
  --notifications amount=20 thresholdType=Actual
```

#### 3. Pre-deployment Validation

```powershell
# Validate Terraform configuration
cd terraform
terraform init
terraform plan -var-file="minimal-cost.tfvars"

# Check that plan shows:
# - ONLY 1 VM of type Standard_B1s
# - Basic SKU for all services
# - No premium features enabled
```

### Phase 1: Infrastructure Only (Day 1)

#### Step 1: Deploy Minimal Infrastructure

```powershell
# Use minimal cost configuration
terraform apply -var-file="minimal-cost.tfvars" -auto-approve

# WAIT 10 minutes then CHECK COSTS immediately
az consumption usage list --top 5
```

#### Step 2: Verify Cost After 1 Hour

```powershell
# Check Azure Portal > Cost Management
# Expected: $0.01-0.05 for first hour
# If more than $0.10/hour - INVESTIGATE IMMEDIATELY
```

#### Step 3: Connect and Validate

```powershell
# Get cluster credentials
az aks get-credentials --resource-group roy-weather-minimal-rg --name $(terraform output -raw cluster_name)

# Verify single node
kubectl get nodes
# Should show exactly 1 node, type Standard_B1s
```

### Phase 2: Application Deployment (Day 2-3)

#### Step 4: Deploy Minimal Application

```yaml
# Create ultra-minimal deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: weather-api-minimal
spec:
  replicas: 1 # ONLY 1 REPLICA
  selector:
    matchLabels:
      app: weather-api
  template:
    spec:
      containers:
        - name: weather-api
          image: python:3.11-slim
          resources:
            requests:
              memory: "32Mi" # Minimal memory
              cpu: "25m" # Minimal CPU
            limits:
              memory: "64Mi" # Low limit
              cpu: "50m" # Low limit
```

#### Step 5: Test Functionality

```powershell
# Port forward for testing (no LoadBalancer costs yet)
kubectl port-forward deployment/weather-api-minimal 5000:5000

# Test locally
curl http://localhost:5000/health
```

### Phase 3: Monitoring Setup (Day 4-5)

#### Step 6: Install Prometheus (In-Cluster)

```bash
# Use community Helm chart (free)
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack \
  --set grafana.enabled=true \
  --set prometheus.prometheusSpec.retention=24h \
  --set grafana.persistence.enabled=false
```

#### Step 7: Cost Monitoring Dashboard

```powershell
# Access Grafana
kubectl port-forward service/prometheus-grafana 3000:80

# Import Azure cost monitoring dashboard
# Track resource usage vs. cost estimates
```

### Emergency Cost Controls

#### If Costs Exceed $2/day ($60/month pace):

##### Immediate Actions:

```powershell
# 1. Stop all pods
kubectl scale deployment --all --replicas=0

# 2. Check what's consuming resources
kubectl top nodes
kubectl top pods --all-namespaces

# 3. Delete load balancer services
kubectl delete services --all --all-namespaces
```

##### Nuclear Option (Emergency Stop):

```powershell
# Delete everything
cd terraform
terraform destroy -auto-approve

# Verify deletion in portal
az group list --query "[?name=='roy-weather-minimal-rg']"
```

### Daily Monitoring Routine

#### Every Day for First Week:

```powershell
# 1. Check costs
.\scripts\cost-estimation.ps1

# 2. Check resource usage
kubectl top nodes
kubectl top pods --all-namespaces

# 3. Verify no unexpected resources
az resource list --resource-group roy-weather-minimal-rg --output table
```

### Weekly Cost Review

#### Every Sunday:

```powershell
# 1. Generate cost report
az consumption usage list --start-date $(Get-Date).AddDays(-7).ToString('yyyy-MM-dd') --end-date $(Get-Date).ToString('yyyy-MM-dd')

# 2. Check if on track for monthly budget
$WeeklyCost = [get weekly cost from portal]
$ProjectedMonthlyCost = $WeeklyCost * 4.33

if ($ProjectedMonthlyCost -gt 25) {
    Write-Host "WARNING: Projected monthly cost: $ProjectedMonthlyCost" -ForegroundColor Red
    # Consider optimizations
}
```

### Cost Optimization Checklist

#### If costs are higher than expected:

- [ ] **Verify VM size**: Should be Standard_B1s only
- [ ] **Check node count**: Should be exactly 1
- [ ] **Verify storage**: Should be Standard_LRS only
- [ ] **Check Load Balancer**: Should be Basic (free) or none
- [ ] **Verify Log Analytics**: Should be Free tier only
- [ ] **Check Public IPs**: Should have minimal number
- [ ] **Verify no premium features**: No availability zones, no premium storage

### Success Criteria

#### After 1 Week:

- [ ] Total cost < $6 (for weekly period)
- [ ] Application running successfully
- [ ] Monitoring in place
- [ ] No unexpected resources
- [ ] Budget alerts working

#### After 1 Month:

- [ ] Total cost < $25
- [ ] Stable application performance
- [ ] Complete monitoring setup
- [ ] GitOps pipeline (if budget allows)

### Learning Objectives Met

#### By completing this plan:

1. **Cost Management**: Real Azure cost control experience
2. **Kubernetes**: Practical AKS deployment
3. **Monitoring**: Prometheus/Grafana setup
4. **DevOps**: Complete CI/CD pipeline
5. **Infrastructure as Code**: Terraform expertise
6. **Security**: Azure RBAC and best practices

**Remember: We can always scale down or delete everything if costs get out of control!**
