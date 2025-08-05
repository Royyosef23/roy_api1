# מדריכי פיתוח

## מטרה

כל מה שמפתח צריך לדעת כדי לתרום לפרויקט ולעבוד איתו.

## קבצים בתיקייה

### `CONTRIBUTING.md`

**המדריך המלא לתרומה לפרויקט**

- איך להכין סביבת פיתוח
- כללי קוד ו-commit guidelines
- תהליך Pull Request
- בדיקות איכות
- סוגי תרומות (קוד, תיעוד, infrastructure)

## כלים לפיתוח

### הרצה מקומית

```powershell
# הגדרת סביבה
.\setup.ps1 -All

# הרצת האפליקציה
python .\src\app\run_dev.py

# או עם Docker
docker-compose -f .\infrastructure\docker\docker-compose.yml up
```

### בדיקות

```powershell
# בדיקות יחידה
pytest tests/ -v

# בדיקת איכות קוד
flake8 src/app/app.py

# בדיקת בריאות כללית
.\health-check.ps1
```

### כלי מפתח

- **IDE**: VS Code מומלץ עם Python extension
- **Git**: לניהול קוד
- **Docker**: לבדיקות מקומיות
- **Python 3.8+**: לפיתוח

## סביבת פיתוח

### קבצים חשובים

- `src/app/app.py` - האפליקציה הראשית
- `src/app/requirements.txt` - תלויות Python
- `src/app/run_dev.py` - סקריפט פיתוח עם hot-reload
- `tests/test_app.py` - בדיקות אוטומטיות

### הגדרת סביבה

1. Clone הפרויקט
2. הרץ `setup.ps1 -All`
3. הגדר `.env` לפי `.env.example`
4. הרץ `python src/app/run_dev.py`

## תהליך פיתוח מומלץ

1. **Fork** את הפרויקט
2. **צור** branch חדש לfeature
3. **פתח** בפיתוח מקומי
4. **בדוק** שהכל עובד
5. **כתוב** בדיקות
6. **שלח** Pull Request

## כללי קוד

### Python

- עקוב אחר PEP 8
- השתמש ב-type hints
- כתוב docstrings
- הוסף בדיקות לכל function

### Infrastructure

- תמיד הגדר resource limits
- השתמש ב-variables ב-Terraform
- הוסף תיעוד לשינויים
- בדוק עלויות לפני שליחה

### תיעוד

- עדכן README אם נדרש
- הוסף הסברים לקוד מורכב
- תמיד עדכן מדריכים אם השתנה התהליך

## עזרה ותמיכה

- **Issues**: לדיווח על bugs
- **Discussions**: לשאלות כלליות
- **PR Comments**: למשוב על קוד
- **README**: למידע כללי על הפרויקט
