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

    fileprivate var darkModeColor: Color {
        switch self {
        case .red:
            Color(hex: 0x4A3033)
        case .orange:
            Color(hex: 0x4A382D)
        case .yellow:
            Color(hex: 0x45402C)
        case .green:
            Color(hex: 0x304136)
        case .blue:
            Color(hex: 0x2D3D48)
        }
    }
    
}



struct CardPalette {
    let background: Color
    let foreground: Color
    let secondaryForeground: Color
    let divider: Color
    let highlight: Color

    init(color: CardColor?, colorScheme: ColorScheme) {
        switch colorScheme {
        case .dark:
            background = color?.darkModeColor ?? Color(hex: 0x292A2E)
            foreground = Color(hex: 0xF0EEE8)
            secondaryForeground = Color(hex: 0xD2D0CA)
            divider = Color.white.opacity(0.18)
            highlight = Color(hex: 0x9AB9FF)

        default:
            background = color?.swiftUIColor ?? Color(hex: 0xF2F1ED)
            foreground = Color(hex: 0x25262A)
            secondaryForeground = Color(hex: 0x55565B)
            divider = Color.black.opacity(0.16)
            highlight = Color(hex: 0x315FC4)
        }
    }
}



private extension Color {
    init(hex: Int) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
