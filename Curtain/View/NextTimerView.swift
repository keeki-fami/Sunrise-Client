//
//  NextTimerView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/18/25.
//
import SwiftUI

struct NextTimerView: View {
    @State private var nextTimerViewModel = NextTimerViewModel()

    var body: some View {

        GeometryReader { geometry in
            ZStack {
                Rectangle()
                    .fill(Color(red: 255/255, green:239/255, blue:217/255))
                    .ignoresSafeArea()

                VStack(spacing: 2) {
                    HStack {
                        Text("Next is...")
                            .foregroundStyle(
                                Color(red: 142/255,
                                      green: 142/255,
                                      blue: 147/255
                                     )
                            )
                        Spacer()
                    }
                    ZStack {
                        RoundedRectangle(cornerRadius: 40)
                            .fill(
                                Color(
                                    red: 1,
                                    green: 1,
                                    blue: 1,
                                    opacity: 0.5
                                )
                            )
                            .stroke(
                                Color(
                                    red: 0,
                                    green: 0,
                                    blue: 0,
                                    opacity: 0.5
                                )
                            )

                        VStack {
                            Spacer()
                            Text(nextTimerViewModel.nextWeekday)
                                .font(.system(size: 40, design: .rounded))
                            Spacer()
                            Text(nextTimerViewModel.nextTime)
                                .font(.system(size: 50, design: .rounded))
                            Spacer()
                        }

                        if nextTimerViewModel.isLoading {
                            ProgressView()
                        }
                    }
                    if let errorMessage = nextTimerViewModel.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.top)
                    }
                }
                .frame(
                    width: geometry.size.width*0.8,
                    height: geometry.size.height*0.4
                )
            }
            // 画面の表示時に次の開閉時間を問い合わせる
            .task {
                await nextTimerViewModel.load()
            }
        }
    }
}
