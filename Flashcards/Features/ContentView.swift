//
//  ContentView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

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
            MainView()
                .tabItem {
                    Label("Main", systemImage: "house")
                }
                .tag(Tab.main)
            
            DecksView(categories: [])   // TODO: Убрать узаглушку
                .tabItem {
                    Label("Decks", systemImage: "books.vertical")
                }
                .tag(Tab.decks)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(Tab.settings)
        }
    }
}





#Preview {
    ContentView()
}
