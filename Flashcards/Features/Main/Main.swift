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
    @State private var selectedPracticeMode: PracticeMode = .recall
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

        let now = Date.now
        let distantPast = Date.distantPast
        let repeatMastered = settings.repeatLearned

        let predicate = #Predicate<Card> { card in
            card.progress.retiredAt == nil &&
            (
                card.progress.totalReviews == 0 ||
                (
                    (card.progress.masteredAt == nil || repeatMastered) &&
                    (card.progress.nextReviewAt ?? distantPast) <= now
                )
            )
        }

        let descriptor = FetchDescriptor<Card>(predicate: predicate)

        do {
            let readyCards = try modelContext.fetch(descriptor)

            let selectedCards = SessionCardSelector().select(
                from: readyCards,
                count: settings.practiceModes.cardsPerSession(for: mode)
            )

            let direction = settings.practiceModes.direction(for: mode)

            sessionCards = selectedCards.map { card in
                PracticeSessionCard(
                    card: card,
                    initialSide: direction?.resolveInitialSide() ?? .front
                )
            }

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
                
            case .typing, .matching, .multipleChoice:
                ContentUnavailableView(
                    "\(mode.title) is not implemented yet",
                    systemImage: mode.systemImage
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
