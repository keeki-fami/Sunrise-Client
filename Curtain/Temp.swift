//
//  Temp.swift
//  Curtain
//
//  Created by 櫻田聖和 on 12/6/25.
//

import SwiftUI

struct Temp: View {
    var body: some View {
        LinearGradient(colors: [
            Color(red: 241/255, green: 246/255, blue: 78/255),
            Color(red: 255/255, green: 144/255, blue: 33/255),
            Color(red: 242/255, green: 101/255, blue: 58/255)
        ], startPoint: .leading, endPoint: .trailing)
    }
}

#Preview {
    Temp()
}
