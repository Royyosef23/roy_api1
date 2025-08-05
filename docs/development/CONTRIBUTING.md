# Contributing to Weather API DevOps Project

אנחנו מברכים תרומות לפרויקט! המדריך הזה יעזור לך להתחיל.

## איך לתרום

### 1. הכנת הסביבה

```bash
# Fork את הפרויקט ושכפל אותו
git clone https://github.com/royyosef23/roy_api1.git
cd roy_api1

# הגדר remote לrepository המקורי
git remote add upstream https://github.com/Royyosef23/roy_api1.git

# הכן את הסביבה המקומית
.\setup.ps1 -All
```

### 2. יצירת Feature Branch

```bash
# צור branch חדש עבור השינוי שלך
git checkout -b feature/amazing-feature

# או עבור bug fix
git checkout -b fix/bug-description
```

### 3. פיתוח

- עשה את השינויים שלך
- הוסף tests במידת הצורך
- הרץ את הבדיקות: `.\scripts\dev-setup.ps1 -Test`
- בדוק שהקוד עובד מקומית: `.\scripts\dev-setup.ps1 -Run`

### 4. Commit Guidelines

השתמש בהודעות commit ברורות:

```bash
# טיפוסי commit
git commit -m "feat: add new weather endpoint for multiple cities"
git commit -m "fix: resolve memory leak in health check"
git commit -m "docs: update README with deployment instructions"
git commit -m "refactor: improve error handling in weather service"
```

פורמט הודעת commit:

- `feat:` - feature חדש
- `fix:` - תיקון bug
- `docs:` - שינויים בתיעוד
- `refactor:` - שינוי קוד ללא תוספת functionality
- `test:` - הוספת בדיקות
- `ci:` - שינויים ב-CI/CD

### 5. Push וPull Request

```bash
# Push לbranch שלך
git push origin feature/amazing-feature

# צור Pull Request דרך GitHub
```

## בדיקות איכות

לפני שליחת PR, וודא ש:

- [ ] כל הבדיקות עוברות: `pytest tests/ -v`
- [ ] הקוד תואם לסטנדרטים: `flake8 app.py`
- [ ] האפליקציה רצה מקומית: `docker-compose up`
- [ ] הוספת תיעוד למאפיינים חדשים
- [ ] עדכנת את CHANGELOG.md

## סוגי תרומות

### קוד

- תיקון bugs
- הוספת features חדשים
- שיפור ביצועים
- הוספת בדיקות

### תיעוד

- שיפור README
- הוספת הסברים לקוד
- יצירת tutorials
- תרגום תיעוד

### Infrastructure

- שיפור Kubernetes manifests
- אופטימיזציה של Docker images
- שיפור CI/CD pipelines
- הוספת monitoring

### DevOps

- שיפור Terraform modules
- אופטימיזציה של GitOps workflows
- הוספת security practices
- שיפור automation

## Security

אם מצאת בעיית security, אנא:

1. **אל תיצור public issue**
2. שלח email ל: roy@example.com
3. כלול פרטים מלאים על הבעיה
4. המתן לתשובה לפני גילוי פומבי

## תחומי עניין לתרומה

- [ ] **Monitoring**: הוספת dashboards ו-alerts נוספים
- [ ] **Security**: הטמעת security best practices
- [ ] **Performance**: אופטימיזציה של האפליקציה
- [ ] **Testing**: הוספת integration tests
- [ ] **Documentation**: שיפור ההסברים והמדריכים
- [ ] **Automation**: אוטומציה נוספת של תהליכים
- [ ] **Multi-environment**: תמיכה ב-dev/staging/prod
- [ ] **Observability**: הוספת tracing ו-logging מתקדם

## משאבים

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Azure AKS Documentation](https://docs.microsoft.com/en-us/azure/aks/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Prometheus Documentation](https://prometheus.io/docs/)

## שאלות?

- פתח issue עם label `question`
- הצטרף לדיון ב-Discussions
- שלח email לתחזוקה

תודה על התרומה לפרויקט!
