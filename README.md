# dxmonitor（パイロット版）

D-STAR / DMR / YSF のホットスポット連携ソフト（Raspberry Pi 64bit / arm64）。

個人の研究・実験を目的に公開しています。利用は自己責任でお願いします。

## インストール

Raspberry Pi（64bit OS）で次のコマンドを実行してください。

```
curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor/main/get_run.sh | sudo bash
```

版を指定する場合：

```
curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor/main/get_run.sh | sudo bash -s 20261208m
```

## 必要なもの

- Raspberry Pi（64bit OS、Debian trixie 以降）
- MMDVM HAT（電波を使う場合）
- AMBEserver または同等のハードウェアボコーダー（推奨）

MMDVM やソフトウェアボコーダーは同梱していません。インストール時の案内に従い、
同意のうえ各自で導入してください。

## 利用条件

[LICENSE](LICENSE) を確認してください。再配布・転売・二次利用は禁止です。
