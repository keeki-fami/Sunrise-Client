//
//  ContentView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/18/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var tabViewSelect: Int = 0
    var body: some View {
        GeometryReader {geometry in
            NavigationStack {
                VStack {
                    TabView {
                        Tab("NextTimer", systemImage: "clock") {
                            NextTimerView()
                        }
                        Tab("WeekSetup", systemImage: "calendar") {
                            WeekSetupView()
                        }
                        Tab("Open/Close", systemImage: "switch.programmable.square") {
                            OpenCloseView()
                        }
                        Tab("Setting", systemImage: "gear") {
                            SettingView()
                        }
                    }
                }
                .ignoresSafeArea(edges: .top)
                .overlay(alignment: .top) {
                    ZStack{
                        MainNavigationBar()
                            .shadow(color: .gray, radius: 10, x: 0, y: 2)
                        
                        VStack {
                            Spacer()
                            Text("Sunrise")
                                .foregroundStyle(.white)
                                .padding()
                        }
                    }
                    .ignoresSafeArea(edges: .top)
                    .frame(width: geometry.size.width,
                           height: geometry.size.height*0.075
                    )
                }
            }
        }
    }
}
struct MainNavigationBar: View {
    var body: some View {
        
            LinearGradient(colors: [
                Color(red:241/255, green:246/255, blue: 78/255),
                Color(red:255/255, green:144/255, blue: 33/255),
                Color(red:242/255, green:101/255, blue: 58/255)
            ], startPoint: .leading, endPoint: .trailing)
        
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
