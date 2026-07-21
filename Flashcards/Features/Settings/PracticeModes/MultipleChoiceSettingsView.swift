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
                Stepper(
                    value: $settings.practiceModes.multipleChoice.cardsPerSession,
                    in: Rules.cardsPerSession.range,
                    step: Rules.cardsPerSession.step
                ) {
                    LabeledContent(
                        "Cards",
                        value: settings.practiceModes.multipleChoice.cardsPerSession.formatted()
                    )
                }
                
                Picker("Direction", selection: $settings.practiceModes.multipleChoice.direction) {
                    ForEach(StudyDirection.allCases) { direction in
                        Text(direction.rawValue)
                            .tag(direction)
                    }
                }
                
                Stepper(
                    value: $settings.practiceModes.multipleChoice.answerOptionCount,
                    in: Rules.answerOptionCount.range,
                    step: Rules.answerOptionCount.step
                ) {
                    LabeledContent(
                        "Answer options",
                        value: settings.practiceModes.multipleChoice.answerOptionCount.formatted()
                    )
                }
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
