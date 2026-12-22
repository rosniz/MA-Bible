#!/bin/bash
# Déploiement de l'API sur le VPS. Lancé par GitHub Actions via une clé SSH
# dont la seule commande autorisée est ce script (forced command).
#
# Tout est dans main() : bash lit la fonction entière avant de l'exécuter,
# donc le `git pull` qui met à jour ce fichier ne perturbe pas l'exécution.

main() {
  set -euo pipefail

  local backend_dir repo_dir compose port prev new code
  backend_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  repo_dir="$(dirname "$backend_dir")"
  compose=(docker compose -f "$backend_dir/docker-compose.vps.yml" --env-file "$backend_dir/.env.vps")

  # Un seul déploiement à la fois.
  exec 9>/tmp/ma-bible-deploy.lock
  flock -n 9 || { echo "❌ Un déploiement est déjà en cours."; exit 1; }

  port="$(grep -E '^API_PORT=' "$backend_dir/.env.vps" | cut -d= -f2)"
  port="${port:-8010}"

  prev="$(git -C "$repo_dir" rev-parse HEAD)"
  echo "📥 Mise à jour du code (actuel : ${prev:0:7})..."
  git -C "$repo_dir" fetch --quiet origin main
  git -C "$repo_dir" merge --ff-only --quiet origin/main
  new="$(git -C "$repo_dir" rev-parse HEAD)"
  echo "   → ${new:0:7} : $(git -C "$repo_dir" log -1 --format=%s)"

  build_and_wait() {
    "${compose[@]}" up -d --build --remove-orphans
    echo "⏳ Attente de l'API sur 127.0.0.1:$port..."
    for _ in $(seq 1 40); do
      code="$(curl -s -o /dev/null -w '%{http_code}' \
        -H 'Host: bible-api.visiontech.vision' -H 'X-Forwarded-Proto: https' \
        "http://127.0.0.1:$port/api/schema/" || true)"
      [ "$code" = "200" ] && return 0
      sleep 3
    done
    return 1
  }

  if build_and_wait; then
    echo "✅ Déployé : ${new:0:7}"
    docker image prune -f >/dev/null
    exit 0
  fi

  echo "❌ L'API ne répond pas après le déploiement de ${new:0:7}. Logs :"
  docker logs --tail 50 mabible_web_prod || true
  if [ "$prev" != "$new" ]; then
    echo "↩️  Retour à ${prev:0:7}..."
    git -C "$repo_dir" reset --hard --quiet "$prev"
    build_and_wait && echo "↩️  Version précédente restaurée." || echo "🚨 Le rollback a aussi échoué !"
  fi
  exit 1
}

main "$@"
