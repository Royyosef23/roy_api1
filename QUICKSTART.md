# Quick Setup Guide - Cost-Safe Weather API Project

## התחלה מהירה

### שלב 1: הכנה (5 דקות)

```powershell
# 1. התחבר ל-Azure
az login

# 2. בדוק את המנוי הנוכחי
az account show

# 3. הגדר משתני סביבה
$env:AZURE_SUBSCRIPTION_ID = "your-subscription-id"
$env:OPENWEATHER_API_KEY = "your-api-key"  # אופציונלי
```

### שלב 2: הערכת עלויות (2 דקות)

```powershell
# הרץ חישוב עלויות
.\scripts\cost-estimation.ps1

# תוצאה צפויה:
# Standard_B1s VM: ~$7.50/month
# Load Balancer: ~$18/month
# Storage: ~$2/month
# Total: ~$20-25/month
```

### שלב 3: הגדרת תקציב ומעקב (3 דקות)

```powershell
# הגדר תקציב ב-Azure
az consumption budget create \
  --budget-name "weather-api-budget" \
  --amount 25 \
  --time-grain Monthly \
  --time-period "{'start-date':'2024-01-01'}"

# הגדר מעקב אוטומטי (כמנהל)
.\scripts\setup-monitoring.ps1
```

### שלב 4: פריסה בטוחה (10-15 דקות)

```powershell
# תכנון ללא הוצאת כסף
cd terraform
terraform init
terraform plan -var-file="minimal-cost.tfvars"

# אם הכל נראה תקין (Standard_B1s, Basic SKU)
terraform apply -var-file="minimal-cost.tfvars"

# המתן 5 דקות לאחר הפריסה ובדוק עלויות
.\scripts\daily-cost-monitor.ps1
```

### שלב 5: פריסת אפליקציה (5 דקות)

```powershell
# התחבר לcluster
.\scripts\aks-deploy.ps1 -Action connect

# בדוק חיבור
kubectl get nodes

# פרוס אפליקציה
kubectl apply -f k8s/

# בדוק שהכל רץ עם משאב מינימלי
kubectl top nodes
kubectl get pods -n weather-api
```

### שלב 6: בדיקת תפקוד (3 דקות)

```powershell
# חיבור מקומי (בלי LoadBalancer)
kubectl port-forward service/weather-api-internal 5000:5000 -n weather-api

# בדיקה
curl http://localhost:5000/health
curl http://localhost:5000/weather/TelAviv
```

## אזהרות חשובות

### אם העלויות עולות מעל $2 ליום:

```powershell
# עצירה מיידית
kubectl scale deployment --all --replicas=0 --all-namespaces

# חקירה
kubectl top nodes
kubectl top pods --all-namespaces

# במקרה חירום
terraform destroy -auto-approve
```

### מעקב יומי

```powershell
# הרץ כל בוקר
.\scripts\daily-cost-monitor.ps1

# או השתמש ב-Task Scheduler שהוגדר
Start-ScheduledTask -TaskName "WeatherAPI-CostMonitor"
```

## פקודות שימושיות

### בדיקת עלויות

```powershell
# עלויות אחרונות
az consumption usage list --top 5

# חיוב נוכחי
az consumption pricesheet show

# ב-Azure Portal
# Cost Management > Cost analysis
```

### בקרת משאבים

```powershell
# עצירת cluster (חוסך כסף)
az aks stop --name weather-api-cluster --resource-group weather-api-rg

# התחלת cluster
az aks start --name weather-api-cluster --resource-group weather-api-rg

# סטטוס cluster
az aks show --name weather-api-cluster --resource-group weather-api-rg --query powerState
```

### ניקוי ומחיקה

```powershell
# מחיקת pods
kubectl delete namespace weather-api

# מחיקת infrastructure
cd terraform
terraform destroy -auto-approve

# מחיקת resource group (הכל!)
az group delete --name weather-api-rg --yes --no-wait
```

## יעדי הפרויקט

✅ **DevOps Learning** - CI/CD, GitOps, Infrastructure as Code  
✅ **Cost Control** - מקסימום $25/חודש  
✅ **Real Monitoring** - Prometheus, Grafana, Cost alerts  
✅ **Best Practices** - Security, automation, documentation

## תמיכה ותחזוקה

- **יומי**: הרץ `daily-cost-monitor.ps1`
- **שבועי**: בדוק Azure Cost Management
- **חודשי**: סקור את התקציב והוגדרות
- **שאלות**: כל הקוד מתועד ומוסבר בעברית
