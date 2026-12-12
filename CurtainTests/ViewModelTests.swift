//
//  ViewModelTests.swift
//  CurtainTests
//

import Foundation
import Testing
@testable import Curtain

/// テスト用の SunriseAPI。各メソッドの結果を差し替え、呼び出し内容を記録する。
final class MockSunriseAPI: SunriseAPI, @unchecked Sendable {
    var getTimerResult: Result<[DayTimer], SunriseClientError> = .success(Weekday.allCases.map(DayTimer.initial(for:)))
    var setTimerError: SunriseClientError?
    var openError: SunriseClientError?
    var closeError: SunriseClientError?
    var nextTimerResult: Result<DayTimer?, SunriseClientError> = .success(nil)

    private(set) var sentTimers: [[DayTimer]] = []
    private(set) var openCount = 0
    private(set) var closeCount = 0

    func setTimer(_ timers: [DayTimer]) async throws {
        sentTimers.append(timers)
        if let setTimerError { throw setTimerError }
    }
    func getTimer() async throws -> [DayTimer] { try getTimerResult.get() }
    func openCurtain() async throws {
        openCount += 1
        if let openError { throw openError }
    }
    func closeCurtain() async throws {
        closeCount += 1
        if let closeError { throw closeError }
    }
    func getBattery() async throws -> String? { nil }
    func nextTimer() async throws -> DayTimer? { try nextTimerResult.get() }
}

@MainActor
struct NextTimerViewModelTests {

    @Test("次の開閉時間を表示用の文字列にする")
    func loadSuccess() async {
        let api = MockSunriseAPI()
        api.nextTimerResult = .success(DayTimer(weekday: .monday, hour: 6, minute: 30, isOff: false))
        let vm = NextTimerViewModel(api: api)

        await vm.load()

        #expect(vm.nextWeekday == "月曜日")
        #expect(vm.nextTime == "06:30")
        #expect(vm.errorMessage == nil)
    }

    @Test("予定がない場合は - を表示する")
    func loadNone() async {
        let vm = NextTimerViewModel(api: MockSunriseAPI())
        await vm.load()
        #expect(vm.nextWeekday == "-")
        #expect(vm.nextTime == "-")
        #expect(vm.errorMessage == nil)
    }

    @Test("通信に失敗した場合はエラーメッセージを表示する")
    func loadFailure() async {
        let api = MockSunriseAPI()
        api.nextTimerResult = .failure(.serverNotResponse)
        let vm = NextTimerViewModel(api: api)

        await vm.load()

        #expect(vm.nextTime == "-")
        #expect(vm.errorMessage == SunriseClientError.serverNotResponse.message)
        #expect(!vm.isLoading)
    }
}

@MainActor
struct WeekSetupViewModelTests {

    private func savedTimers() -> [DayTimer] {
        Weekday.allCases.map { DayTimer(weekday: $0, hour: 7, minute: 0, isOff: $0 == .sunday) }
    }

    @Test("読み込んだ直後は変更がないので送信できない")
    func loadSuccess() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        let vm = WeekSetupViewModel(api: api)

        await vm.load()

        #expect(vm.timers == savedTimers())
        #expect(!vm.canSend)
    }

    @Test("時刻を変更すると送信でき、オフの設定は維持される")
    func updateEnablesSend() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        let vm = WeekSetupViewModel(api: api)
        await vm.load()

        vm.updateTime(for: .sunday, hour: 8, minute: 45)

        #expect(vm.canSend)
        #expect(vm.timers[0] == DayTimer(weekday: .sunday, hour: 8, minute: 45, isOff: true))
    }

    @Test("元の時刻に戻すと送信できなくなる")
    func revertDisablesSend() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        let vm = WeekSetupViewModel(api: api)
        await vm.load()

        vm.updateTime(for: .monday, hour: 9, minute: 0)
        vm.updateTime(for: .monday, hour: 7, minute: 0)

        #expect(!vm.canSend)
    }

    @Test("範囲外の時刻は無視する")
    func updateRejectsInvalidTime() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        let vm = WeekSetupViewModel(api: api)
        await vm.load()

        vm.updateTime(for: .monday, hour: 24, minute: 0)
        vm.updateTime(for: .monday, hour: 0, minute: 60)

        #expect(vm.timers == savedTimers())
    }

    @Test("送信に成功すると7曜日分を送り、完了を通知する")
    func sendSuccess() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        let vm = WeekSetupViewModel(api: api)
        await vm.load()
        vm.updateTime(for: .friday, hour: 5, minute: 10)

        await vm.send()

        #expect(api.sentTimers.count == 1)
        #expect(api.sentTimers.first?.count == 7)
        #expect(api.sentTimers.first?[Weekday.friday.rawValue].timeText == "05:10")
        #expect(vm.isSendCompleted)
        #expect(!vm.canSend)
    }

    @Test("送信に失敗すると、エラーを表示し再送信できる")
    func sendFailure() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .success(savedTimers())
        api.setTimerError = .deviceNotResponse
        let vm = WeekSetupViewModel(api: api)
        await vm.load()
        vm.updateTime(for: .friday, hour: 5, minute: 10)

        await vm.send()

        #expect(vm.errorMessage == SunriseClientError.deviceNotResponse.message)
        #expect(!vm.isSendCompleted)
        #expect(vm.canSend)
    }

    @Test("読み込みに失敗した場合は、編集しても送信できない（サーバの設定を上書きしない）")
    func loadFailureBlocksSend() async {
        let api = MockSunriseAPI()
        api.getTimerResult = .failure(.serverNotResponse)
        let vm = WeekSetupViewModel(api: api)

        await vm.load()
        vm.updateTime(for: .monday, hour: 6, minute: 0)
        await vm.send()

        #expect(vm.errorMessage == SunriseClientError.serverNotResponse.message)
        #expect(!vm.canSend)
        #expect(api.sentTimers.isEmpty)
    }
}

@MainActor
struct OpenCloseViewModelTests {

    @Test("開く・閉じるに成功すると状態が変わる")
    func openAndClose() async {
        let api = MockSunriseAPI()
        let vm = OpenCloseViewModel(api: api)
        #expect(vm.curtainState == .unknown)

        await vm.open()
        #expect(vm.curtainState == .open)
        #expect(api.openCount == 1)

        await vm.close()
        #expect(vm.curtainState == .closed)
        #expect(api.closeCount == 1)
        #expect(vm.errorMessage == nil)
    }

    @Test("失敗した場合は状態を変えずにエラーを表示する")
    func openFailure() async {
        let api = MockSunriseAPI()
        api.openError = .unexpectedResponse("already open")
        let vm = OpenCloseViewModel(api: api)

        await vm.open()

        #expect(vm.curtainState == .unknown)
        #expect(vm.errorMessage == SunriseClientError.unexpectedResponse("already open").message)
        #expect(!vm.isSending)
    }
}

@MainActor
struct SettingViewModelTests {

    private func makeStore() throws -> (ServerConfigStore, UserDefaults, String) {
        let suite = "SettingViewModelTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        return (ServerConfigStore(defaults: defaults), defaults, suite)
    }

    @Test("初期表示ではポートの初期値が入っている")
    func initialValues() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let vm = SettingViewModel(store: store)
        #expect(vm.ipv4Address == "")
        #expect(vm.portText == "50051")
    }

    @Test("正しい入力は前後の空白を除いて保存する")
    func saveValid() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let vm = SettingViewModel(store: store)
        vm.ipv4Address = " 100.64.0.1 "
        vm.portText = "8080"

        vm.save()

        #expect(vm.isSaved)
        #expect(vm.errorMessage == nil)
        #expect(store.load() == ServerConfig(ipv4Address: "100.64.0.1", port: 8080))
    }

    @Test("不正な入力は保存しない", arguments: [
        ("100.64.0", "50051"), ("100.64.0.1", "0"), ("100.64.0.1", "abc"), ("100.64.0.1", "70000"),
    ])
    func saveInvalid(address: String, port: String) throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let vm = SettingViewModel(store: store)
        vm.ipv4Address = address
        vm.portText = port

        vm.save()

        #expect(!vm.isSaved)
        #expect(vm.errorMessage != nil)
        #expect(store.load().ipv4Address == "")
    }
}
