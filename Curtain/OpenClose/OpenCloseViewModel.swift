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
        handle = ref.child("OpenClose").child("openclose").observe(.value) { snapshot in
            let oc: Int? = snapshot.value as? Int
            let old_openclose = UserDefaults.standard.integer(forKey: "openclose")
            UserDefaults.standard.set(oc ?? old_openclose, forKey: "openclose")
            self.openclose = oc ?? old_openclose
        }
    }
    
    deinit {
        if let handle = handle {
            ref.child("OpenClose").child("openclose").removeObserver(withHandle: handle)
        }
    }
    
}
