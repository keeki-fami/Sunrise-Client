//
//  OpenCloseViewModel.swift
//  Curtain
//
//  Created by 櫻田聖和 on 12/26/25.
//

import Foundation
import Observation

/// カーテンの状態。サーバから現在の状態を取得する手段がないため、最後に成功した操作の結果を表す。
enum CurtainState: Equatable {
    case unknown
    case open
    case closed
}

@Observable
final class OpenCloseViewModel {
    private(set) var curtainState: CurtainState = .unknown
    private(set) var isSending = false
    var errorMessage: String?

    private let api: any SunriseAPI

    init(api: any SunriseAPI = SunriseGRPCClient.shared) {
        self.api = api
    }

    func open() async {
        await send(.open) { try await $0.openCurtain() }
    }

    func close() async {
        await send(.closed) { try await $0.closeCurtain() }
    }

    private func send(_ newState: CurtainState, _ request: (any SunriseAPI) async throws -> Void) async {
        guard !isSending else { return }
        isSending = true
        defer { isSending = false }
        do {
            try await request(api)
            curtainState = newState
            errorMessage = nil
        } catch {
            errorMessage = SunriseClientError.from(error).message
        }
    }
}
