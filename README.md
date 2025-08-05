dev branch
# Weather API DevOps Learning Project

מיזם ללמידת DevOps עם AKS, קונטיינרים, GitOps ותהליכי CI/CD באמצעות אפליקציית Weather API.

## אזהרת עלויות - COST WARNING

**חשוב מאוד:** פרויקט זה יוצר משאבים ב-Azure שעולים כסף!

- **עלות משוערת**: 20-30$ לחודש
- **חובה לקרוא**: `docs/cost-management/COST_SAFETY.md` לפני התחלה
- **בדיקה ראשונה**: הרץ `.\src\scripts\aks-deploy.ps1 -Action cost-check`

**רשימת בדיקה לפני deploy:**

- [ ] קרא את `docs/cost-management/COST_SAFETY.md` במלואו
- [ ] הגדר Azure Budget alerts
- [ ] ודא שהגדרות העלויות נכונות
- [ ] הכן תוכנית חירום לעצירת עלויות

## מבנה הפרויקט המחודש

**📁 מדריך מלא למבנה:** `PROJECT_STRUCTURE.md`

```
roy_api1/
├── src/                           # קוד מקור
│   ├── app/                       # האפליקציה הראשית
│   └── scripts/                   # סקריפטים וכלים
├── infrastructure/                # Infrastructure as Code
│   ├── terraform/                 # קבצי Terraform
│   ├── k8s/                      # Kubernetes manifests
│   └── docker/                   # Docker configurations
├── docs/                         # תיעוד מסודר
│   ├── cost-management/          # מדריכי עלויות
│   ├── deployment/               # מדריכי פריסה
│   ├── development/              # מדריכי פיתוח
│   └── tutorials/                # מדריכי למידה
├── ci-cd/                        # CI/CD ואוטומציה
├── monitoring/                   # ניטור ותצפית
└── tests/                        # בדיקות אוטומטיות
```

## נקודות כניסה מהירות

### למתחילים

- **התחלה מהירה**: `docs/deployment/QUICKSTART.md`
- **למידה בסיסית**: `docs/tutorials/QUICK_START.md`
- **בטיחות עלויות**: `docs/cost-management/COST_SAFETY.md`

### למפתחים

- **מדריך תרומות**: `docs/development/CONTRIBUTING.md`
- **הרצה מקומית**: `src/app/run_dev.py`
- **הגדרת סביבה**: `setup.ps1`

### לפריסה

- **תכנון עלויות**: `docs/cost-management/`
- **מדריך פריסה**: `docs/deployment/SAFE_DEPLOYMENT_PLAN.md`
- **כלי פריסה**: `src/scripts/`

## התחלה מהירה

### 1. הכנת הסביבה המקומית

```powershell
# שכפל את הפרויקט
git clone https://github.com/Royyosef23/roy_api1.git
cd roy_api1

# הרצה עם Docker Compose
docker-compose up -d

# בדיקת הסטטוס
docker-compose ps
```

### 2. גישה לאפליקציה

- **Weather API**: http://localhost:5000
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (admin/admin)

### 3. API Endpoints

```bash
# בדיקת health
curl http://localhost:5000/health

# מזג אוויר עבור עיר
curl http://localhost:5000/weather/London

# תחזית מזג אוויר
curl http://localhost:5000/forecast/Tel-Aviv

# מטריקות
curl http://localhost:5000/metrics
```

## פריסה ב-Azure AKS - תוכנית בטוחה

### לפני הכל - תכנון עלויות!

**היעד שלנו: מקסימום $20-25 לחודש**

```powershell
# 1. הערכת עלויות מדויקת (חובה!)
.\scripts\cost-estimation.ps1

# 2. הגדרת תקציב ב-Azure (חובה!)
az consumption budget create --budget-name "weather-api-budget" --amount 25

# 3. בדיקת תצורה לחסכון
.\scripts\aks-deploy.ps1 -Action cost-check
```

### Phase 1: Infrastructure (יום 1)

#### צעד 1: פריסת infrastructure מינימלי

```powershell
# השתמש בתצורה חסכונית
cd terraform
terraform init
terraform plan -var-file="minimal-cost.tfvars"

# וודא שהתוכנית מראה:
# - רק 1 VM מסוג Standard_B1s (~$7.50/חודש)
# - Basic SKU לכל השירותים
# - אין תכונות premium

# רק אם הכל נראה תקין:
terraform apply -var-file="minimal-cost.tfvars"
```

#### צעד 2: בדיקת עלויות מיידית

```powershell
# חכה 10 דקות ובדוק עלויות
az consumption usage list --top 5

# ב-Azure Portal: Cost Management > Cost analysis
# צפוי: $0.01-0.05 לשעה הראשונה
# אם יותר מ-$0.10/שעה - עצור וחקור!
```

### Phase 2: Application (יום 2-3)

#### צעד 3: פריסת אפליקציה מינימלית

```powershell
# התחבר לcluster
.\scripts\aks-deploy.ps1 -Action connect

# פרוס אפליקציה עם 1 replica בלבד
kubectl apply -f k8s/

# בדוק שיש רק 1 pod
kubectl get pods -n weather-api
```

#### צעד 4: בדיקת תפקוד בלי עלויות נוספות

```powershell
# השתמש ב-port-forward במקום LoadBalancer
kubectl port-forward service/weather-api-internal 5000:5000 -n weather-api

# בדוק האפליקציה
curl http://localhost:5000/health
```

### Phase 3: Monitoring (יום 4-5)

#### צעד 5: monitoring בתוך הcluster (בלי עלות נוספת)

```powershell
# התקן Prometheus עם Helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack \
  --set grafana.persistence.enabled=false \
  --set prometheus.prometheusSpec.retention=24h
```

### בקרת חירום

#### אם העלויות עולות מעל $2 ליום:

```powershell
# עצירה מיידית
kubectl scale deployment --all --replicas=0 --all-namespaces

# בדיקת מה צורך משאבים
kubectl top nodes
kubectl top pods --all-namespaces

# במקרה חירום - מחיקת הכל
terraform destroy -auto-approve
```

```powershell
# פריסה ב-Kubernetes
kubectl apply -f k8s/

# בדיקת הפריסה
kubectl get pods -n weather-api
kubectl get services -n weather-api
```

## GitOps עם ArgoCD

### 1. התקנת ArgoCD

```powershell
# יצירת namespace
kubectl create namespace argocd

# התקנת ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# גישה ל-ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

### 2. הגדרת Application

```powershell
# פריסת ArgoCD Application
kubectl apply -f gitops/application.yaml
```

## Monitoring ו-Observability

### Prometheus Queries

```promql
# CPU usage
rate(container_cpu_usage_seconds_total{pod=~"weather-api.*"}[5m])

# Memory usage
container_memory_usage_bytes{pod=~"weather-api.*"}

# Request rate
rate(flask_http_request_total[5m])

# Error rate
rate(flask_http_request_exceptions_total[5m])
```

### Grafana Dashboards

1. Import dashboard ID: 315 (Kubernetes cluster monitoring)
2. Import dashboard ID: 893 (Main Kubernetes Dashboard)
3. צור dashboard מותאם אישית עבור Weather API

## בדיקות ו-Quality Assurance

### הרצת בדיקות מקומיות

```powershell
# התקנת dependencies לבדיקות
pip install pytest pytest-cov flake8

# הרצת בדיקות
pytest tests/ -v --cov=app

# בדיקת איכות קוד
flake8 app.py
```

### Load Testing

```powershell
# עם Apache Bench
docker-compose run loadtest

# עם curl
for i in {1..100}; do curl http://localhost:5000/weather/London; done
```

## DevOps Practices שלמדנו

### 1. **Containerization**

- Multi-stage Docker builds
- Security best practices
- Health checks
- Non-root user

### 2. **Kubernetes**

- Namespace isolation
- ConfigMaps ו-Secrets
- Resource limits ו-requests
- Health probes
- Horizontal Pod Autoscaler
- Services ו-Ingress

### 3. **Infrastructure as Code**

- Terraform עבור Azure resources
- AKS cluster עם monitoring
- Container Registry
- Log Analytics

### 4. **CI/CD**

- GitHub Actions workflows
- Automated testing
- Security scanning
- Container building ו-pushing
- Automated deployment

### 5. **GitOps**

- ArgoCD application
- Declarative configuration
- Automatic synchronization
- Git as source of truth

### 6. **Monitoring**

- Prometheus metrics collection
- Grafana dashboards
- Alerting rules
- Health monitoring

## Security Best Practices

- [ ] Non-root containers
- [ ] Security contexts
- [ ] Secret management
- [ ] RBAC (Role-Based Access Control)
- [ ] Network policies
- [ ] Image scanning
- [ ] Pod security standards

## מה נלמד בפרויקט?

1. **Docker**: Containerization, multi-stage builds, security
2. **Kubernetes**: Orchestration, scaling, service discovery
3. **AKS**: Managed Kubernetes על Azure
4. **Terraform**: Infrastructure as Code
5. **CI/CD**: Automated pipelines עם GitHub Actions
6. **GitOps**: Continuous deployment עם ArgoCD
7. **Monitoring**: Prometheus, Grafana, alerting
8. **Security**: Container security, secrets management
9. **Cost Management**: Azure cost monitoring, resource optimization

## כלי בקרת עלויות

### מעקב עלויות יומי

```powershell
# בדיקת עלויות נוכחיות
.\scripts\cost-monitor.ps1

# בדיקת resource usage
kubectl top nodes
kubectl top pods -n weather-api
```

### בדיקות בטיחות לפני deploy

```powershell
# בדיקת תצורה
.\scripts\aks-deploy.ps1 -Action cost-check

# terraform plan בלי apply
.\scripts\aks-deploy.ps1 -Action plan
```

### עצירה לחיסכון בעלויות

```powershell
# עצירת pods בלילה
kubectl scale deployment weather-api --replicas=0 -n weather-api

# הפעלה בבוקר
kubectl scale deployment weather-api --replicas=1 -n weather-api

# ניקוי מלא
.\scripts\aks-deploy.ps1 -Action cleanup
```

## שלבים הבאים

1. הוסף caching עם Redis
2. הטמע distributed tracing עם Jaeger
3. הוסף service mesh עם Istio
4. צור multi-environment setup
5. הוסף backup ו-disaster recovery
6. הטמע chaos engineering

## תרומה לפרויקט

1. Fork את הפרויקט
2. צור feature branch
3. Commit השינויים
4. צור Pull Request

## רישיון

MIT License - ראה קובץ LICENSE לפרטים נוספים.

---

**מיזם זה נוצר למטרות לימוד של DevOps, Kubernetes, ו-Cloud Native technologies**
