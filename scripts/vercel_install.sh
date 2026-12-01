#!/usr/bin/env bash
set -euo pipefail

# Install Flutter stable SDK on Vercel build container (reuses cached dir if present)
FLUTTER_DIR="${VERCEL_FLUTTER_DIR:-$HOME/flutter}"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "Installing Flutter stable SDK into $FLUTTER_DIR..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
flutter config --enable-web --no-analytics
flutter pub get
