---
name: adapters-local-aws
description: How WIW talks to external services through adapters with local and AWS implementations chosen by APP_ENV, which local services replace AWS, and the dev sign-in guard. Use when code touches storage, queues, email, sign-in, LLM calls or configuration.
---

# Adapters: local and AWS (ADR-16)

Every external service sits behind a small interface in `backend/app/adapters/`. The `APP_ENV` setting (`local` or `aws`) picks the implementation. Business logic doesn't know where it runs.

| Interface | Local | AWS (phase 1.5) |
|---|---|---|
| `Storage` | MinIO via boto3 | S3 |
| `Queue` | ElasticMQ via boto3 | SQS |
| `Mailer` | SMTP to Mailpit (web inbox at `localhost:8025`) | SES |
| `AuthVerifier` | dev tokens signed with a local key | JWT from Cognito |
| `LLM` | a stub with a predictable answer | Bedrock |
| `Secrets` | values from environment variables (`.env`) | Secrets Manager or SSM Parameter Store: the variable holds only the name or ARN, the value is read at runtime and cached |
| database | Postgres | Aurora DSQL (IAM) |

## Rules

- Code outside `adapters/` never imports `boto3`, `smtplib` or provider SDKs directly.
- Settings only through pydantic-settings. Secrets only through the `Secrets` adapter, never in code: locally it reads environment variables, in AWS it reads Secrets Manager or SSM by name. `.env` is never committed; `.env.example` is.
- Every interface has contract tests that the local implementation passes; the AWS implementation will pass the same tests in phase 1.5.

## Dev sign-in

- Issues tokens with the same claims as Cognito: `sub`, `email`, `cognito:groups`.
- Works **only** with `APP_ENV=local`. Otherwise the endpoint isn't registered at all.
- A test checks that dev sign-in is unavailable with `APP_ENV=aws`.

## AWS

Until phase 1.5 the AWS implementations are empty stubs. Don't create or call anything in AWS.
