//
//  Main.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct Main: View {
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    
    @Query private var cards: [Card]

    @State private var sessionCards: [PracticeSessionCard] = []
    @State private var selectedPracticeMode: PracticeMode = .matching
    @State private var presentedPracticeMode: PracticeMode?


    // MARK: - Body
    var body: some View {

        NavigationStack {
            Button("Start") {
                startSession(for: selectedPracticeMode)
            }
            .navigationDestination(item: $presentedPracticeMode) { mode in
                practiceDestination(for: mode)
            }
            
            Button("Clear status") {
                for card in cards {
                    card.progress.reset()
                }
                
                do {
                    try modelContext.save()
                } catch {
                    assertionFailure("Failed to reset deck progress: \(error)")
                }
            }
            .padding(.top, 16)
        }
    }


    // MARK: - Actions
    private func startSession(for mode: PracticeMode) {
        guard settings.practiceModes.isEnabled(mode) else { return }

        do {
            sessionCards = try PracticeSessionProvider().readySessionCards(
                for: mode,
                settings: settings.practiceModes,
                repeatMastered: settings.repeatLearned,
                modelContext: modelContext
            )

            presentedPracticeMode = mode
        } catch {
            assertionFailure("Failed to fetch session cards: \(error)")
        }
    }


    // MARK: - Navigation
    @ViewBuilder
    private func practiceDestination(for mode: PracticeMode) -> some View {
        Group {
            switch mode {
            case .recall:
                RecallSessionView(cards: sessionCards)
                
            case .typing:
                TypingSessionView(cards: sessionCards)

            case .multipleChoice:
                MultipleChoiceSessionView(
                    cards: sessionCards,
                    optionPool: sessionCards.map(\.card),
                    optionCount:
                        settings.practiceModes.multipleChoice.answerOptionCount
                )

            case .matching:
                MatchingSessionView(
                    cards: sessionCards,
                    pairsPerRound:
                        settings.practiceModes.matching.pairsPerRound
                )
            }
        }
        .toolbarVisibility(.hidden, for: .tabBar)
    }
    
}





#Preview {
    Main()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
