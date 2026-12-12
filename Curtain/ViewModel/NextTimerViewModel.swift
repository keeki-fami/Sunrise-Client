//
//  NextTimerViewModel.swift
//  Curtain
//
//  Created by 櫻田聖和 on 1/4/26.
//

import Foundation
import Observation

@Observable
final class NextTimerViewModel {
    private(set) var nextWeekday: String = "-"
    private(set) var nextTime: String = "-"
    private(set) var isLoading = false
    var errorMessage: String?

    private let api: any SunriseAPI

    init(api: any SunriseAPI = SunriseGRPCClient.shared) {
        self.api = api
    }

    /// 次の開閉時間をサーバに問い合わせる
    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            if let timer = try await api.nextTimer() {
                nextWeekday = timer.weekday.fullName
                nextTime = timer.timeText
            } else {
                nextWeekday = "-"
                nextTime = "-"
            }
            errorMessage = nil
        } catch {
            nextWeekday = "-"
            nextTime = "-"
            errorMessage = SunriseClientError.from(error).message
        }
    }
}
