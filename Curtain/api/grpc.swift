//
//  grpc.swift
//  Curtain
//
//  Sunrise-Server との gRPC 通信。各 ViewModel は SunriseGRPCClient.shared を通して呼び出す。
//

import Foundation
import GRPCCore
import GRPCNIOTransportHTTP2
import SwiftProtobuf

/// サーバと行う通信。ViewModel のテストでモックに差し替えられるよう protocol にしている。
nonisolated protocol SunriseAPI: Sendable {
    /// 曜日ごとのタイマー設定をサーバに送信する
    func setTimer(_ timers: [DayTimer]) async throws
    /// サーバに保存されている曜日ごとのタイマー設定を取得する（日曜〜土曜の7件）
    func getTimer() async throws -> [DayTimer]
    /// カーテンを開く。すでに開いている場合はサーバがエラーを返す。
    func openCurtain() async throws
    /// カーテンを閉じる。すでに閉じている場合はサーバがエラーを返す。
    func closeCurtain() async throws
    /// バッテリー残量を取得する
    func getBattery() async throws -> String?
    /// 次の開閉時間を取得する。予定がない場合は nil。
    func nextTimer() async throws -> DayTimer?
}

nonisolated final class SunriseGRPCClient: SunriseAPI {
    static let shared = SunriseGRPCClient()

    private typealias ServiceClient = Sunrise_ServerClient_ServerClient.Client<HTTP2ClientTransport.TransportServices>

    private let configStore: ServerConfigStore
    private let timeout: Duration

    init(configStore: ServerConfigStore = ServerConfigStore(), timeout: Duration = .seconds(5)) {
        self.configStore = configStore
        self.timeout = timeout
    }

    func setTimer(_ timers: [DayTimer]) async throws {
        var request = Sunrise_ServerClient_SetTimerRequest()
        request.timerData = timers.map(TimerConverter.toProto)
        let response = try await call { client, options in
            try await client.setTimer(request, options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
    }

    func getTimer() async throws -> [DayTimer] {
        let response = try await call { client, options in
            try await client.getTimer(Google_Protobuf_Empty(), options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
        return try TimerConverter.weekTimers(from: response.timerData)
    }

    func openCurtain() async throws {
        let response = try await call { client, options in
            try await client.openCurtain(Google_Protobuf_Empty(), options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
    }

    func closeCurtain() async throws {
        let response = try await call { client, options in
            try await client.closeCurtain(Google_Protobuf_Empty(), options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
    }

    func getBattery() async throws -> String? {
        let response = try await call { client, options in
            try await client.getBattery(Google_Protobuf_Empty(), options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
        return response.hasBattery ? response.battery : nil
    }

    func nextTimer() async throws -> DayTimer? {
        let response = try await call { client, options in
            try await client.nextTimer(Google_Protobuf_Empty(), options: options)
        }
        try SunriseResponseChecker.check(hasCode: response.hasCode, response.code)
        return response.hasTimer ? try TimerConverter.fromProto(response.timer) : nil
    }

    /// 保存されたサーバ設定で接続し、1回の RPC を実行する。
    /// 呼び出し頻度が低いため、呼び出しごとに接続を作り、終了時に閉じる。
    private func call<Response: Sendable>(
        _ body: (ServiceClient, CallOptions) async throws -> Response
    ) async throws -> Response {
        let config = configStore.load()
        guard config.isValid else {
            throw SunriseClientError.invalidServerAddress
        }
        var options = CallOptions.defaults
        options.timeout = timeout

        do {
            // サーバとは Tailscale（暗号化された VPN）経由で通信するため、gRPC 自体は平文で接続する
            let transport = try HTTP2ClientTransport.TransportServices(
                target: .ipv4(address: config.ipv4Address, port: config.port),
                transportSecurity: .plaintext
            )
            return try await withGRPCClient(transport: transport) { grpcClient in
                try await body(ServiceClient(wrapping: grpcClient), options)
            }
        } catch {
            throw SunriseResponseChecker.mapTransportError(error)
        }
    }
}
