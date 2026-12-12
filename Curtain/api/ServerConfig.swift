//
//  ServerConfig.swift
//  Curtain
//
//  通信先サーバ（IPv4 アドレスとポート番号）の設定と、その保存・読み込み。
//

import Foundation

/// 通信先サーバの設定
nonisolated struct ServerConfig: Equatable, Sendable {
    /// ポート番号の初期値
    static let defaultPort = 50051

    var ipv4Address: String
    var port: Int

    /// 設定値がどちらも正しい形式かどうか
    var isValid: Bool {
        Self.isValidIPv4(ipv4Address) && Self.isValidPort(port)
    }

    /// "0〜255 の10進数4つをドットで区切った形式" かどうかを判定する。
    /// 先頭が 0 の2桁以上の数（例: "01"）は8進数と解釈される環境があるため不可とする。
    static func isValidIPv4(_ text: String) -> Bool {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return false }
        return parts.allSatisfy { part in
            guard (1...3).contains(part.count),
                  part.allSatisfy({ $0.isASCII && $0.isNumber }),
                  let value = Int(part),
                  (0...255).contains(value)
            else { return false }
            return part.count == 1 || part.first != "0"
        }
    }

    /// 1〜65535 の範囲かどうかを判定する
    static func isValidPort(_ port: Int) -> Bool {
        (1...65535).contains(port)
    }
}

/// ServerConfig を UserDefaults に保存・読み込みする
nonisolated struct ServerConfigStore: Sendable {
    private static let ipv4AddressKey = "serverIPv4Address"
    private static let portKey = "serverPort"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// 保存されている設定を返す。未保存の場合、アドレスは空文字、ポートは初期値になる。
    func load() -> ServerConfig {
        ServerConfig(
            ipv4Address: defaults.string(forKey: Self.ipv4AddressKey) ?? "",
            port: defaults.object(forKey: Self.portKey) as? Int ?? ServerConfig.defaultPort
        )
    }

    func save(_ config: ServerConfig) {
        defaults.set(config.ipv4Address, forKey: Self.ipv4AddressKey)
        defaults.set(config.port, forKey: Self.portKey)
    }
}
