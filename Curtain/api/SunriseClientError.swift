//
//  SunriseClientError.swift
//  Curtain
//
//  サーバとの通信で発生するエラー。
//

import Foundation

nonisolated enum SunriseClientError: Error, Equatable, Sendable {
    /// サーバからの応答がない（デバイスが応答したかどうかはわからない）
    case serverNotResponse
    /// デバイスからの応答がない（サーバからの応答はある）
    case deviceNotResponse
    /// 通信先サーバの設定が未設定、または不正
    case invalidServerAddress
    /// サーバから想定外の応答が返った
    case unexpectedResponse(String)

    /// 画面に表示するメッセージ
    var message: String {
        switch self {
        case .serverNotResponse:
            return "サーバから応答がありません。"
        case .deviceNotResponse:
            return "カーテンデバイスから応答がありません。"
        case .invalidServerAddress:
            return "サーバのアドレスが設定されていません。Setting 画面で設定してください。"
        case .unexpectedResponse(let detail):
            return detail.isEmpty ? "サーバから想定外の応答がありました。" : "サーバから想定外の応答がありました。（\(detail)）"
        }
    }

    /// 任意のエラーを SunriseClientError に変換する
    static func from(_ error: any Error) -> SunriseClientError {
        (error as? SunriseClientError) ?? .unexpectedResponse("")
    }
}
