//
//  FlashcardsApp.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI
import SwiftData

@main
struct FlashcardsApp: App {
    @State private var settings = AppSettingsStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(settings)
                .preferredColorScheme(settings.theme == .dark ? AppTheme.dark.colorScheme : AppTheme.light.colorScheme)
        }
        .modelContainer(for: [Category.self, Deck.self, Card.self, Tag.self, CardProgress.self])
    }
}
