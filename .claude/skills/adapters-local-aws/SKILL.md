---
name: adapters-local-aws
description: How WIW talks to external services through adapters with local and AWS implementations chosen by APP_ENV, which local services replace AWS, and the dev sign-in guard. Use when code touches storage, queues, email, sign-in, LLM calls or configuration.
---

# Адаптери: локально й в AWS (ADR-16)

Кожен зовнішній сервіс схований за невеликим інтерфейсом у `backend/app/adapters/`. Реалізацію вибирає налаштування `APP_ENV` (`local` або `aws`). Бізнес-логіка не знає, де вона працює.

| Інтерфейс | Локально | AWS (етап 1.5) |
|---|---|---|
| `Storage` | MinIO через boto3 | S3 |
| `Queue` | ElasticMQ через boto3 | SQS |
| `Mailer` | SMTP у Mailpit (вебскринька на `localhost:8025`) | SES |
| `AuthVerifier` | dev-токени, підписані локальним ключем | JWT від Cognito |
| `LLM` | заглушка з передбачуваною відповіддю | Bedrock |
| `Secrets` | значення зі змінних середовища (`.env`) | Secrets Manager або SSM Parameter Store: у змінній лише назва або ARN, значення читається під час роботи з кешуванням |
| база | Postgres | Aurora DSQL (IAM) |

## Правила

- Код поза `adapters/` не імпортує `boto3`, `smtplib` чи SDK провайдерів напряму.
- Налаштування — лише через pydantic-settings. Секрети — лише через адаптер `Secrets`, ніколи в коді: локально він бере значення зі змінних середовища, в AWS — за назвою з Secrets Manager або SSM. `.env` не комітимо, є `.env.example`.
- Для кожного інтерфейсу є контрактні тести, які проходить локальна реалізація; AWS-реалізація проходитиме ті самі тести на етапі 1.5.

## Dev-вхід

- Видає токени з тими самими полями, що й Cognito: `sub`, `email`, `cognito:groups`.
- Працює **лише** за `APP_ENV=local`. Інакше endpoint не реєструється взагалі.
- Є тест, що за `APP_ENV=aws` dev-вхід недоступний.

## AWS

До етапу 1.5 AWS-реалізації — порожні заготовки. Нічого не створюй і не викликай в AWS.
