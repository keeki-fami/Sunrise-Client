<h1 align="center">
	Sunrise-Client
</h1>

## 概要
Sunrise-Server と gRPC で通信し、カーテンのタイマー設定・開閉を行う iOS アプリです。

## 導入手順
1. ビルド時に proto ファイルから Swift コードを生成するため、以下をインストールする。
   ```sh
   brew install protobuf swift-protobuf protoc-gen-grpc-swift
   ```
2. `Curtain.xcodeproj` を Xcode で開き、ビルドする。
   - ビルド時に `../proto/` が `Protos/` に同期され、`Curtain/Generated/` に Swift コードが生成される。
3. アプリの Setting 画面で、サーバの IPv4 アドレスとポート番号（初期値 50051）を設定する。

## テスト
```sh
xcodebuild -project Curtain.xcodeproj -scheme Curtain -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```
