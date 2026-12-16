#!/usr/bin/env bash
# 구글 시트(시설조사표) 내용이 바뀌었는지 확인하고, 바뀌었으면 updated.json 날짜를 오늘(한국 시간)로 고칩니다.
set -euo pipefail
SHEET_ID="1aPuv-n9TAVRvD9o2cVHSIdS08q1Fud7qNdZ_PIiN8Hg"
SHEET_GID="940449783"
URL="https://docs.google.com/spreadsheets/d/${SHEET_ID}/gviz/tq?tqx=out:csv&gid=${SHEET_GID}&headers=3"

csv="$(curl -fsSL --retry 3 "$URL")"
[ -n "$csv" ] || { echo "시트가 비어 있음"; exit 1; }
hash="$(printf '%s' "$csv" | sha256sum | cut -d' ' -f1)"

old=""
[ -f updated.json ] && old="$(python3 -c 'import json;print(json.load(open("updated.json")).get("hash",""))')"
if [ "$hash" = "$old" ]; then echo "변경 없음"; exit 0; fi

today="$(TZ=Asia/Seoul date +%Y.%m.%d)"
printf '{\n  "date": "%s",\n  "hash": "%s"\n}\n' "$today" "$hash" > updated.json
echo "변경됨 → $today"
