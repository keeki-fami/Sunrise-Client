// WheekSetupViewでボタンを表示

import SwiftUI

struct WeekButtonView: View {
    @Binding var Timer: String
    let weekday: String
    var body: some View {
        GeometryReader { geometry in
            ZStack{
                LinearGradient(colors: [
                    Color(red:255/255, green:223/255, blue: 191/255),
                    Color(red:238/255, green:169/255, blue: 101/255)
                ], startPoint: .trailing, endPoint: .leading)
                .frame(width: geometry.size.width, height: 150)
                .shadow(color: Color(red: 0, green:0, blue:0, opacity:0.25), radius:4, x:0,y:4)
                
                HStack {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color(red:217/255, green:217/255, blue: 217/255, opacity: 0.42))
                            .stroke(Color(red: 248/255, green: 225/255, blue: 225/255), lineWidth:1)
                            .frame(width: 70, height:70)
                            .shadow(color:Color(red: 0, green:0, blue:0, opacity:0.25), radius: 4, x: 0, y: 4)
                        Text("\(weekday)")
                            .foregroundStyle(.white)
                            .padding()
                    }
                    Spacer()
                    
                    Text("\(Timer)")
                        .font(.custom("title", size: 70))
                        .shadow(color: Color(red: 0, green:0, blue:0, opacity:0.25), radius: 4, x:0, y: 4)
                        .padding()
                        .foregroundColor(Color(red:230/255, green:230/255, blue: 230/255, opacity: 1))
                    Spacer()
                    
                }
                
            }
            .frame(width: geometry.size.width, height: 150)
            .background(.gray)
            .border(Color(red: 248/255, green: 225/255, blue: 225/255), width:1)
            
            
        }
    }
}
