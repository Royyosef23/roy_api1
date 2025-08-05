# Azure Cost Analysis - Weather API Project

## הערכת עלויות לפרויקט (חודשית)

### הגדרה חסכונית (20-30$ לחודש)

#### Azure Kubernetes Service (AKS)

- **Control Plane**: FREE
- **Node Pool**: 1x Standard_B1s
  - CPU: 1 vCore
  - RAM: 1 GB
  - Storage: 4 GB Premium SSD
  - **עלות**: ~15-20$ לחודש

#### Azure Container Registry

- **Basic SKU**: 10 GB storage included
- **עלות**: ~5$ לחודש

#### Log Analytics Workspace

- **Free Tier**: 500 MB/day included
- **עלות**: FREE (עד הגבלה)

#### Networking

- **Load Balancer**: Standard SKU
- **עלות**: ~2-3$ לחודש (traffic dependent)

#### Storage

- **Managed Disks**: Premium SSD 4GB
- **עלות**: ~1$ לחודש

### סה"כ הערכת עלות: 23-29$ לחודש

---

## אמצעי בטיחות לעלויות

### 1. Resource Limits

```yaml
# כל pod מוגבל ל:
resources:
  requests:
    memory: "64Mi"
    cpu: "50m"
  limits:
    memory: "128Mi"
    cpu: "100m"
```

### 2. Auto-scaling Limits

```yaml
# HPA מוגבל ל:
minReplicas: 1
maxReplicas: 2 # מקסימום 2 pods
```

### 3. VM Size Constraints

```hcl
# רק VM קטן:
vm_size = "Standard_B1s"  # הזול ביותר
```

### 4. Log Analytics

```hcl
# Free tier בלבד:
sku = "Free"
retention_in_days = 7
```

---

## אזהרות עלויות

### אל תשנה את הערכים הבאים ללא בדיקה:

**maxReplicas > 2** - יכול לגרום לזינוק עלויות
**vm_size** גדול יותר - פי 2-5 יותר יקר
**availability_zones** - עלות נוספת
**Log Analytics PerGB2018** - יכול להיות יקר מאוד

### בדיקת עלויות לפני deployment:

```powershell
# Terraform cost estimation
terraform plan -out=plan.tfplan
terraform show -json plan.tfplan | jq '.resource_changes'

# Azure cost calculator
# https://azure.microsoft.com/en-us/pricing/calculator/
```

---

## Monitoring עלויות

### 1. Azure Cost Management

- הגדר budget alerts ב-30$ לחודש
- קבל התראות ב-80% מהתקציב

### 2. Daily Cost Checks

```powershell
# בדיקת עלויות יومית
az consumption usage list --top 5
```

### 3. Resource Usage Monitoring

```bash
# בדיקת שימוש ב-resources
kubectl top nodes
kubectl top pods -n weather-api
```

---

## Cost Optimization Tips

### 1. זמני הרצה

- השבת הסביבה בלילות: `kubectl scale deployment weather-api --replicas=0`
- הפעל שוב בבוקר: `kubectl scale deployment weather-api --replicas=1`

### 2. Resource Right-sizing

```bash
# בדוק שימוש בפועל
kubectl describe pod -n weather-api | grep -A 10 Resources
```

### 3. Storage Optimization

- השתמש ב-Standard SSD במקום Premium
- נקה logs ישנים אוטומטית

### 4. Network Costs

- השתמש ב-Internal Load Balancer כשאפשר
- הגבל ingress traffic

---

## Emergency Cost Controls

### אם העלויות עולות:

1. **Immediate Actions**:

```bash
# עצור את כל הpods
kubectl scale deployment weather-api --replicas=0 -n weather-api

# מחק את הLoad Balancer
kubectl delete service weather-api-service -n weather-api
```

2. **Terraform Destroy**:

```powershell
cd terraform
terraform destroy -auto-approve
```

3. **Manual Resource Cleanup**:

```bash
# מחק resource group
az group delete --name roy-devops-learning-rg --yes --no-wait
```

---

## בדיקה לפני הפעלה

### חובה לבדוק:

- [ ] VM size הוא Standard_B1s בלבד
- [ ] maxReplicas <= 2
- [ ] Log Analytics על Free tier
- [ ] אין availability zones
- [ ] resource limits מוגדרים

### ריצת בדיקה:

```powershell
# בדיקת terraform plan
.\scripts\aks-deploy.ps1 -Action plan

# רק אם הערכת העלות נראית סבירה - deploy
.\scripts\aks-deploy.ps1 -Action infra
```

**זכור: תמיד אפשר לעצור ולמחוק הכל אם העלויות עולות!**
