//
//  TypingSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct TypingSettingsView: View {
    private typealias Rules = TypingSettings.Rules
    
    @Environment(AppSettingsStore.self) private var settings
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        Form {
            Toggle("Enabled",isOn: $settings.practiceModes.typing.isEnabled)
            
            Group {
                IntegerSettingStepper(
                    title: "Cards",
                    rules: Rules.cardsPerSession,
                    value: $settings.practiceModes.typing.cardsPerSession
                )
                
                StudyDirectionPicker(selection: $settings.practiceModes.typing.direction)
            }
            .disabled(!settings.practiceModes.typing.isEnabled)
            .foregroundStyle(settings.practiceModes.typing.isEnabled ? .primary : .secondary)
        }
        .navigationTitle("Type Answer")
        .navigationBarTitleDisplayMode(.inline)
    }
}





#Preview {
    NavigationStack {
        TypingSettingsView()
            .environment(AppSettingsStore())
    }
}
