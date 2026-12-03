#!/usr/bin/env bash
set -euo pipefail

# Script para atualizar hash e versão do programa com base na pagina oficial

LATEST_VER=$(curl -fsSL https://uaitex.uaifisica.com.br/ | tr '\n' ' ' | grep -oP 'Ubuntu,\s*Mint\s*e\s*Debian.*?UaiTex-\K[0-9]+(?:\.[0-9]+)+(?:-[a-zA-Z0-9]+)?(?=-Linux-)' | head -n 1)
URL="https://uaitex.uaifisica.com.br/downloads/UaiTex-${LATEST_VER}-Linux-x86_64-Instalador.run"

RAW_HASH=$(nix-prefetch-url "$URL")
SRI_HASH=$(nix hash convert --hash-algo sha256 --to sri "$RAW_HASH")

sed -i "s/version = \".*\";/version = \"${LATEST_VER}\";/" package.nix
sed -i "s|hash = \".*\";|hash = \"${SRI_HASH}\";|" package.nix

echo "Atualizado para v${LATEST_VER} (${SRI_HASH})"

