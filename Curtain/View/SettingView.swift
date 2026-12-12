//
//  SettingView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 1/1/26.
//

import SwiftUI

struct SettingView: View {
    @State private var settingViewModel = SettingViewModel()

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color(red: 255/255, green:239/255, blue:217/255))
                .ignoresSafeArea()
            VStack (spacing: 2){
                HStack {
                    Text("Server")
                    Spacer()
                }
                VStack (spacing: 0){
                    SettingRow(title: "IPv4") {
                        TextField("100.64.0.1", text: $settingViewModel.ipv4Address)
                            .numericKeyboard()
                    }

                    SettingRow(title: "Port") {
                        TextField(String(ServerConfig.defaultPort), text: $settingViewModel.portText)
                            .numericKeyboard()
                    }
                }

                Button(action: {
                    settingViewModel.save()
                }, label: {
                    SendButtonView(isButton: true, title: "保存する")
                })
                .padding()
            }
            .padding()
        }
        .alert(
            "保存しました",
            isPresented: $settingViewModel.isSaved
        ) {
            Button("OK") {}
        }
        .alert(
            "入力エラー",
            isPresented: Binding(
                get: { settingViewModel.errorMessage != nil },
                set: { if !$0 { settingViewModel.errorMessage = nil } }
            )
        ) {
            Button("OK") {}
        } message: {
            Text(settingViewModel.errorMessage ?? "")
        }
    }
}

private struct SettingRow<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.white)
                .frame(height:100)
            HStack {
                Text(title)
                    .frame(width: 60, alignment: .leading)
                content
                    .autocorrectionDisabled()
            }
            .padding(.horizontal)
        }
    }
}

private extension View {
    /// 数字入力用のキーボードを表示する（iOS のみ）
    @ViewBuilder
    func numericKeyboard() -> some View {
        #if os(iOS)
        self.keyboardType(.decimalPad)
        #else
        self
        #endif
    }
}
