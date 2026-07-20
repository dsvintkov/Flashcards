//
//  PracticeModesSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 20.07.2026.
//

import SwiftUI

struct PracticeModesSettingsView: View {
    @Environment(AppSettingsStore.self) private var settings
    
    
    // MARK: - Body
    var body: some View {
        Form {
            Section {
                NavigationLink {
                    //                    RecallSettingsView()
                } label: {
                    PracticeModeSettingsRow(
                        title: "Recall",
                        systemImage: "brain",
                        isEnabled: true,
                        summary: "\(settings.practiceModes.recall.cardsPerSession) cards"
                    )
                }
                
                NavigationLink {
                    //                    TypingSettingsView()
                } label: {
                    PracticeModeSettingsRow(
                        title: "Type Answer",
                        systemImage: "keyboard",
                        isEnabled: settings.practiceModes.typing.isEnabled,
                        summary: "\(settings.practiceModes.typing.cardsPerSession) cards"
                    )
                }
                
                NavigationLink {
                    //                    MatchingSettingsView()
                } label: {
                    PracticeModeSettingsRow(
                        title: "Match",
                        systemImage: "square.grid.2x2",
                        isEnabled: settings.practiceModes.matching.isEnabled,
                        summary: """
                                \(settings.practiceModes.matching.cardsPerSession) cards · \
                                \(settings.practiceModes.matching.pairsPerRound) pairs
                                """
                    )
                }
                
                NavigationLink {
                    //                    MultipleChoiceSettingsView()
                } label: {
                    PracticeModeSettingsRow(
                        title: "Multiple Choice",
                        systemImage: "checkmark.circle",
                        isEnabled: settings.practiceModes.multipleChoice.isEnabled,
                        summary: """
                                \(settings.practiceModes.multipleChoice.cardsPerSession) cards · \
                                \(settings.practiceModes.multipleChoice.answerOptionCount) options
                                """
                    )
                }
            }
        }
        .navigationTitle("Practice Modes")
        .navigationBarTitleDisplayMode(.inline)
        .foregroundStyle(.primary)
    }
    
}





#Preview {
    NavigationStack {
        PracticeModesSettingsView()
            .environment(AppSettingsStore())
    }
}
