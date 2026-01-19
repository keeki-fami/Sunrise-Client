//
//  OpenCloseView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 11/19/25.
//

import SwiftUI
import CoreData
import Combine

struct OpenCloseView: View {
    @State var openclose: Int = 0
    @State var dayTimer:[String] = Array(repeating: "00:00", count: 7)
    @StateObject var openCloseViewModel = OpenCloseViewModel()
    @Environment(\.managedObjectContext) var context
    @FetchRequest(
        sortDescriptors: [],
        animation: .default
    ) var newItem: FetchedResults<TimerData>
    var body: some View {
        //GeometryReader { geometry in
        ZStack{
            Rectangle()
                .fill(Color(red: 255/255, green:239/255, blue:217/255))
                .ignoresSafeArea()
            VStack {
                
                if openCloseViewModel.openclose == 1 {
                    Image("OpenClose_CurtainClose")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300,
                               height: 300
                        )
                } else {
                    Image("OpenClose_CurtainOpen")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300,
                               height: 300
                        )
                }
                
                
                Button(action:{
                    openCloseViewModel.openclose = 1 - openCloseViewModel.openclose
                    UserDefaults.standard.set(openCloseViewModel.openclose, forKey: "openclose")
                    WeekSetupController().sendFirebaseCurtainOnOff(
                        OpenClose: openCloseViewModel.openclose
                    )
                    
                }, label:{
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
                        if openCloseViewModel.openclose == 1 {
                            Text("Open")
                                .foregroundStyle(.white)
                        } else {
                            Text("Close")
                                .foregroundStyle(.white)
                        }
                    }
                })
                .padding()
            }
            .onAppear() {
                setCoreDataToState()
                openCloseViewModel.openclose = UserDefaults.standard.integer(forKey: "openclose")
            }
        }
       // }
    }
    
    func setCoreDataToState() {
        if let newitem = newItem.first {
            if let sunday = newitem.sunday {
                dayTimer[0] = sunday
            }
            
            if let monday = newitem.monday {
                dayTimer[1] = monday
            }
            
            if let tuesday = newitem.tuesday {
                dayTimer[2] = tuesday
            }
            
            if let wednesday = newitem.wednesday {
                dayTimer[3] = wednesday
            }
            
            if let thursday = newitem.thursday {
                dayTimer[4] = thursday
            }
            
            if let friday = newitem.friday {
                dayTimer[5] = friday
            }
            
            if let saturday = newitem.saturday {
                dayTimer[6] = saturday
            }
        }
    }
}
