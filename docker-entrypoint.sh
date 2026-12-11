#!/bin/sh
set -e
echo "[hackbrasil] aplicando schema (prisma db push)..."
prisma db push --skip-generate || echo "[hackbrasil] AVISO: db push falhou (se for perda de dados, rode manualmente com --accept-data-loss)"
exec node server.js
