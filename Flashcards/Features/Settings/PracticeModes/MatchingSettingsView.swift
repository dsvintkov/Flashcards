//
//  MatchingSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct MatchingSettingsView: View {
    private typealias Rules = MatchingSettings.Rules
    
    @Environment(AppSettingsStore.self) private var settings
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        Form {
            Toggle("Enabled",isOn: $settings.practiceModes.matching.isEnabled)
            
            Group {
                IntegerSettingStepper(
                    title: "Pairs per session",
                    rules: Rules.cardsPerSession,
                    value: $settings.practiceModes.matching.cardsPerSession
                )
                
                IntegerSettingStepper(
                    title: "Pairs per round",
                    rules: Rules.pairsPerRound,
                    value: $settings.practiceModes.matching.pairsPerRound
                )
            }
            .disabled(!settings.practiceModes.matching.isEnabled)
            .foregroundStyle(settings.practiceModes.matching.isEnabled ? .primary : .secondary)
        }
        .navigationTitle("Match")
        .navigationBarTitleDisplayMode(.inline)
    }
}





#Preview {
    NavigationStack {
        MatchingSettingsView()
            .environment(AppSettingsStore())
    }
}
