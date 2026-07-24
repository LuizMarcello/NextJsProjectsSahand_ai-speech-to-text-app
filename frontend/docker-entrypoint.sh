#!/bin/sh
set -e

cd /app

# Instala dependências no volume na primeira subida ou quando package-lock.json mudar.
LOCK_HASH=$(md5sum package-lock.json 2>/dev/null | cut -d' ' -f1)
STORED_HASH=$(cat node_modules/.ready 2>/dev/null || true)
if [ ! -d node_modules ] || [ "$LOCK_HASH" != "$STORED_HASH" ]; then
  echo ">> Instalando dependências (npm ci)..."
  mkdir -p node_modules
  find node_modules -mindepth 1 -delete 2>/dev/null || true
  npm ci --no-audit --no-fund --cache /tmp/.npm
  echo "$LOCK_HASH" > node_modules/.ready
  echo ">> Dependências instaladas."
fi

# Webpack (não Turbopack): hot reload confiável com polling em bind mounts no Windows.
# O script "dev" do package.json usa --turbo (ok fora do Docker).
exec npx next dev --webpack -H 0.0.0.0 -p 3000
