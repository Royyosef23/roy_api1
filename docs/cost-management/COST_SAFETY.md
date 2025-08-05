# מדריך בטיחות עלויות - COST SAFETY GUIDE

## צעדים חובה לפני פריסה

### 1. בדיקת תצורת עלויות

```powershell
# בדיקת הגדרות עלויות
.\scripts\aks-deploy.ps1 -Action cost-check

# בדיקת terraform plan
.\scripts\aks-deploy.ps1 -Action plan
```

### 2. הגדרת Azure Budget Alerts

```bash
# הגדרת התראת budget ב-30$ לחודש
az consumption budget create \
  --budget-name "weather-api-budget" \
  --amount 30 \
  --category Cost \
  --time-grain Monthly \
  --time-period-start 2025-08-01 \
  --time-period-end 2026-08-01
```

### 3. הגדרת Cost Management

- היכנס ל-Azure Portal
- עבר ל-Cost Management + Billing
- הגדר alerts ב-25$ ו-30$

## תצורה בטוחה - VERIFIED SETTINGS

### Terraform Variables (terraform/variables.tf)

```hcl
node_count = 1               # רק 1 node
vm_size = "Standard_B1s"     # הזול ביותר
```

### Kubernetes Resources (k8s/deployment.yaml)

```yaml
replicas: 1 # רק 1 replica
resources:
  requests:
    memory: "64Mi" # זכרון מינימלי
    cpu: "50m" # CPU מינימלי
  limits:
    memory: "128Mi" # הגבלת זכרון
    cpu: "100m" # הגבלת CPU
```

### HPA Settings (k8s/hpa.yaml)

```yaml
minReplicas: 1 # מינימום 1
maxReplicas: 2 # מקסימום 2 (לא יותר!)
averageUtilization: 80 # threshold גבוה
```

### Log Analytics (terraform/main.tf)

```hcl
sku = "Free"                 # Free tier
retention_in_days = 7        # מינימום retention
```

## סדר פעולות מומלץ

### שלב 1: הכנה (בלי עלויות)

```powershell
# 1. בדיקת עלויות
.\scripts\aks-deploy.ps1 -Action cost-check

# 2. terraform plan (בלי apply)
.\scripts\aks-deploy.ps1 -Action plan

# 3. בדיקה שהכל נראה תקין
```

### שלב 2: פריסה זהירה (עם עלויות)

```powershell
# 4. פריסת infrastructure בלבד
.\scripts\aks-deploy.ps1 -Action infra

# 5. בדיקת עלויות ב-Azure Portal
# 6. רק אם הכל תקין - המשך
```

### שלב 3: פריסת אפליקציה

```powershell
# 7. התחברות לcluster
.\scripts\aks-deploy.ps1 -Action connect

# 8. פריסת האפליקציה
.\scripts\aks-deploy.ps1 -Action deploy

# 9. בדיקת סטטוס
.\scripts\aks-deploy.ps1 -Action status
```

## מעקב עלויות יומי

### בדיקה יומית

```powershell
# בדיקת resource usage
kubectl top nodes
kubectl top pods -n weather-api

# בדיקת עלויות ב-Azure
az consumption usage list --top 5
```

### בדיקה שבועית

```bash
# עלויות לפי resource group
az consumption usage list \
  --scope "/subscriptions/{subscription-id}/resourceGroups/roy-devops-learning-rg" \
  --start-date 2025-08-01 \
  --end-date 2025-08-07
```

## אזהרות חירום

### אם העלויות עולות מעל 35$:

#### עצירה מיידית

```powershell
# עצור את כל הpods
kubectl scale deployment weather-api --replicas=0 -n weather-api

# מחק Load Balancer (עולה הכי הרבה)
kubectl delete service weather-api-service -n weather-api
```

#### ניקוי מלא

```powershell
# מחיקת הכל
.\scripts\aks-deploy.ps1 -Action cleanup

# ווידוא שהכל נמחק
az group list --query "[?name=='roy-devops-learning-rg']"
```

## חישוב עלויות צפוי

### Standard_B1s Node:

- Base cost: ~$15-20/month
- Storage: ~$1/month
- Load Balancer: ~$2-3/month
- Container Registry: ~$5/month
- **Total: ~$23-29/month**

### עלויות נוספות פוטנציאליות:

- Bandwidth: $0.05-0.08 per GB
- Log Analytics (מעל Free tier): $2.30 per GB
- Additional storage: $0.12 per GB/month

## בדיקת רשימה לפני deploy

- [ ] `vm_size = "Standard_B1s"`
- [ ] `node_count = 1`
- [ ] `maxReplicas: 2`
- [ ] `sku = "Free"` for Log Analytics
- [ ] Azure Budget alerts configured
- [ ] Emergency stop plan ready
- [ ] Cost monitoring enabled

## אם משהו לא ברור - עצור!

**עדיף לשאול ולברר מאשר לקבל חשבון של מאות דולרים!**

```powershell
# תמיד אפשר לעצור בכל שלב:
Ctrl+C  # לעצירת סקריפט

# ולנקות:
.\scripts\aks-deploy.ps1 -Action cleanup
```
