---
name: dsql-migrations
description: Rules for database models, queries and Alembic migrations that must stay compatible with Amazon Aurora DSQL. Use whenever you add or change tables, columns, indexes, migrations or transactional code.
---

# Сумісність з Aurora DSQL

Локально ми працюємо з Postgres, а в AWS — з Aurora DSQL (ADR-03). Пишемо так, щоб той самий код працював в обох.

## Схема

- Первинні ключі — `UUID`, генеруються в застосунку (`uuid.uuid4()`), не `SERIAL` і не послідовності.
- **Без зовнішніх ключів** (`FOREIGN KEY`). Зв'язок — це просто колонка `*_id UUID`. Існування пов'язаного запису перевіряє шар репозиторіїв.
- Без тригерів, розширень (`CREATE EXTENSION`), тимчасових таблиць.
- Час — `TIMESTAMPTZ` в UTC.
- Індекси створюються окремою міграцією.

## Міграції Alembic

- **Одна DDL-операція на міграцію** (одна `create_table`, один `add_column`, один `create_index`).
- DDL і зміна даних — у різних міграціях.
- Кожна міграція має робочий `downgrade`.
- Назва файлу описує дію: `create_items_table`, `add_currency_to_items`.

## Транзакції

- DSQL використовує оптимістичну конкурентність: при конфлікті транзакція падає, і її треба повторити.
- Записи, які можуть конфліктувати (бронювання, внески, прийняття запрошень), обгортаємо в helper з повтором: до 3 спроб з невеликою паузою.
- Для бронювання є тест: два одночасні запити — бронь отримує лише один, другий отримує зрозумілу помилку.

## Перед комітом

- [ ] Немає `ForeignKey(...)` у моделях SQLAlchemy.
- [ ] Нові ключі — UUID.
- [ ] Одна DDL на міграцію, є `downgrade`.
- [ ] Перевірка зв'язків — у репозиторії, з тестом на неіснуючий ID.
