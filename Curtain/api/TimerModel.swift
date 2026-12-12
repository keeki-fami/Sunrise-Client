//
//  TimerModel.swift
//  Curtain
//
//  曜日ごとのタイマーと、protobuf の型（Sunrise_Type_SingleTimer）との変換。
//

import Foundation

/// 曜日。rawValue は画面上の並び順（日曜始まり）。
nonisolated enum Weekday: Int, CaseIterable, Identifiable, Sendable {
    case sunday = 0, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    /// 1文字の表記（例: "日"）
    var shortName: String {
        ["日", "月", "火", "水", "木", "金", "土"][rawValue]
    }

    /// 曜日名（例: "日曜日"）
    var fullName: String { shortName + "曜日" }

    var proto: Sunrise_Type_WeekDay {
        switch self {
        case .sunday: return .sunday
        case .monday: return .monday
        case .tuesday: return .tuesday
        case .wednesday: return .wednesday
        case .thursday: return .thursday
        case .friday: return .friday
        case .saturday: return .saturday
        }
    }

    /// protobuf の曜日から変換する。未指定・未知の値の場合は nil。
    init?(proto: Sunrise_Type_WeekDay) {
        switch proto {
        case .sunday: self = .sunday
        case .monday: self = .monday
        case .tuesday: self = .tuesday
        case .wednesday: self = .wednesday
        case .thursday: self = .thursday
        case .friday: self = .friday
        case .saturday: self = .saturday
        case .unspecified, .UNRECOGNIZED: return nil
        }
    }
}

/// 1つの曜日のタイマー設定
nonisolated struct DayTimer: Equatable, Sendable {
    var weekday: Weekday
    var hour: Int
    var minute: Int
    /// true の場合、時刻を保持したまま、その曜日のタイマーをオフにする（proto の isValid に対応）
    var isOff: Bool

    /// サーバに設定がない曜日の初期値
    static func initial(for weekday: Weekday) -> DayTimer {
        DayTimer(weekday: weekday, hour: 0, minute: 0, isOff: false)
    }

    /// "HH:mm" 形式の表記
    var timeText: String {
        String(format: "%02d:%02d", hour, minute)
    }
}

/// DayTimer と protobuf の型の相互変換
nonisolated enum TimerConverter {
    static func toProto(_ timer: DayTimer) -> Sunrise_Type_SingleTimer {
        var proto = Sunrise_Type_SingleTimer()
        proto.day = timer.weekday.proto
        proto.hour = Int32(timer.hour)
        proto.minute = Int32(timer.minute)
        proto.isValid = timer.isOff
        return proto
    }

    /// サーバから受け取った値を検証して変換する
    static func fromProto(_ proto: Sunrise_Type_SingleTimer) throws -> DayTimer {
        guard let weekday = Weekday(proto: proto.day) else {
            throw SunriseClientError.unexpectedResponse("曜日が不正です")
        }
        guard (0...23).contains(proto.hour), (0...59).contains(proto.minute) else {
            throw SunriseClientError.unexpectedResponse("時刻が不正です")
        }
        return DayTimer(weekday: weekday, hour: Int(proto.hour), minute: Int(proto.minute), isOff: proto.isValid)
    }

    /// サーバから受け取った一覧を、日曜〜土曜の7件に並べて返す。
    /// サーバに設定がない曜日は初期値で埋める。同じ曜日が重複している場合はエラー。
    static func weekTimers(from protos: [Sunrise_Type_SingleTimer]) throws -> [DayTimer] {
        var result = Weekday.allCases.map(DayTimer.initial(for:))
        var seen = Set<Weekday>()
        for proto in protos {
            let timer = try fromProto(proto)
            guard seen.insert(timer.weekday).inserted else {
                throw SunriseClientError.unexpectedResponse("曜日が重複しています")
            }
            result[timer.weekday.rawValue] = timer
        }
        return result
    }
}
