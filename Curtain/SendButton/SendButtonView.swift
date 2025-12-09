//
//  SendButtonView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/22/25.
//
import SwiftUI

struct SendButtonView: View {
    let buttonColor: Color
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(buttonColor)
                .frame(width:100,height:50)
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(red: 248/255, green: 225/255, blue: 225/255), lineWidth: 1)
                )
                .shadow(color: .black, radius:5,x:0,y:2)
        
            Text("送信する")
                .foregroundStyle(.white)
        }
    }
}
