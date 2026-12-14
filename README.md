# dxmonitor（パイロット版）

D-STAR / DMR / YSF のホットスポット連携ソフト（Raspberry Pi 64bit / arm64）。

個人の研究・実験を目的に公開しています。利用は自己責任でお願いします。

## Raspberry Pi OS（64bit）の準備

dxmonitor を入れる前に、Raspberry Pi に 64bit の OS を書き込んでおきます。**Debian trixie 以降**の Raspberry Pi OS（64-bit）が必要です（画面を使わないので Lite で十分）。

1. 別の PC に [Raspberry Pi Imager](https://www.raspberrypi.com/software/) を入れて起動する。
2. 「OS」で **Raspberry Pi OS (64-bit)**（デスクトップが要らなければ **Lite (64-bit)**）を選ぶ。Imager の最新版なら trixie ベース。
3. 「ストレージ」で microSD カードを選ぶ。
4. 設定（歯車アイコン）で、ホスト名・ユーザー名とパスワード・Wi-Fi（SSID／パスワード／国）を入れ、**SSH を有効**にする。
5. 書き込み、終わったら microSD を Pi に挿して起動する。

起動したら、同じネットワークの PC から SSH で入ります。

```
ssh <ユーザー名>@<ホスト名>.local
```

SSH で入れたら、下の「インストール」に進んでください。

## インストール

Raspberry Pi（64bit OS）で次のコマンドを実行してください。

```
curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor/main/get_run.sh | sudo bash
```

途中で利用条件と、3 つの個別の同意（MMDVM＝電波を使う／SoftAMBE＝ソフトのボコーダー／NEC リスト）を聞きます。
同意しなかったものは入りません（前から入っていれば止めて退避します）。

版を指定する場合：

```
curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor/main/get_run.sh | sudo bash -s 20261208m
```

質問なしで入れる場合（同意するものだけ yes を付ける。付けないものは「同意しない」になります）：

```
curl -sL https://raw.githubusercontent.com/ji2tab/dxmonitor/main/get_run.sh | sudo DXH_AGREE=yes DXH_MMDVM_AGREE=yes DXH_SOFT_AMBE_AGREE=yes DXH_NEC_AGREE=yes bash
```

## 必要なもの

- Raspberry Pi（64bit OS、Debian trixie 以降）
- MMDVM HAT（電波を使う場合）
- AMBEserver または同等のハードウェアボコーダー（推奨）

MMDVM やソフトウェアボコーダーは同梱していません。インストール時の案内に従い、
同意のうえ各自で導入してください。

## 利用条件

[LICENSE](LICENSE) を確認してください。再配布・転売・二次利用は禁止です。
