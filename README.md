# Igravity

Google Antigravity の Remote Control（antigravity.google.com）を iPhone で使うためのアプリです。
LiveContainer でのサイドロードを前提にしています。

## できること

- antigravity.google.com をアプリ内で表示（ログイン状態は保存）
- 戻る・進む・ホーム・再読み込みのツールバー、引っ張って更新、スワイプで戻る
- ログイン用ポップアップ、画像・ファイルの添付
- 設定: ホームURLの変更、デスクトップ表示、Safariで開く、ログアウト

PC 側の Antigravity で Remote Control を有効にしておく必要があります（Google AI Pro / Ultra）。

## インストール

1. GitHub の Actions タブで最新の「Build IPA」を開き、`Igravity-ipa` をダウンロードして解凍する
2. 出てきた `Igravity.ipa` を iPhone の「ファイル」に保存する
3. LiveContainer を開き、右上の「+」から `Igravity.ipa` を選んで追加する
4. LiveContainer のアプリ一覧から Igravity を起動する

## 注意

Google は埋め込み WebView からのログインを拒否することがあります。アプリは Safari と同じ User-Agent を送りますが、
ログインできない場合は設定の「Safariで開く」を使ってください。

## ビルド

```sh
brew install xcodegen
xcodegen generate
open Igravity.xcodeproj
```

アイコンは `python3 scripts/icon.py Igravity/Assets.xcassets/AppIcon.appiconset/icon.png` で再生成できます。
