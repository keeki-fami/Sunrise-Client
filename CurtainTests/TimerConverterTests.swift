//
//  TimerConverterTests.swift
//  CurtainTests
//

import Testing
@testable import Curtain

struct TimerConverterTests {

    private func proto(_ day: Sunrise_Type_WeekDay, _ hour: Int32, _ minute: Int32, isValid: Bool = false) -> Sunrise_Type_SingleTimer {
        var p = Sunrise_Type_SingleTimer()
        p.day = day
        p.hour = hour
        p.minute = minute
        p.isValid = isValid
        return p
    }

    @Test("DayTimer を protobuf に変換する（isOff は isValid に対応）")
    func toProto() {
        let p = TimerConverter.toProto(DayTimer(weekday: .wednesday, hour: 6, minute: 30, isOff: true))
        #expect(p.day == .wednesday)
        #expect(p.hour == 6)
        #expect(p.minute == 30)
        #expect(p.isValid == true)
    }

    @Test("全曜日を往復変換しても値が変わらない")
    func roundTrip() throws {
        for weekday in Weekday.allCases {
            let timer = DayTimer(weekday: weekday, hour: 23, minute: 59, isOff: false)
            #expect(try TimerConverter.fromProto(TimerConverter.toProto(timer)) == timer)
        }
    }

    @Test("範囲外の時刻はエラーになる", arguments: [
        (Int32(24), Int32(0)), (Int32(-1), Int32(0)), (Int32(0), Int32(60)), (Int32(0), Int32(-1)),
    ])
    func invalidTime(hour: Int32, minute: Int32) {
        #expect(throws: SunriseClientError.self) {
            try TimerConverter.fromProto(proto(.monday, hour, minute))
        }
    }

    @Test("曜日が未指定・未知の値の場合はエラーになる")
    func invalidWeekday() {
        #expect(throws: SunriseClientError.self) {
            try TimerConverter.fromProto(proto(.unspecified, 7, 0))
        }
        #expect(throws: SunriseClientError.self) {
            try TimerConverter.fromProto(proto(.UNRECOGNIZED(99), 7, 0))
        }
    }

    @Test("一覧を日曜〜土曜の順に並べ、ない曜日は初期値で埋める")
    func weekTimersFillsMissingDays() throws {
        let timers = try TimerConverter.weekTimers(from: [
            proto(.saturday, 9, 15, isValid: true),
            proto(.monday, 6, 0),
        ])
        #expect(timers.count == 7)
        #expect(timers.map(\.weekday) == Weekday.allCases)
        #expect(timers[Weekday.monday.rawValue] == DayTimer(weekday: .monday, hour: 6, minute: 0, isOff: false))
        #expect(timers[Weekday.saturday.rawValue] == DayTimer(weekday: .saturday, hour: 9, minute: 15, isOff: true))
        #expect(timers[Weekday.sunday.rawValue] == DayTimer.initial(for: .sunday))
    }

    @Test("同じ曜日が重複している場合はエラーになる")
    func weekTimersRejectsDuplicates() {
        #expect(throws: SunriseClientError.self) {
            try TimerConverter.weekTimers(from: [proto(.monday, 6, 0), proto(.monday, 7, 0)])
        }
    }

    @Test("時刻を HH:mm 形式で表示する")
    func timeText() {
        #expect(DayTimer(weekday: .sunday, hour: 7, minute: 5, isOff: false).timeText == "07:05")
        #expect(DayTimer(weekday: .sunday, hour: 23, minute: 59, isOff: false).timeText == "23:59")
    }
}
