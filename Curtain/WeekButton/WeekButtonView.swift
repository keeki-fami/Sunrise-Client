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
                ], startPoint: .leading, endPoint: .trailing)
                .frame(width: geometry.size.width, height: 150)
                .shadow(color: .black, radius:8, x:0,y:2)
                
                HStack {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color(red:217/255, green:217/255, blue: 217/255, opacity: 0.70))
                            .stroke(Color(red: 248/255, green: 225/255, blue: 225/255), lineWidth:1)
                            .frame(width: 70, height:70)
                            .shadow(color:.gray, radius: 3, x: 0, y: 0)
                        Text("\(weekday)")
                            .foregroundStyle(.white)
                            .padding()
                    }
                    Spacer()
                    
                    Text("\(Timer)")
                        .font(.custom("title", size: 70))
                        .shadow(color: .gray, radius: 8,x:0, y: 1)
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
