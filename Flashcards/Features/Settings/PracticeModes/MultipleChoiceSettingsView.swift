//
//  MultipleChoiceSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct MultipleChoiceSettingsView: View {
    private typealias Rules = MultipleChoiceSettings.Rules
    
    @Environment(AppSettingsStore.self) private var settings
    
    
    // MARK: - Body
    var body: some View {
        @Bindable var settings = settings
        
        Form {
            Toggle("Enabled",isOn: $settings.practiceModes.multipleChoice.isEnabled)
            
            Group {
                IntegerSettingStepper(
                    title: "Cards",
                    rules: Rules.cardsPerSession,
                    value: $settings.practiceModes.multipleChoice.cardsPerSession
                )
                
                StudyDirectionPicker(selection: $settings.practiceModes.multipleChoice.direction)
                
                IntegerSettingStepper(
                    title: "Answer options",
                    rules: Rules.answerOptionCount,
                    value: $settings.practiceModes.multipleChoice.answerOptionCount
                )
            }
            .disabled(!settings.practiceModes.multipleChoice.isEnabled)
            .foregroundStyle(settings.practiceModes.multipleChoice.isEnabled ? .primary : .secondary)
        }
        .navigationTitle("Multiple Choice")
        .navigationBarTitleDisplayMode(.inline)
    }
    
}





#Preview {
    NavigationStack {
        MultipleChoiceSettingsView()
            .environment(AppSettingsStore())
    }
}
