# TechMarket E-Commerce Analytics

Анализ поведения клиентов интернет-магазина электроники (Case 10). PostgreSQL, 15 таблиц, тестовые данные.

## Запуск

Нужен PostgreSQL 14 или новее. Из корня проекта:

```bash
createdb techmarket
psql -d techmarket -v ON_ERROR_STOP=1 -f database/01_create_tables.sql
psql -d techmarket -v ON_ERROR_STOP=1 -f database/02_insert_data.sql
psql -d techmarket -v ON_ERROR_STOP=1 -f database/03_constraints.sql
psql -d techmarket -f queries/06_business_analysis.sql
```

В pgAdmin: создайте базу `techmarket`, откройте Query Tool и выполните те же файлы по порядку.

## Структура

| Папка | Содержимое |
|---|---|
| `docs/` | паспорт проекта, документация базы, ER-диаграмма, итоговый отчёт |
| `database/` | создание таблиц, данные, ограничения и индексы |
| `queries/` | выборки, фильтрация, агрегация, JOIN, CASE/UPDATE/DELETE, бизнес-анализ |
| `results/` | результаты запросов (CSV) и краткие выводы |
| `presentation/` | презентация |

Запросы в `05_case_update_delete.sql` заканчиваются `ROLLBACK`, поэтому данные не меняются.

![ERD](docs/erd.png)
