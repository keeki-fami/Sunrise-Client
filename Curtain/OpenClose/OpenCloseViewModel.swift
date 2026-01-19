//
//  OpenCloseViewModel.swift
//  Curtain
//
//  Created by 櫻田聖和 on 12/26/25.
//
import SwiftUI
import Firebase
import Combine

class OpenCloseViewModel: ObservableObject {
    
    @Published var openclose:Int = 0
    var ref: DatabaseReference = Database.database().reference()
    var handle: DatabaseHandle?
    
    init(){
        observeOpenClose()
    }
    
    func observeOpenClose() {
        handle = ref.child("OpenClose").observe(.value) { snapshot in
            if let o_c = snapshot.value as? String {
                if o_c == "0" {
                    self.openclose = 0
                    UserDefaults.standard.set(0, forKey: "openclose")
                } else {
                    self.openclose = 1
                    UserDefaults.standard.set(1, forKey: "openclose")
                }
            }
        }
    }
    
}
