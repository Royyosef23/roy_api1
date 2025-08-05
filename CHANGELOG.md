# Changelog

כל השינויים החשובים בפרויקט מתועדים כאן.

הפורמט מבוסס על [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
והפרויקט פועל לפי [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- מערכת logging מתקדמת
- Health checks נוספים
- Caching עם Redis

### Changed

- שיפור ביצועי API
- עדכון dependencies

### Security

- הטמעת security headers
- שיפור container security

## [1.0.0] - 2025-08-04

### Added

- אפליקציית Weather API בסיסית עם Flask
- Docker containerization עם multi-stage builds
- Kubernetes manifests עבור AKS deployment
- Terraform Infrastructure as Code עבור Azure
- CI/CD pipeline עם GitHub Actions
- GitOps setup עם ArgoCD
- Monitoring עם Prometheus ו-Grafana
- Horizontal Pod Autoscaler
- Load balancer ו-ingress configuration
- Health checks ו-readiness probes
- Security best practices
- Comprehensive documentation
- Development environment עם Docker Compose
- Test suite עם pytest
- Code quality checks עם flake8
- VS Code configuration
- PowerShell scripts לניהול הפרויקט
- Setup automation

### Security

- Non-root container execution
- Security contexts ב-Kubernetes
- Secret management
- Container image scanning

### Infrastructure

- Azure AKS cluster עם Terraform
- Azure Container Registry
- Log Analytics workspace
- Resource tagging ו-organization
- Auto-scaling configuration

### DevOps

- GitHub Actions workflows
- Automated testing ו-linting
- Container building ו-pushing
- Automated deployment ל-AKS
- GitOps continuous deployment
- Infrastructure automation

### Monitoring

- Prometheus metrics collection
- Grafana dashboards setup
- Application health monitoring
- Kubernetes cluster monitoring
- Alerting rules configuration

### Documentation

- Comprehensive README בעברית
- Setup instructions
- API documentation
- Contributing guidelines
- Architecture overview
- Best practices guide

## Types of Changes

- `Added` עבור תכונות חדשות
- `Changed` עבור שינויים בתכונות קיימות
- `Deprecated` עבור תכונות שיוסרו בעתיד
- `Removed` עבור תכונות שהוסרו
- `Fixed` עבור תיקוני bugs
- `Security` עבור שיפורי אבטחה
