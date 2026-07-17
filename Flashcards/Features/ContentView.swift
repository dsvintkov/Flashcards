//
//  ContentView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    
    // MARK: - Private constants
    private enum Tab {
        case main
        case decks
        case settings
    }
    
    
    // MARK: - Properties
    @State private var tab: Tab = .main
    
    
    // MARK: - Body
    var body: some View {
        TabView(selection: $tab) {
            Main()
                .tabItem {
                    Label("Main", systemImage: "house")
                }
                .tag(Tab.main)
            
            Decks()   // TODO: Убрать узаглушку
                .tabItem {
                    Label("Decks", systemImage: "books.vertical")
                }
                .tag(Tab.decks)
            
            Settings()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(Tab.settings)
        }
    }
}





#Preview {
    ContentView()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
