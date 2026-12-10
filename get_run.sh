#!/bin/bash
# get_run.sh — dxmonitor の Release から .run を取得してインストール
#   sudo bash get_run.sh           … 最新版
#   sudo bash get_run.sh 20261208m … 版を指定
set -euo pipefail

REPO="ji2tab/dxmonitor"
API="https://api.github.com/repos/$REPO"

if [ -n "${1:-}" ]; then
  echo "Release v$1 を探します…"
  REL=$(curl -sf "$API/releases/tags/v$1") || { echo "止: v$1 が見つかりません"; exit 1; }
else
  echo "最新の Release を探します…"
  REL=$(curl -sf "$API/releases" \
    | python3 -c "import json,sys
for r in json.load(sys.stdin):
    if any(a['name'].endswith('.run') for a in r.get('assets',[])):
        print(json.dumps(r)); break" 2>/dev/null)
  [ -n "$REL" ] || { echo "止: .run のある Release がありません"; exit 1; }
fi

RUN_NAME=$(echo "$REL" | python3 -c "import json,sys
for a in json.load(sys.stdin).get('assets',[]):
    if a['name'].endswith('.run'): print(a['name']); break" 2>/dev/null)
DL_URL=$(echo "$REL" | python3 -c "import json,sys
for a in json.load(sys.stdin).get('assets',[]):
    if a['name'].endswith('.run'): print(a['browser_download_url']); break" 2>/dev/null)
[ -n "$DL_URL" ] || { echo "止: .run がありません"; exit 1; }

# ダウンロードと展開はディスク上（/var/tmp）を使う（tmpfs の /tmp は Pi では小さい）
DL_DIR="${TMPDIR:-/var/tmp}"
echo "取得中… $RUN_NAME"
curl -sL "$DL_URL" -o "$DL_DIR/$RUN_NAME"

SIZE=$(stat -c%s "$DL_DIR/$RUN_NAME" 2>/dev/null || stat -f%z "$DL_DIR/$RUN_NAME" 2>/dev/null)
[ "$SIZE" -gt 1000000 ] || { echo "止: ファイルが小さすぎます"; rm -f "$DL_DIR/$RUN_NAME"; exit 1; }
chmod +x "$DL_DIR/$RUN_NAME"
trap 'rm -f "$DL_DIR/$RUN_NAME"' EXIT
echo "インストール… ($(du -h "$DL_DIR/$RUN_NAME" | cut -f1))"
# curl … | sudo bash で呼ばれると標準入力がこのスクリプト自身になり、インストーラが質問できない。
# 端末があれば端末から聞く（DXH_AGREE=yes を付けたときは、今までどおり聞かずに環境変数だけで入れる）
if [ ! -t 0 ] && [ "${DXH_AGREE:-}" != yes ] && { : </dev/tty; } 2>/dev/null; then
  TMPDIR="$DL_DIR" "$DL_DIR/$RUN_NAME" </dev/tty
else
  TMPDIR="$DL_DIR" "$DL_DIR/$RUN_NAME"
fi
