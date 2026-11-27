#!/usr/bin/env bash
set -euo pipefail

if ! command -v idf.py >/dev/null 2>&1; then
  echo "Khong tim thay idf.py. Hay cai ESP-IDF >= 6.0.1 va source export.sh truoc." >&2
  exit 2
fi
if [[ -z "${IDF_PATH:-}" ]]; then
  echo "IDF_PATH chua duoc thiet lap. Hay source export.sh cua ESP-IDF." >&2
  exit 2
fi
python3 scripts/build.py custom/xiaozhi-s3-n16r8-tft24 \
  --name xiaozhi-s3-n16r8-tft24 --language vi-VN
