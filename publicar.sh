#!/usr/bin/env bash
# Publica el repositorio actual en GitHub y habilita GitHub Pages (rama main, raíz).
# Uso:
#   gh auth login
#   bash publicar.sh [nombre-repo] [public|private]
set -euo pipefail

REPO_NAME="${1:-prestamos-abonos-pwa}"
VISIBILITY="${2:-public}"

if ! gh auth status >/dev/null 2>&1; then
  echo "ERROR: no hay sesión de GitHub. Ejecuta primero: gh auth login"
  exit 1
fi

GH_USER="$(gh api user --jq .login)"
REMOTE="https://github.com/${GH_USER}/${REPO_NAME}.git"

git branch -M main

if gh repo view "${GH_USER}/${REPO_NAME}" >/dev/null 2>&1; then
  echo "El repositorio ya existe: ${REMOTE}"
  git remote remove origin 2>/dev/null || true
  git remote add origin "${REMOTE}"
  git push -u origin main
else
  echo "Creando repositorio ${GH_USER}/${REPO_NAME} (${VISIBILITY})..."
  gh repo create "${GH_USER}/${REPO_NAME}" "--${VISIBILITY}" --source=. --remote=origin --push
fi

echo "Activando GitHub Pages (main / raíz)..."
if gh api "repos/${GH_USER}/${REPO_NAME}/pages" >/dev/null 2>&1; then
  echo "Pages ya estaba activado."
else
  gh api "repos/${GH_USER}/${REPO_NAME}/pages" -X POST \
    -f "source[branch]=main" -f "source[path]=/" >/dev/null
fi

echo
echo "Listo. Espera ~1 minuto al primer build y abre:"
echo "https://${GH_USER}.github.io/${REPO_NAME}/"
