// WheelView
// WeekSetupView から呼び出し、1つの曜日の時刻をホイールで選択する

import SwiftUI

struct WheelView: View {
    let weekday: String
    let hour: Int
    let minute: Int
    /// 「変更」ボタンが押されたときに、選択した時と分を渡す
    let onChange: (_ hour: Int, _ minute: Int) -> Void

    @State private var selectedTime: Date = Date()

    var body: some View {
        VStack{

            Text("\(weekday)")

            DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()

            Button(action:{
                let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
                onChange(components.hour ?? hour, components.minute ?? minute)
            },label:{
                Text("変更")
            })
        }
        .onAppear() {
            // 現在の設定値を DatePicker の初期値にする
            selectedTime = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        }
    }
}
