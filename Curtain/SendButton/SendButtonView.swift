//
//  SendButtonView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/22/25.
//
import SwiftUI

struct SendButtonView: View {
    let buttonColor: any ShapeStyle
    let isButton: Bool
    var body: some View {
        ZStack {
            if isButton {
                RoundedRectangle(cornerRadius: 40)
                    .fill(.linearGradient(
                        colors: [
                        Color(red:255/255, green: 216/255, blue: 87/255),
                        Color(red: 242/255, green:101/255, blue:58/255)
                        ],
                        startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width:150,height:50)
                    .overlay(RoundedRectangle(cornerRadius: 40)
                        .stroke(Color(red: 168/255, green: 168/255, blue: 168/255, opacity: 0.82), lineWidth: 1)
                    )
                    .shadow(color: Color(red: 0,green: 0,blue: 0,opacity: 0.25), radius:4 ,x:0,y:4)
            
                Text("送信する")
                    .foregroundStyle(.white)
            } else {
                RoundedRectangle(cornerRadius: 40)
                    .fill(Color(red: 217/255, green: 217/255, blue: 217/255))
                    .frame(width:150,height:50)
                Text("送信する")
                    .foregroundStyle(Color(red:1, green:1, blue:1))
            }
        }
    }
}
