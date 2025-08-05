# Quick Start Guide - התחלה מהירה

ברוכים הבאים לפרויקט Weather API DevOps! 🌤️

## התקנה מהירה

### 1. התקנת Python Dependencies

```powershell
# התקנת תלויות Python
pip install -r requirements.txt

# או עם virtual environment (מומלץ)
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 2. הרצה מקומית מהירה

```powershell
# הרצה פשוטה
python app.py

# או עם הסקריפט המתקדם
python run_dev.py

# או עם הסקריפט PowerShell
.\scripts\dev-setup.ps1 -Run
```

### 3. בדיקת התקינות

```powershell
# בדיקת health
curl http://localhost:5000/health

# בדיקת מזג אוויר
curl http://localhost:5000/weather/London

# או דרך הדפדפן
start http://localhost:5000
```

## הרצה עם Docker (מומלץ)

```powershell
# הרצה עם Docker Compose
docker-compose up -d

# בדיקת סטטוס
docker-compose ps

# צפייה בלוגים
docker-compose logs -f weather-api
```

## בדיקת מערכת

```powershell
# בדיקה מקומית
.\health-check.ps1 -Local

# בדיקה מפורטת
.\health-check.ps1 -Local -Detailed
```

## פתרון בעיות נפוצות

### בעיה: ModuleNotFoundError

```powershell
# פתרון: התקנת תלויות
pip install -r requirements.txt
```

### בעיה: Port already in use

```powershell
# פתרון: שינוי port
python run_dev.py --port 5001
```

### בעיה: Docker not running

```powershell
# פתרון: הפעלת Docker Desktop
# ולאחר מכן:
docker-compose up -d
```

## הצעדים הבאים

1. **פיתוח מקומי**: `.\scripts\dev-setup.ps1 -Run`
2. **הרצת בדיקות**: `.\scripts\dev-setup.ps1 -Test`
3. **פריסה ב-AKS**: `.\scripts\aks-deploy.ps1 -Action all`

צפו ב-README.md למדריך מלא! 📚
