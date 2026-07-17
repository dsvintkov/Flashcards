//
//  AppTheme.swift
//  Flashcards
//
//  Created by Denis Svintkov on 17.07.2026.
//

import SwiftUI

enum AppTheme: String, CaseIterable {
    case light
    case dark
    
    var colorScheme: ColorScheme {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}
