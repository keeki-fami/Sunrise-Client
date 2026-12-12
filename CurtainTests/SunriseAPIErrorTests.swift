//
//  SunriseAPIErrorTests.swift
//  CurtainTests
//

import Foundation
import GRPCCore
import Testing
@testable import Curtain

struct SunriseResponseCheckerTests {

    private func error(_ code: Sunrise_Error_ErrorCode, _ description: String = "") -> Sunrise_Error_SunriseError {
        var e = Sunrise_Error_SunriseError()
        e.code = code
        e.description_p = description
        return e
    }

    @Test("OK の場合はエラーにならない")
    func ok() throws {
        try SunriseResponseChecker.check(hasCode: true, error(.ok))
    }

    @Test("エラーコードを SunriseClientError に変換する")
    func errorCodes() {
        #expect(throws: SunriseClientError.deviceNotResponse) {
            try SunriseResponseChecker.check(hasCode: true, error(.devicenotactivate))
        }
        #expect(throws: SunriseClientError.serverNotResponse) {
            try SunriseResponseChecker.check(hasCode: true, error(.servernotactivate))
        }
        #expect(throws: SunriseClientError.unexpectedResponse("already open")) {
            try SunriseResponseChecker.check(hasCode: true, error(.unspecified, "already open"))
        }
        #expect(throws: SunriseClientError.unexpectedResponse("")) {
            try SunriseResponseChecker.check(hasCode: true, error(.UNRECOGNIZED(42)))
        }
    }

    @Test("エラーコードがない応答はエラーになる")
    func missingCode() {
        #expect(throws: SunriseClientError.self) {
            try SunriseResponseChecker.check(hasCode: false, error(.ok))
        }
    }

    @Test("接続できない・時間切れの場合はサーバ無応答になる")
    func transportErrors() {
        #expect(SunriseResponseChecker.mapTransportError(RPCError(code: .unavailable, message: "")) == .serverNotResponse)
        #expect(SunriseResponseChecker.mapTransportError(RPCError(code: .deadlineExceeded, message: "")) == .serverNotResponse)
        #expect(SunriseResponseChecker.mapTransportError(URLError(.cannotConnectToHost)) == .serverNotResponse)
    }

    @Test("その他の gRPC エラーは想定外の応答になる")
    func otherRPCError() {
        let mapped = SunriseResponseChecker.mapTransportError(RPCError(code: .unimplemented, message: ""))
        guard case .unexpectedResponse = mapped else {
            Issue.record("unexpectedResponse になるべき: \(mapped)")
            return
        }
    }
}

struct SunriseGRPCClientTests {

    private func makeClient(_ config: ServerConfig?) throws -> (SunriseGRPCClient, UserDefaults, String) {
        let suite = "SunriseGRPCClientTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        let store = ServerConfigStore(defaults: defaults)
        if let config { store.save(config) }
        return (SunriseGRPCClient(configStore: store, timeout: .seconds(2)), defaults, suite)
    }

    @Test("サーバのアドレスが未設定の場合は通信せずにエラーになる")
    func addressNotSet() async throws {
        let (client, defaults, suite) = try makeClient(nil)
        defer { defaults.removePersistentDomain(forName: suite) }
        await #expect(throws: SunriseClientError.invalidServerAddress) {
            try await client.nextTimer()
        }
    }

    @Test("サーバが起動していない場合はサーバ無応答になる")
    func serverNotRunning() async throws {
        // ローカルで何も待ち受けていないポートに接続する
        let (client, defaults, suite) = try makeClient(ServerConfig(ipv4Address: "127.0.0.1", port: 1))
        defer { defaults.removePersistentDomain(forName: suite) }
        await #expect(throws: SunriseClientError.serverNotResponse) {
            try await client.openCurtain()
        }
    }
}
