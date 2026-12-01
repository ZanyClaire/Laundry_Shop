#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${VERCEL_FLUTTER_DIR:-$HOME/flutter}"
export PATH="$FLUTTER_DIR/bin:$PATH"

echo "Building Tide & Fold Flutter Web release bundle for Vercel..."
flutter build web --release --no-wasm-dry-run \
  --dart-define=BACKEND_MODE="${BACKEND_MODE:-local}" \
  --dart-define=REST_BASE_URL="${REST_BASE_URL:-}" \
  --dart-define=SUPABASE_URL="${SUPABASE_URL:-}" \
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}" \
  --dart-define=FIREBASE_PROJECT_ID="${FIREBASE_PROJECT_ID:-}" \
  --dart-define=FIREBASE_API_KEY="${FIREBASE_API_KEY:-}" \
  --dart-define=PAYMONGO_PUBLIC_KEY="${PAYMONGO_PUBLIC_KEY:-}" \
  --dart-define=DEMO_MODE="${DEMO_MODE:-true}"

test -f build/web/index.html
echo "✓ Tide & Fold Web release ready in build/web"
