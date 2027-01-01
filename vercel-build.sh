#!/bin/bash
set -e

echo "=== Installing Flutter SDK ==="
FLUTTER_SDK_PATH="$HOME/flutter"
if [ ! -d "$FLUTTER_SDK_PATH" ]; then
  git clone --branch stable https://github.com/flutter/flutter.git $FLUTTER_SDK_PATH
fi

# Fix: Git menolak repo Flutter karena owner berbeda (Vercel jalan sebagai root)
git config --global --add safe.directory "$FLUTTER_SDK_PATH"

export PATH="$FLUTTER_SDK_PATH/bin:$PATH"

echo "=== Flutter version ==="
flutter --version

echo "=== Writing .env from Vercel env vars ==="
echo "SUPABASE_URL=$SUPABASE_URL" > .env
echo "SUPABASE_PUBLISHABLE_KEY=$SUPABASE_PUBLISHABLE_KEY" >> .env

echo "=== Getting dependencies ==="
flutter pub get

echo "=== Building web ==="
flutter build web --release 2>&1 | tee build.log

echo "=== Build complete ==="