# מבנה הפרויקט - Project Structure

## סקירה כללית

פרויקט Weather API DevOps מאורגן בצורה מסודרת לפי נושאים וסוגי קבצים.

## מבנה תיקיות

```
roy_api1/
├── README.md                 # מדריך ראשי לפרויקט
├── LICENSE                   # רישיון
├── setup.ps1                 # סקריפט הגדרה ראשי
├── health-check.ps1         # בדיקת בריאות הפרויקト
├── .env.example             # דוגמה למשתני סביבה
├── .gitignore               # קבצים להתעלמות ב-Git
├── CHANGELOG.md             # יומן שינויים
├── Makefile                 # פקודות בניה
│
├── src/                     # קוד מקור
│   ├── app/                 # האפליקציה הראשית
│   │   ├── app.py           # Flask application
│   │   ├── requirements.txt # תלויות Python
│   │   └── run_dev.py       # סקריפט פיתוח
│   └── scripts/             # סקריפטים שימושיים
│       ├── aks-deploy.ps1   # פריסה ל-AKS
│       ├── cost-estimation.ps1     # הערכת עלויות
│       ├── daily-cost-monitor.ps1  # ניטור עלויות יומי
│       └── setup-monitoring.ps1   # הגדרת ניטור
│
├── infrastructure/          # Infrastructure as Code
│   ├── terraform/           # קבצי Terraform
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── minimal-cost.tf
│   ├── k8s/                 # Kubernetes manifests
│   │   ├── namespace.yaml
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── ingress.yaml
│   │   ├── hpa.yaml
│   │   └── configmap-secret.yaml
│   └── docker/              # קבצי Docker
│       ├── Dockerfile
│       ├── Dockerfile.dev
│       └── docker-compose.yml
│
├── ci-cd/                   # CI/CD ואוטומציה
│   ├── .github/             # GitHub Actions workflows
│   │   └── workflows/
│   │       └── ci-cd.yml
│   └── gitops/              # GitOps configuration
│       └── application.yaml
│
├── monitoring/              # ניטור ותצפית
│   ├── prometheus/          # קבצי Prometheus
│   ├── grafana/             # Grafana dashboards
│   └── argocd/              # ArgoCD configuration
│
├── docs/                    # תיעוד מסודר
│   ├── cost-management/     # כל מה שקשור לעלויות
│   │   ├── COST_SAFETY.md   # מדריך בטיחות עלויות
│   │   └── COST_ANALYSIS.md # ניתוח עלויות מפורט
│   ├── deployment/          # מדריכי פריסה
│   │   ├── QUICKSTART.md    # התחלה מהירה
│   │   ├── SAFE_DEPLOYMENT_PLAN.md  # תוכנית פריסה בטוחה
│   │   └── STEP_BY_STEP.md  # מדריך שלב אחר שלב
│   ├── development/         # מדריכי פיתוח
│   │   └── CONTRIBUTING.md  # איך לתרום לפרויקט
│   ├── architecture/        # אדריכלות ותכנון
│   │   └── (קבצים עתידיים)
│   └── tutorials/           # מדריכים ולמידה
│       └── QUICK_START.md   # מדריך התחלה לתלמיד
│
└── tests/                   # בדיקות
    ├── test_app.py
    └── (בדיקות נוספות)
```

## הדרכה לשימוש

### התחלה מהירה

1. **קרא את המדריך הראשי**: `README.md`
2. **בדוק עלויות**: `docs/cost-management/COST_SAFETY.md`
3. **התחל פריסה**: `docs/deployment/QUICKSTART.md`

### פיתוח

1. **הגדרת סביבה**: `setup.ps1`
2. **מדריך תרומות**: `docs/development/CONTRIBUTING.md`
3. **הרצה מקומית**: `src/app/run_dev.py`

### פריסה

1. **תכנון עלויות**: `docs/cost-management/`
2. **מדריכי פריסה**: `docs/deployment/`
3. **Infrastructure**: `infrastructure/`

### ניטור

1. **סקריפטי ניטור**: `src/scripts/`
2. **תצורת ניטור**: `monitoring/`
3. **בדיקת בריאות**: `health-check.ps1`

## תיקיות מפתח

### `/src/` - קוד מקור

- כל הקוד הרץ של האפליקציה
- סקריפטים שימושיים
- כלי פיתוח

### `/infrastructure/` - Infrastructure as Code

- Terraform למבנה Azure
- Kubernetes manifests
- Docker configurations

### `/docs/` - תיעוד מסודר

- מדריכים לפי נושאים
- תכנון ואדריכלות
- מדריכי למידה

### `/ci-cd/` - אוטומציה

- GitHub Actions
- GitOps configuration
- Pipeline definitions

### `/monitoring/` - ניטור

- Prometheus, Grafana
- AlertManager
- Dashboards

## קבצים חשובים ברמה הראשית

- `README.md` - נקודת הכניסה לפרויקט
- `setup.ps1` - הגדרה ראשונית של הכל
- `health-check.ps1` - בדיקת תקינות הפרויקט
- `PROJECT_STRUCTURE.md` - המסמך הזה

## עזרה ותמיכה

- בעיות טכניות: `docs/development/CONTRIBUTING.md`
- שאלות עלויות: `docs/cost-management/`
- בעיות פריסה: `docs/deployment/`
- בעיות ניטור: `monitoring/`

## עדכונים עתידיים

המבנה הזה מאפשר הוספה קלה של:

- מודולים חדשים ב-`src/`
- מדריכים חדשים ב-`docs/`
- סביבות חדשות ב-`infrastructure/`
- כלי ניטור ב-`monitoring/`

**המטרה**: כל מפתח חדש יוכל להבין מיד איפה למצוא מה שהוא מחפש!
