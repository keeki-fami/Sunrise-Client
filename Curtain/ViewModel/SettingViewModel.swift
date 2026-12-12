//
//  SettingViewModel.swift
//  Curtain
//

import Foundation
import Observation

@Observable
final class SettingViewModel {
    var ipv4Address: String
    var portText: String
    var errorMessage: String?
    /// 保存に成功したときに true（完了アラートの表示に使う）
    var isSaved = false

    private let store: ServerConfigStore

    init(store: ServerConfigStore = ServerConfigStore()) {
        self.store = store
        let config = store.load()
        ipv4Address = config.ipv4Address
        portText = String(config.port)
    }

    /// 入力内容を検証し、正しければ保存する
    func save() {
        let address = ipv4Address.trimmingCharacters(in: .whitespaces)
        let portString = portText.trimmingCharacters(in: .whitespaces)

        guard ServerConfig.isValidIPv4(address) else {
            errorMessage = "IPv4 アドレスの形式が正しくありません。（例: 100.64.0.1）"
            return
        }
        guard let port = Int(portString), ServerConfig.isValidPort(port) else {
            errorMessage = "ポート番号は 1〜65535 の数字で入力してください。"
            return
        }

        store.save(ServerConfig(ipv4Address: address, port: port))
        ipv4Address = address
        portText = String(port)
        errorMessage = nil
        isSaved = true
    }
}
