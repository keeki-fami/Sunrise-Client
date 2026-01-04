//
//  SettingView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 1/1/26.
//

import SwiftUI

struct SettingView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color(red: 255/255, green:239/255, blue:217/255))
                .ignoresSafeArea()
            VStack (spacing: 2){
                HStack {
                    Text("Internet")
                    Spacer()
                }
                VStack (spacing: 0){
                    ZStack {
                        Rectangle()
                            .fill(.white)
                            .frame(height:100)
                        HStack {
                            Text("SSID")
                            Spacer()
                        }
                    }
                    
                    ZStack {
                        Rectangle()
                            .fill(.white)
                            .frame(height:100)
                        HStack {
                            Text("PASS")
                            Spacer()
                        }
                    }
                }
                
            }
        }
    }
}
