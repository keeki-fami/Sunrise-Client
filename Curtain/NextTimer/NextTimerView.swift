//
//  NextTimerView.swift
//  Curtain
//
//  Created by 櫻田聖和 on 10/18/25.
//
import SwiftUI

struct NextTimerView: View {
    @StateObject var nextTimerViewModel = NextTimerViewModel()
    @Environment(\.managedObjectContext) var context
    @FetchRequest(
        sortDescriptors: [],
        animation: .default
    ) var newItem: FetchedResults<TimerData>
    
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
                                .font(.system(size: 40, weight: .black, design: .rounded))
                            Spacer()
                            Text(nextTimerViewModel.nextTime)
                                .font(.system(size: 50, weight: .black, design: .rounded))
                            Spacer()
                        }
                    }
                }
                .frame(
                    width: geometry.size.width*0.8,
                    height: geometry.size.height*0.4
                )
            }
            .onAppear() {
                
            }
        }
    }
    
    func setCoreToState() {
        
    }
}
