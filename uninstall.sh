#!/bin/bash
# uninstall.sh — dxmonitor（初版）を機械から消す
#   sudo bash uninstall.sh         … 本体とサービスを消す。設定は残す（公開版２ へ移るときはこちら）
#   sudo bash uninstall.sh --all   … 設定・MMDVM-Host・ボコーダー・利用者 dstar も消す
#   --yes を足すと、確認を聞かずに進みます
set -euo pipefail

ALL=0; YES=0
for a in "${@:-}"; do
  case "$a" in
    "")        ;;
    --all)     ALL=1 ;;
    --yes|-y)  YES=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "知らない引数: $a"; exit 1 ;;
  esac
done

[ "$(id -u)" = 0 ] || { echo "root で動かしてください:  sudo bash uninstall.sh"; exit 1; }

DX_DIR=/opt/dstar_ambe
OLED_DIR=/opt/dxhotspot
MMDVM_DIR=/opt/MMDVMHost
VOC_DIR=/opt/vocoders
STATE_DIR=/var/lib/dxmonitor
SDDIR=/usr/lib/systemd/system-shutdown; [ -d /usr/lib/systemd ] || SDDIR=/lib/systemd/system-shutdown

SVC_UNITS="dstar-live.service dxhotspot.service mmdvm-host.service
dmrids-update.timer dmrids-update.service dxmonitor-update.service
dxhotspot-oled.service dmrgateway.service"

# ---- 今 入っているもの
VER=""; [ -f "$STATE_DIR/version" ] && VER=$(head -c 32 "$STATE_DIR/version" | tr -d ' \n\r')
UIB=$(sed -n "s/^const UI_BUILD='\([^']*\)'.*/\1/p" "$DX_DIR/static/app.js" 2>/dev/null | head -1 || true)

echo "== 今の状態 =="
echo "  版の控え ($STATE_DIR/version): ${VER:-（無し）}"
echo "  画面の版 (UI_BUILD)          : ${UIB:-（無し）}"
if [ ! -d "$DX_DIR" ] && [ ! -d "$OLED_DIR" ]; then
  echo "  dxmonitor は入っていないようです。"
fi
echo

echo "== 消すもの =="
echo "  サービス   : $(echo $SVC_UNITS | tr '\n' ' ')"
echo "  実行ファイル: /usr/local/bin/dmrids-update /usr/local/sbin/dxhotspot-wifi"
echo "               /usr/local/sbin/dxmonitor-update $SDDIR/dxhotspot-oled"
echo "  設定の断片 : /etc/sudoers.d/dxhotspot /etc/udev/rules.d/60-dxhotspot-i2c.rules"
if [ "$ALL" = 1 ]; then
  echo "  フォルダ   : $DX_DIR $OLED_DIR $MMDVM_DIR $VOC_DIR /opt/DMRGateway $STATE_DIR"
  echo "  そのほか   : /var/log/dxmonitor-install.log、利用者 dstar"
  echo
  echo "  ※ --all なので、設定（config.ini・hotspot.ini・MMDVM-Host.ini）も消えます。"
else
  echo "  フォルダ   : $DX_DIR と $OLED_DIR の中身（下の「残すもの」を除く）"
  echo
  echo "== 残すもの =="
  printf '  %-26s %s\n' "$DX_DIR/config.ini"    "（局・運用の設定）"
  printf '  %-26s %s\n' "$OLED_DIR/hotspot.ini" "（画面・Wi-Fi の設定）"
  printf '  %-26s %s\n' "$MMDVM_DIR"            "（MMDVM-Host 本体と MMDVM-Host.ini）"
  printf '  %-26s %s\n' "$VOC_DIR"              "（ボコーダー）"
fi
echo
echo "== どちらでも触らないもの =="
echo "  apt で入れた package、mosquitto、起動設定 (config.txt の dtoverlay=disable-bt)、hciuart"
echo "  これらは手で戻してください。"
echo

if [ "$YES" != 1 ]; then
  # curl ... | sudo bash でも聞けるように、標準入力ではなく端末そのものから読む
  if exec 3</dev/tty 2>/dev/null; then
    t=""
    read -r -p "進めてよければ y を入力してください [y/N]: " t <&3 || true
    exec 3<&-
    case "${t:-}" in y|Y) ;; *) echo "やめました（何も消していません）"; exit 0 ;; esac
  else
    echo "端末が無いので止めました。--yes を足してください（何も消していません）"; exit 1
  fi
fi

say() { echo "-- $*"; }

# ---- サービスを止めて消す
say "サービスを止めます"
for s in $SVC_UNITS; do systemctl disable --now "$s" >/dev/null 2>&1 || true; done
for s in $SVC_UNITS; do rm -f "/etc/systemd/system/$s"; done
systemctl daemon-reload || true
systemctl reset-failed >/dev/null 2>&1 || true

# ---- 実行ファイル・設定の断片
say "実行ファイルと設定の断片を消します"
rm -f /usr/local/bin/dmrids-update \
      /usr/local/sbin/dxhotspot-wifi \
      /usr/local/sbin/dxmonitor-update \
      "$SDDIR/dxhotspot-oled"
rm -f /etc/sudoers.d/dxhotspot
rm -f /etc/udev/rules.d/60-dxhotspot-i2c.rules
udevadm control --reload >/dev/null 2>&1 || true

# ---- 本体
keep_only() {                      # keep_only <フォルダ> <残すファイル名>...
  local d="$1"; shift
  [ -d "$d" ] || return 0
  local keep=" $* " n b
  for n in "$d"/* "$d"/.[!.]*; do
    [ -e "$n" ] || [ -L "$n" ] || continue
    b=$(basename "$n")
    case "$keep" in *" $b "*) continue ;; esac
    rm -rf "$n"
  done
}

if [ "$ALL" = 1 ]; then
  say "フォルダを消します"
  rm -rf "$DX_DIR" "$OLED_DIR" "$MMDVM_DIR" "$VOC_DIR" /opt/DMRGateway "$STATE_DIR"
  rm -f /var/log/dxmonitor-install.log
  if id dstar >/dev/null 2>&1; then
    say "利用者 dstar を消します"
    userdel -r dstar >/dev/null 2>&1 || userdel dstar >/dev/null 2>&1 || true
  fi
else
  say "本体を消します（設定は残します）"
  keep_only "$DX_DIR"   config.ini
  keep_only "$OLED_DIR" hotspot.ini
  rm -f "$STATE_DIR/version"          # もう入っていないので版の控えは消す
fi

echo
echo "== 終わりました =="
if [ "$ALL" = 1 ]; then
  echo "初版は全部消えました。"
else
  echo "初版の本体は消えました。設定は残してあります:"
  [ -f "$DX_DIR/config.ini" ]   && echo "  $DX_DIR/config.ini"
  [ -f "$OLED_DIR/hotspot.ini" ] && echo "  $OLED_DIR/hotspot.ini"
  echo
  echo "公開版２ を入れるときは、この機械で:"
  echo "  curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor2/main/get_run.sh | sudo bash"
  echo "残した config.ini は、公開版２ の側で新しい書き方に直されます。"
fi
