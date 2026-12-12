# CLAUDE.md
このファイルはSunriseプロジェクトのうち、「Sunrise-Client」に関するものです。
Sunrise-Clientに関する作業をする前に必ず本ファイルを確認してください。

---

# 1. Sunrise-Clientの概要
- プロジェクト名：Sunrise-Client

## 概要
- `[プロジェクトの目的・役割を記載]`
#### 目的
- Sunrise-Serverにリクエストを行い、タイマーの設定、開閉の指示、デバイスのバッテリー残量などを問い合わせる。

## 主な機能
- 月曜日〜日曜日のカーテン開閉時間を設定する。
	- 一つの曜日につき一つの開閉時間を設定する。
- 家の外からカーテンの開閉を行う。

## 対象ユーザー
- 自分

---

# 2. 技術スタック

本プロジェクトでは以下の技術を使用します。

- 言語
	- Swift
- フレームワーク
	- SwiftUI : UIの実装に用いる
	- grpc-swift2 : gRPC実装用ライブラリ
	- grpc-swift-protobuf : SwiftProtobufプラグインを使用するために使用
	- grpc-swift-nio-transport : gRPCの通信路（HTTP/2）の実装として使用
- テスト：Swift Testing
- 実行環境
	- サーバとの通信について
		- このアプリが通信を行うサーバは、「Talescale」というアプリによってVPN接続されているPCで動作する。
		- サーバとの通信は、gRPCによって行う。protoファイルは、プロジェクトのルートに、`proto`ディレクトリが存在し、そこに存在する。
	- デバイスとの通信について
		- デバイスへ要求を行う場合は、サーバに送信をする。

既存の技術構成を尊重し、明示的な指示がない限り、新しい技術やライブラリを勝手に導入しないでください。

---
# 3. サーバと行う通信一覧

すでにプロジェクト内で同一の機能が存在する場合、それらの機能をこの関数にまとめて下さい。
- setTimer
	- 設定したタイマー情報を、gRPCを用いてサーバに送信する。
- openCurtain
	- カーテンを開くように、サーバにリクエストを行う。もしカーテンがすでに開いている場合、エラーを返す。
- closeCurtain
	- カーテンを閉じるように、サーバにリクエストを行う。もしカーテンがすでに閉じている場合、エラーを返す。
- getBattery
	- 現在のバッテリー残量を取得する。
- nextTimer
	- 次の開閉時間をサーバに問い合わせる。
- getTimer
	- サーバに保存されている曜日ごとのタイマー設定を取得する。

# 4. 実装するエラー

エラーは以下のものを想定する
```
DeviceNotResponse : デバイスからの応答がない（サーバからの応答はある）
ServerNotResponse : サーバからの応答がない（デバイスが応答したかどうかはわからない）
```
このエラーは、`/proto/common/error.proto`に定義される。
エラーは必要に応じて、順次追加を行う。追加する場合は、許可を得る。

# 5. 画面構成

画面は以下の４つで構成される。

```
- NextTimerView : 次の開閉時間を取得する。この画面でnextTimerの実行を行う
	- アプリ起動時にはこの画面が表示される。画面の表示時にnextTimerを呼び出す。
- WeekSetupView : カーテンのタイマー設定のセットアップを行う。setTimerの実行がここで行われる。
	- 画面の表示時にgetTimerを呼び出し、サーバの設定を読み込む。読み込みに失敗した場合は送信できない。
- OpenCloseView : カーテンの開閉が行われる。openCurtain, closeCurtainの実行がここで行われる。
- SettingView : 通信を行うサーバのIPv4アドレスとポート番号の設定が行われる。ポート番号の初期値は50051。
```

ディレクトリ構成は以下の通り、役割ごとの構成とする。
```
Sunrise-Client/
├── App/
│	└── Sunrise-ClientApp.swift
├── View/
│	├── NextTimerView.swift
│	├── WeekSetupView.swift
│	├── OpenCloseView.swift
│	└── SettingView.swift
├── Component/
│	└── // ButtonなどのUI部品を記述するファイルは`Component/`下に置く
├── ViewModel/
│	└── // 各ViewのViewModelを定義
├── api/
│	└── grpc.swift// gRPCクライアントなど
└── CLAUDE.md

```

# 6. アーキテクチャ

アーキテクチャはMVVMを採用する。
各Viewに対して一つのViewModelを使用する。
rpc呼び出しに関係のあるものはapi.swiftに記述し、各ViewModelは、gRPC用クラスの共通インスタンスから呼び出しを行う。

# 7. ビルド時
ビルド時は、SwiftProtobufプラグインを用いて、protoファイルからswiftコードを生成する。
protoファイルはSunrise-Client外に存在するため、使用するprotoファイルのシンボリックリンクを作成する。外側のprotoファイルの変更内容を反映させるシェルスクリプトをビルド時に実行する設定にする。
また、以下のような形式で、使用するprotoファイルについて、rsyncで同期できるようにする
```
rsync -au --include="*/" --include="*.proto" --exclude="*" "/プロジェクト外のパス/" "${SRCROOT}/Protos/"
```
ファイルのアクセス権限は、Sunrise-Client下のprotoに対するシンボリックリンクは、すべてwrite権限は与えられていない設定とする。
また、使用するprotoファイルは、以下の通りである。
- common/ 以下の全てのprotoファイル
- server-client/ 以下の全てのprotoファイル

実装は、Xcodeのビルドフェーズ「Sync and Generate Protos」で行う。
- `../proto/` の上記ファイルを `Protos/` にrsyncで同期し、同期したprotoファイルの書き込み権限を外す。
- Homebrewの `protoc`、`protoc-gen-swift`、`protoc-gen-grpc-swift-2` で、`Curtain/Generated/` にSwiftコードを生成する（クライアント用のコードのみ）。
- `Curtain/Generated/` 以下は自動生成のため、直接編集しない。

# 7. その他

その他についてのルールは、全体のプロジェクトのルートにあるCLAUDE.mdを参照して下さい。