//
//  RecallSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct RecallSettingsView: View {
    private typealias Rules = RecallSettings.Rules
    
    @Environment(AppSettingsStore.self) private var settings
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        Form {
            IntegerSettingStepper(
                title: "Cards",
                rules: Rules.cardsPerSession,
                value: $settings.practiceModes.recall.cardsPerSession
            )
            
            StudyDirectionPicker(selection: $settings.practiceModes.recall.direction)
        }
        .navigationTitle("Recall")
        .navigationBarTitleDisplayMode(.inline)
    }
    
}





#Preview {
    NavigationStack {
        RecallSettingsView()
            .environment(AppSettingsStore())
    }
}
