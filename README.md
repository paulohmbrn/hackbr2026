# hackbr2026 — Hack Brasil / QKV (projeto base)

Repositório oficial do time QKV na final do Hack Brasil 2026.

Esqueleto **vazio** e pronto pra uso: Next.js 15 (App Router, TypeScript, Tailwind) + Postgres 16 + Prisma. Sem código de produto.

## URLs

- Produção: https://hackbrasil.rapidim.mobi (HTTPS automático via Traefik/Let's Encrypt)
- Health (checa o banco): https://hackbrasil.rapidim.mobi/api/health

## Rodar localmente

```bash
cp .env.example .env
docker compose up -d          # Postgres na porta 5439
npm install
npx prisma db push            # aplica o schema
npm run dev                   # http://localhost:3000
```

## Onde mexer

- Páginas/rotas: `src/app/` (API em `src/app/api/*/route.ts`)
- Banco: `prisma/schema.prisma` (adicione os models; o container roda `prisma db push` ao subir)
- Cliente do banco: `import { prisma } from "@/lib/db"`
- Variáveis de ambiente novas: ponha em `.env` e repasse em `docker-stack.yml` (bloco `environment` do `hb-app`)

## Deploy (na vps-rmos)

```bash
ssh root@100.76.152.47
cd /root/hackbrasil && ./deploy.sh
```

O `deploy.sh` faz build com `build-limitado` (obrigatório nesta VPS; nunca use `docker build` puro), sobe **apenas** a stack `hackbrasil` com `docker stack deploy` e espera o health responder. Na primeira vez cria o `.env` com senha aleatória.

## Limites de recursos

| Serviço | CPU | Memória |
|---|---|---|
| hb-app | 1.0 | 1 GB |
| hb-db | 0.5 | 512 MB |

## Operação

```bash
docker stack services hackbrasil
docker service logs -f hackbrasil_hb-app
docker service ps hackbrasil_hb-app --no-trunc
docker stack rm hackbrasil    # derruba só esta stack (o volume hackbrasil_pgdata permanece)
```

## Regras da VPS

Esta VPS roda o MeuMaitre e outros projetos em produção. Não mexa em nada fora da stack `hackbrasil`, não use `docker system prune` e faça todo build com `build-limitado`.

## DNS

`*.rapidim.mobi` já aponta para esta VPS (72.60.53.252), então nenhum registro novo é necessário. Para usar outro domínio: crie um registro A para o IP acima e troque `APP_HOST` no `.env`.

## Como trabalhar hoje

1. Clone o repositório:

```bash
git clone https://github.com/paulohmbrn/hackbr2026.git
cd hackbr2026
```

2. Trabalhe numa branch, faça commit e envie para o GitHub (depois junte na `main`):

```bash
git checkout -b minha-feature
# ... edite o código ...
git add .
git commit -m "descrição da mudança"
git push -u origin minha-feature
# quando estiver pronto, faça merge na main (PR no GitHub ou localmente):
git checkout main && git pull && git merge minha-feature && git push
```

3. Publique na VPS (precisa de acesso SSH à vps-rmos):

```bash
ssh root@100.76.152.47
cd /root/hackbrasil && git pull && ./deploy.sh
```

O deploy leva cerca de 5 minutos e termina mostrando `[deploy] OK: https://hackbrasil.rapidim.mobi`. Confira depois em https://hackbrasil.rapidim.mobi/api/health.

**Nunca faça commit do arquivo `.env`** (ele tem a senha do banco e já está no `.gitignore`).
