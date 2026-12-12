//
//  WeekSetupView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/18/25.
//
import SwiftUI

struct WeekSetupView: View {
    @State private var weekSetupViewModel = WeekSetupViewModel()
    /// 時刻を編集中の曜日（nil のときシートは閉じている）
    @State private var editingWeekday: Weekday?

    var body: some View {
        GeometryReader { geometry in
            ScrollView {

                VStack(spacing: 0){
                    Rectangle()
                        .fill(.clear)
                        .frame(height: geometry.size.height*0.08)
                        .ignoresSafeArea(edges: .top)
                    VStack {
                        Text("変えたら押してください")

                        Button(action: {
                            Task { await weekSetupViewModel.send() }
                        }, label: {
                            SendButtonView(isButton: weekSetupViewModel.canSend)
                        })
                        .disabled(!weekSetupViewModel.canSend)

                        if weekSetupViewModel.isLoading || weekSetupViewModel.isSending {
                            ProgressView()
                        }
                    }
                    .frame(height:150)

                    ForEach(weekSetupViewModel.timers, id: \.weekday) { timer in
                        Button(action: {
                            editingWeekday = timer.weekday
                        }, label: {
                            WeekButtonView(
                                timeText: timer.timeText,
                                weekday: timer.weekday.shortName
                            )
                            .frame(height:150)
                        })
                        .disabled(weekSetupViewModel.isLoading || weekSetupViewModel.isSending)
                    }
                }
                .alert(
                    "送信完了",
                    isPresented: $weekSetupViewModel.isSendCompleted
                ) {
                    Button("OK") {}
                } message: {
                    Text("タイマーの設定をサーバに送信しました。")
                }
            }
            .background(Color(red: 255/255, green:239/255, blue:217/255))
            .sheet(item: $editingWeekday) { weekday in
                let timer = weekSetupViewModel.timers[weekday.rawValue]
                WheelView(
                    weekday: weekday.shortName,
                    hour: timer.hour,
                    minute: timer.minute
                ) { hour, minute in
                    weekSetupViewModel.updateTime(for: weekday, hour: hour, minute: minute)
                    editingWeekday = nil
                }
                .presentationDetents([.medium])
            }
            .alert(
                "エラー",
                isPresented: Binding(
                    get: { weekSetupViewModel.errorMessage != nil },
                    set: { if !$0 { weekSetupViewModel.errorMessage = nil } }
                )
            ) {
                Button("OK") {}
            } message: {
                Text(weekSetupViewModel.errorMessage ?? "")
            }
            // 画面の表示時にサーバの設定を読み込む
            .task {
                await weekSetupViewModel.load()
            }
        }
    }
}
