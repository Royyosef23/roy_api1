# Step-by-Step Safe Deployment Guide

מדריך צעד-אחר-צעד לפריסה בטוחה של Weather API ב-AKS

## Phase 1: Local Development (בלי עלויות)

### Step 1: הכנת הסביבה המקומית

```powershell
# Clone והכנה
git clone https://github.com/Royyosef23/roy_api1.git
cd roy_api1

# הכנת Python environment
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### Step 2: בדיקה מקומית

```powershell
# הרצת האפליקציה
python app.py

# בדיקה בדפדפן: http://localhost:5000
# בדיקת health: http://localhost:5000/health
```

### Step 3: Docker מקומי

```powershell
# בניית image
docker build -t weather-api:dev -f Dockerfile.dev .

# הרצה עם Docker Compose
docker-compose up -d

# בדיקת סטטוס
docker-compose ps
```

## Phase 2: Azure Preparation (בלי עלויות עדיין)

### Step 4: הכנת Azure CLI

```powershell
# התקנת Azure CLI (אם לא מותקן)
# Installation: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli

# התחברות
az login

# בדיקת subscription
az account list --output table
```

### Step 5: הגדרת Subscription ו-Resource Group

```powershell
# הגדרת default subscription
az account set --subscription "Your-Subscription-ID"

# בדיקה שהכל תקין
az account show
```

### Step 6: בדיקת תצורת עלויות

```powershell
# בדיקת הגדרות הפרויקט
.\scripts\aks-deploy.ps1 -Action cost-check

# תוצאה צריכה להיות:
# ✅ VM size is cost-optimized (Standard_B1s)
# ✅ Node count is cost-optimized (1 node)
# ✅ HPA max replicas is safe (2)
```

## Phase 3: Terraform Planning (עדיין בלי עלויות)

### Step 7: Terraform Plan

```powershell
# בדיקת Terraform plan
.\scripts\aks-deploy.ps1 -Action plan

# בדוק שהפלט כולל:
# - azurerm_kubernetes_cluster: Standard_B1s
# - node_count = 1
# - Log Analytics Free tier
```

### Step 8: הערכת עלויות

```powershell
# פתח את Azure Pricing Calculator
# https://azure.microsoft.com/en-us/pricing/calculator/

# חשב עלויות:
# - AKS: Free control plane
# - VM: Standard_B1s (~$15-20/month)
# - Storage: Premium SSD 4GB (~$1/month)
# - Load Balancer: Standard (~$3/month)
# - Container Registry: Basic (~$5/month)
# Total: ~$24-29/month
```

## Phase 4: Azure Budget Setup (חובה!)

### Step 9: הגדרת Budget Alerts

```powershell
# ב-Azure Portal:
# 1. עבר ל-Cost Management + Billing
# 2. לחץ על Budgets
# 3. Create budget:
#    - Name: weather-api-budget
#    - Amount: $30
#    - Reset period: Monthly
#    - Alert: 80% of budget ($24)
#    - Alert: 100% of budget ($30)
```

### Step 10: הגדרת Emergency Contact

```bash
# הוסף email alerts ב-budget
# ודא שתקבל התראות מיידיות
```

## Phase 5: Infrastructure Deployment (עלויות מתחילות!)

### Step 11: פריסת Infrastructure

```powershell
# ⚠️ מנקודה זו מתחילות עלויות! ⚠️

# פריסת AKS cluster
.\scripts\aks-deploy.ps1 -Action infra

# הפעולה תקח 10-15 דקות
# העלות מתחילה מיד כשה-cluster נוצר
```

### Step 12: בדיקה מיידית של עלויות

```powershell
# חכה 5 דקות ואז בדוק עלויות
.\scripts\cost-monitor.ps1

# בדוק ב-Azure Portal:
# Cost Management > Cost analysis
# ודא שהעלויות נראות סבירות
```

### Step 13: התחברות ל-Cluster

```powershell
# התחברות
.\scripts\aks-deploy.ps1 -Action connect

# בדיקה
kubectl get nodes

# תוצאה צריכה להראות 1 node עם Standard_B1s
```

## Phase 6: Application Deployment

### Step 14: פריסת האפליקציה

```powershell
# פריסת weather API
.\scripts\aks-deploy.ps1 -Action deploy

# בדיקת סטטוס
.\scripts\aks-deploy.ps1 -Action status
```

### Step 15: בדיקת התפקוד

```powershell
# בדיקת pods
kubectl get pods -n weather-api

# בדיקת service
kubectl get services -n weather-api

# בדיקת logs
kubectl logs -n weather-api deployment/weather-api
```

### Step 16: בדיקת API

```powershell
# קבלת external IP
$externalIP = kubectl get service weather-api-service -n weather-api -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

# בדיקת health
curl "http://$externalIP/health"

# בדיקת weather API
curl "http://$externalIP/weather/London"
```

## Phase 7: Monitoring and Cost Control

### Step 17: בדיקת resource usage

```powershell
# בדיקת שימוש
kubectl top nodes
kubectl top pods -n weather-api

# ודא שהשימוש סביר:
# - CPU: < 100m per pod
# - Memory: < 128Mi per pod
```

### Step 18: הגדרת מעקב יומי

```powershell
# צור scheduled task לבדיקת עלויות יומית
# או הרץ ידנית כל יום:
.\scripts\cost-monitor.ps1
```

## Phase 8: Cleanup (חובה בסוף!)

### Step 19: עצירה זמנית

```powershell
# עצירת האפליקציה בלי מחיקת infrastructure
kubectl scale deployment weather-api --replicas=0 -n weather-api

# מחיקת Load Balancer לחיסכון
kubectl delete service weather-api-service -n weather-api
```

### Step 20: ניקוי מלא

```powershell
# כשסיימת עם הפרויקט לחלוטין
.\scripts\aks-deploy.ps1 -Action cleanup

# ודא שהכל נמחק
az group list --query "[?name=='roy-devops-learning-rg']"

# צריך להחזיר רשימה ריקה []
```

## Emergency Procedures

### אם העלויות עולות מעל $35:

#### עצירה מיידית:

```powershell
# עצור הכל
kubectl scale deployment weather-api --replicas=0 -n weather-api
kubectl delete service weather-api-service -n weather-api

# בדוק עלויות
.\scripts\cost-monitor.ps1
```

#### ניקוי חירום:

```powershell
# מחיקה מלאה
.\scripts\aks-deploy.ps1 -Action cleanup

# ודא מחיקה ב-portal
# Azure Portal > Resource Groups
# ודא ש-roy-devops-learning-rg נמחק
```

## Daily Checklist

כל יום בו הסביבה פעילה:

- [ ] הרץ `.\scripts\cost-monitor.ps1`
- [ ] בדוק עלויות ב-Azure Portal
- [ ] ודא שיש רק 1-2 pods ו-1 node
- [ ] אם לא משתמש - עצור עם `kubectl scale --replicas=0`

## Weekly Checklist

כל שבוע:

- [ ] בדוק שהתקציב לא נפרץ
- [ ] נקה logs ישנים
- [ ] בדוק אם יש resources לא נחוצים
- [ ] עדכן תיעוד אם נחוץ

**זכור: תמיד עדיף לעצור ולשאול מאשר לקבל חשבון גבוה!**
