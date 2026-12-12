//
//  ServerConfigTests.swift
//  CurtainTests
//

import Foundation
import Testing
@testable import Curtain

struct ServerConfigTests {

    @Test("正しい IPv4 アドレスを受け付ける", arguments: [
        "0.0.0.0", "100.64.0.1", "192.168.1.10", "255.255.255.255",
    ])
    func validIPv4(_ address: String) {
        #expect(ServerConfig.isValidIPv4(address))
    }

    @Test("不正な IPv4 アドレスを拒否する", arguments: [
        "", "1.2.3", "1.2.3.4.5", "256.0.0.1", "1.2.3.-1", "a.b.c.d",
        "01.2.3.4", " 1.2.3.4", "1.2.3.4 ", "1..3.4", "１.２.３.４", "1.2.3.1000",
    ])
    func invalidIPv4(_ address: String) {
        #expect(!ServerConfig.isValidIPv4(address))
    }

    @Test("ポート番号の範囲を検証する")
    func portRange() {
        #expect(ServerConfig.isValidPort(1))
        #expect(ServerConfig.isValidPort(50051))
        #expect(ServerConfig.isValidPort(65535))
        #expect(!ServerConfig.isValidPort(0))
        #expect(!ServerConfig.isValidPort(-1))
        #expect(!ServerConfig.isValidPort(65536))
    }

    @Test("未保存の場合はアドレスが空でポートが初期値になる")
    func loadDefault() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }

        let config = store.load()
        #expect(config.ipv4Address == "")
        #expect(config.port == ServerConfig.defaultPort)
        #expect(!config.isValid)
    }

    @Test("保存した設定を読み込める")
    func saveAndLoad() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }

        let config = ServerConfig(ipv4Address: "100.64.0.1", port: 8080)
        store.save(config)
        #expect(store.load() == config)
        #expect(store.load().isValid)
    }

    private func makeStore() throws -> (ServerConfigStore, UserDefaults, String) {
        let suite = "ServerConfigTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        return (ServerConfigStore(defaults: defaults), defaults, suite)
    }
}
