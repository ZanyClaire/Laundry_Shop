#!/usr/bin/env bash
set -euo pipefail

# One-command deploy to Vercel from macOS/Linux
# Usage: ./scripts/deploy_vercel.sh [--preview]
MODE="--prod"
if [ "${1:-}" = "--preview" ]; then
  MODE=""
fi

echo "1/2 Building Tide & Fold Flutter Web release..."
flutter pub get
flutter build web --release --no-wasm-dry-run \
  --dart-define=BACKEND_MODE="${BACKEND_MODE:-local}" \
  --dart-define=REST_BASE_URL="${REST_BASE_URL:-}" \
  --dart-define=SUPABASE_URL="${SUPABASE_URL:-}" \
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}" \
  --dart-define=FIREBASE_PROJECT_ID="${FIREBASE_PROJECT_ID:-}" \
  --dart-define=FIREBASE_API_KEY="${FIREBASE_API_KEY:-}" \
  --dart-define=PAYMONGO_PUBLIC_KEY="${PAYMONGO_PUBLIC_KEY:-}" \
  --dart-define=DEMO_MODE="${DEMO_MODE:-true}"

echo "2/2 Deploying build/web to Vercel..."
cp scripts/vercel_static.json build/web/vercel.json
if [ -n "${VERCEL_TOKEN:-}" ]; then
  npx --yes vercel $MODE --yes --token "$VERCEL_TOKEN" build/web
else
  npx --yes vercel $MODE build/web
fi
