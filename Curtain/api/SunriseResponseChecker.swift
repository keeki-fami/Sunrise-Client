//
//  SunriseResponseChecker.swift
//  Curtain
//
//  サーバの応答に含まれるエラーコードと、通信時のエラーを SunriseClientError に変換する。
//

import Foundation
import GRPCCore

nonisolated enum SunriseResponseChecker {
    /// 応答のエラーコードを確認し、成功以外ならエラーを投げる
    static func check(hasCode: Bool, _ error: Sunrise_Error_SunriseError) throws {
        guard hasCode else {
            throw SunriseClientError.unexpectedResponse("エラーコードがありません")
        }
        switch error.code {
        case .ok:
            return
        case .servernotactivate:
            throw SunriseClientError.serverNotResponse
        case .devicenotactivate:
            throw SunriseClientError.deviceNotResponse
        case .unspecified, .UNRECOGNIZED:
            throw SunriseClientError.unexpectedResponse(error.description_p)
        }
    }

    /// gRPC の呼び出しで発生したエラーを変換する
    static func mapTransportError(_ error: any Error) -> SunriseClientError {
        if let error = error as? SunriseClientError {
            return error
        }
        if let rpcError = error as? RPCError {
            switch rpcError.code {
            case .unavailable, .deadlineExceeded, .cancelled:
                return .serverNotResponse
            default:
                return .unexpectedResponse("\(rpcError.code)")
            }
        }
        // 接続の確立に失敗した場合など
        return .serverNotResponse
    }
}
