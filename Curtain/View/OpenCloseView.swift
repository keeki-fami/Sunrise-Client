//
//  OpenCloseView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 11/19/25.
//

import SwiftUI

struct OpenCloseView: View {
    @State private var openCloseViewModel = OpenCloseViewModel()

    var body: some View {
        ZStack{
            Rectangle()
                .fill(Color(red: 255/255, green:239/255, blue:217/255))
                .ignoresSafeArea()
            VStack {
                Image(openCloseViewModel.curtainState == .open ? "OpenClose_CurtainOpen" : "OpenClose_CurtainClose")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300,
                           height: 300
                    )
                    .opacity(openCloseViewModel.curtainState == .unknown ? 0.4 : 1)

                HStack {
                    Button(action: {
                        Task { await openCloseViewModel.open() }
                    }, label: {
                        OpenCloseButtonLabel(title: "Open")
                    })
                    Button(action: {
                        Task { await openCloseViewModel.close() }
                    }, label: {
                        OpenCloseButtonLabel(title: "Close")
                    })
                }
                .disabled(openCloseViewModel.isSending)
                .padding()

                if openCloseViewModel.isSending {
                    ProgressView()
                }
            }
        }
        .alert(
            "エラー",
            isPresented: Binding(
                get: { openCloseViewModel.errorMessage != nil },
                set: { if !$0 { openCloseViewModel.errorMessage = nil } }
            )
        ) {
            Button("OK") {}
        } message: {
            Text(openCloseViewModel.errorMessage ?? "")
        }
    }
}

private struct OpenCloseButtonLabel: View {
    let title: String
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: 40)
                .fill(.linearGradient(colors: [
                    Color(red:255/255, green: 216/255, blue: 87/255),
                    Color(red: 242/255, green:101/255, blue:58/255)], startPoint: .top, endPoint: .bottom))
                .frame(width:150,height:50)
                .overlay(RoundedRectangle(cornerRadius: 40)
                    .stroke(Color(red: 168/255, green: 168/255, blue: 168/255, opacity: 0.82), lineWidth: 1)
                )
                .shadow(color: Color(red: 0,green: 0,blue: 0,opacity: 0.25), radius:4 ,x:0,y:4)
            Text(title)
                .foregroundStyle(.white)
        }
    }
}
