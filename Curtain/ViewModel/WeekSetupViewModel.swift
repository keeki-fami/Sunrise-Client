//
//  WeekSetupViewModel.swift
//  Curtain
//

import Foundation
import Observation

@Observable
final class WeekSetupViewModel {
    /// 画面に表示・編集中のタイマー（日曜〜土曜の7件）
    private(set) var timers: [DayTimer] = Weekday.allCases.map(DayTimer.initial(for:))
    private(set) var isLoading = false
    private(set) var isSending = false
    /// 送信が完了したときに true（完了アラートの表示に使う）
    var isSendCompleted = false
    var errorMessage: String?

    /// サーバに保存されている設定。読み込みに失敗している間は nil。
    private var savedTimers: [DayTimer]?

    private let api: any SunriseAPI

    init(api: any SunriseAPI = SunriseGRPCClient.shared) {
        self.api = api
    }

    /// 送信できるかどうか。
    /// サーバの設定を読み込めていない場合は、初期値で上書きしてしまわないよう送信させない。
    var canSend: Bool {
        guard let savedTimers, !isLoading, !isSending else { return false }
        return timers != savedTimers
    }

    /// サーバからタイマー設定を読み込む
    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await api.getTimer()
            timers = loaded
            savedTimers = loaded
            errorMessage = nil
        } catch {
            savedTimers = nil
            errorMessage = SunriseClientError.from(error).message
        }
    }

    /// 指定した曜日の時刻を変更する（オン/オフの設定は維持する）
    func updateTime(for weekday: Weekday, hour: Int, minute: Int) {
        guard (0...23).contains(hour), (0...59).contains(minute) else { return }
        timers[weekday.rawValue].hour = hour
        timers[weekday.rawValue].minute = minute
    }

    /// 編集中のタイマーをサーバに送信する
    func send() async {
        guard canSend else { return }
        isSending = true
        defer { isSending = false }
        let sending = timers
        do {
            try await api.setTimer(sending)
            savedTimers = sending
            isSendCompleted = true
            errorMessage = nil
        } catch {
            errorMessage = SunriseClientError.from(error).message
        }
    }
}
