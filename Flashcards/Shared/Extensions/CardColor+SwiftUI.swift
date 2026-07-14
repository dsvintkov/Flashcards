//
//  CardColor+SwiftUI.swift
//  Flashcards
//
//  Created by Denis Svintkov on 14.07.2026.
//

import SwiftUI

extension CardColor {
    
    var swiftUIColor: Color {
        let red = Double((rawValue >> 16) & 0xFF) / 255
        let green = Double((rawValue >> 8) & 0xFF) / 255
        let blue = Double(rawValue & 0xFF) / 255

        return Color(
            .sRGB,
            red: red,
            green: green,
            blue: blue,
            opacity: 1
        )
    }
    
}
