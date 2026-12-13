# Sistema de Gestão para Consultório Odontológico (OdontoGestão)

Plataforma web projetada para modernizar o atendimento clínico, automatizar a agenda, digitalizar fichas físicas legadas e garantir conformidade com a LGPD.

## Stack Tecnológica
- **Backend:** Python 3.12, FastAPI, SQLAlchemy 2.0, Pydantic v2, PyJWT, Bcrypt
- **Frontend:** Next.js 15 (App Router), TypeScript, Tailwind CSS, Lucide Icons
- **Banco de Dados:** PostgreSQL 16 (com trigger de imutabilidade na trilha de auditoria LGPD)
- **Infraestrutura:** Docker e Docker Compose (compatível com Vercel + Render/Koyeb + Neon/Supabase)

## Estrutura de Pastas
- `backend/` — API REST em FastAPI, modelos SQLAlchemy, schemas Pydantic, JWT e auditoria LGPD
- `frontend/` — Interface web em Next.js (App Router + TypeScript + Tailwind CSS) com as 7 rotas
- `database/` — Script SQL PostgreSQL (`schema_postgres_lgpd.sql`) com trigger de imutabilidade
- `docs/` — Documentação técnica, arquitetura e conformidade LGPD
- `historico-versoes/` — Pacotes compactados de backup de versões

## Execução Local (Docker)
1. Copie `.env.example` para `.env` e configure `ADMIN_EMAIL`, `ADMIN_PASSWORD` e `JWT_SECRET`.
2. Execute:
   ```bash
   docker compose up --build
   ```
3. Acesse:
   - Frontend: `http://localhost:3000/login`
   - API Docs (Swagger): `http://localhost:8000/docs`
