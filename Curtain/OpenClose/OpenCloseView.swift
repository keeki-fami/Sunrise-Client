//
//  OpenCloseView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 11/19/25.
//

import SwiftUI
import CoreData

struct OpenCloseView: View {
    @State var openclose: Int = 0
    @State var dayTimer:[String] = Array(repeating: "00:00", count: 7)
    
    @Environment(\.managedObjectContext) var context
    @FetchRequest(
        sortDescriptors: [],
        animation: .default
    ) var newItem: FetchedResults<TimerData>
    var body: some View {
        VStack {
            Button(action:{
                openclose = 0
                UserDefaults.standard.set(openclose, forKey: "openclose")
                WeekSetupController().sendFirebase(
                    dayTimer: dayTimer,
                    OpenClose: openclose
                )
                
            }, label:{
                Text("open")
            })
            .padding()
            
            Button(action:{
                openclose = 1
                UserDefaults.standard.set(openclose, forKey: "openclose")
                WeekSetupController().sendFirebase(
                    dayTimer: dayTimer,
                    OpenClose: openclose
                )
                
            }, label:{
                Text("close")
            })
            .padding()
        }
        .onAppear() {
            setCoreDataToState()
            openclose = UserDefaults.standard.integer(forKey: "openclose")
        }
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
