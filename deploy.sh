#!/usr/bin/env bash
# Rebuild (via build-limitado) + redeploy SOMENTE a stack "hackbrasil". Uso: ./deploy.sh
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  echo "[deploy] .env não existe: criando a partir de .env.example com senha aleatória"
  PASS=$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 24)
  sed "s/troque-esta-senha/$PASS/g" .env.example > .env
  chmod 600 .env
fi
set -a; . ./.env; set +a

export IMAGE_TAG=$(date +%Y%m%d%H%M%S)
echo "[deploy] build hackbrasil-app:$IMAGE_TAG (build-limitado)"
build-limitado -t "hackbrasil-app:$IMAGE_TAG" -t hackbrasil-app:latest .

echo "[deploy] docker stack deploy hackbrasil"
docker stack deploy --detach=true --with-registry-auth -c docker-stack.yml hackbrasil

echo "[deploy] aguardando health..."
for i in $(seq 1 40); do
  if curl -fsS "https://$APP_HOST/api/health" >/dev/null 2>&1; then
    echo "[deploy] OK: https://$APP_HOST  ($(curl -fsS https://$APP_HOST/api/health))"
    # limpa só imagens antigas deste projeto (mantém as 3 mais recentes)
    docker images hackbrasil-app --format '{{.Tag}}' | grep -E '^[0-9]{14}$' | sort -r | tail -n +4 | xargs -r -I{} docker rmi hackbrasil-app:{} >/dev/null 2>&1 || true
    exit 0
  fi
  sleep 5
done
echo "[deploy] ATENÇÃO: health ainda não respondeu. Veja: docker service ps hackbrasil_hb-app --no-trunc ; docker service logs hackbrasil_hb-app"
exit 1
