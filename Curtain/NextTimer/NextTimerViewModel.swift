//
//  NextTimerViewModel.swift
//  Curtain
//
//  Created by 櫻田聖和 on 1/4/26.
//

import FirebaseDatabase
import Combine

class NextTimerViewModel: ObservableObject {
    @Published var nextTime: String = "-"
    @Published var nextWeekday: String = "-"
    private var ref: DatabaseReference = Database.database().reference()

    init() {
        observeNextTime()
        print("できた")
    }
    
    func observeNextTime() {
        ref.child("next_TimerData").observe(.value) { snapshot in
            print(snapshot.value)
            print(type(of: snapshot.value))
            if let dictionary = snapshot.value as? [String:String] {
                let next_time = dictionary["next_time"] ?? "-"
                let next_weekday = dictionary["next_weekday"] ?? "-"
                DispatchQueue.main.async {
                    self.nextTime = next_time
                    self.nextWeekday = next_weekday
                }
            } else {
                print("失敗")
            }
        }
    }
}
