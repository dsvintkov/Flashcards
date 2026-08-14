//
//  Settings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct Settings: View {
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Category.name) private var categories: [Category]
    
    @State private var showsDeleteAllDecksAlert = false
    
    private var isDarkTheme: Binding<Bool> {
        Binding(
            get: { settings.theme == .dark },
            set: { isEnabled in
                settings.theme = isEnabled ? .dark : .light
            }
        )
    }
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        NavigationStack {
            Form {
                Section("General") {
                    Toggle("Darck theme", systemImage: "moon.stars.fill", isOn: isDarkTheme)
                        .foregroundStyle(.primary)
                    
                    Toggle("Notifications",
                           systemImage: settings.allowNotifications ? "bell.fill" : "bell.slash.fill",
                           isOn: $settings.allowNotifications
                    )
                    .foregroundStyle(.primary)
                }
                
                Section("Learning") {
                    NavigationLink {
                        PracticeModesSettingsView()
                    } label: {
                        Label("Practice modes", systemImage: "graduationcap")
                            .foregroundStyle(.primary)
                    }

                    NavigationLink {
                        IntervalSettingsView()
                    } label: {
                        Label("Repetition intervals", systemImage: "clock.arrow.circlepath")
                            .foregroundStyle(.primary)
                    }
                    
                    Toggle("Occasionally repeat learned cards", isOn: $settings.repeatLearned)
                    
                    Button(role: .destructive) {
                        showsDeleteAllDecksAlert = true
                    } label: {
                        Label("Delete all decks", systemImage: "trash")
                            .foregroundStyle(categories.isEmpty ? .secondary : .primary)
                    }
                    .disabled(categories.isEmpty)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .alert(
                "Delete all decks?",
                isPresented: $showsDeleteAllDecksAlert
            ) {
                Button("Delete", role: .destructive) {
                    deleteAllDecks()
                }
                
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(
                    "All decks and their cards will be permanently deleted. This action cannot be undone."
                )
            }
        }
    }
    
    
    // MARK: - Actions
    private func deleteAllDecks() {
        for category in categories {
            modelContext.delete(category)
        }
    }
    
}





#Preview {
    Settings()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
