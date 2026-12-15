#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK was not found. Install Flutter 3.44+ first." >&2
  exit 1
fi

if [[ ! -d android || ! -d ios ]]; then
  flutter create --platforms=android,ios --org com.youmate --project-name youmate .
else
  echo "Android and iOS runner folders already exist; leaving them unchanged."
fi

flutter pub get
