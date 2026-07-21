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
            Stepper(
                value: $settings.practiceModes.recall.cardsPerSession,
                in: Rules.cardsPerSession.range,
                step: Rules.cardsPerSession.step
            ) {
                LabeledContent(
                    "Cards",
                    value: settings.practiceModes.recall.cardsPerSession.formatted()
                )
            }
            
            Picker("Direction", selection: $settings.practiceModes.recall.direction) {
                ForEach(StudyDirection.allCases) { direction in
                    Text(direction.rawValue)
                        .tag(direction)
                }
            }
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
