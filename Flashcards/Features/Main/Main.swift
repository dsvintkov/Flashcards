//
//  Main.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import SwiftUI
import SwiftData

struct Main: View {
    // MARK: - Private Constants
    private enum Constants {
        static let sheetHeight: CGFloat = 330

        static let horizontalPadding: CGFloat = 18
        static let sectionSpacing: CGFloat = 24
        static let sectionTitleSpacing: CGFloat = 10
    }


    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    
    @Query private var cards: [Card]
    @Query(sort: \Deck.updatedAt, order: .reverse)
    private var decks: [Deck]

    @State private var selectedPracticeMode: PracticeMode = .recall
    @State private var presentedPractice: PracticeSessionRoute?
    @State private var deckForNewCard: Deck?
    @State private var pendingCreatedDeck: Deck?
    @State private var isPracticePickerPresented = false
    @State private var isDeckEditorPresented = false
    @State private var isNoDeckAlertPresented = false

    private func readyCardCount(at date: Date) -> Int {
        PracticeSessionProvider().readyCards(
            from: cards,
            repeatMastered: settings.repeatLearned,
            at: date
        ).count
    }

    private var learningCardCount: Int {
        cards.count { $0.progress.status == .inProgress }
    }

    private var masteredCardCount: Int {
        cards.count { $0.progress.status == .mastered }
    }

    private func sessionCardCount(at date: Date) -> Int {
        min(
            readyCardCount(at: date),
            settings.practiceModes.cardsPerSession(for: selectedPracticeMode)
        )
    }

    private func canStartSession(at date: Date) -> Bool {
        settings.practiceModes.isEnabled(selectedPracticeMode) &&
        sessionCardCount(at: date) > 0
    }

    private var enabledPracticeModes: Set<PracticeMode> {
        Set(
            PracticeMode.allCases.filter {
                settings.practiceModes.isEnabled($0)
            }
        )
    }

    private var statisticsUpdateDates: [Date] {
        let now = Date.now
        let futureDates = PracticeSessionProvider().futureAvailabilityDates(
            from: cards,
            repeatMastered: settings.repeatLearned,
            after: now
        )

        return [now] + futureDates
    }

    private func nextAvailabilityText(at date: Date) -> String? {
        guard readyCardCount(at: date) == 0 else { return nil }

        guard let nextAvailabilityDate = PracticeSessionProvider()
            .nextAvailabilityDate(
                among: cards,
                repeatMastered: settings.repeatLearned,
                after: date
            )
        else {
            return nil
        }

        if Calendar.current.isDateInToday(nextAvailabilityDate) {
            return "Next cards become available today at \(nextAvailabilityDate.formatted(date: .omitted, time: .shortened))"
        }

        return "Next cards become available \(nextAvailabilityDate.formatted(date: .abbreviated, time: .shortened))"
    }


    // MARK: - Body
    var body: some View {
        NavigationStack {
            TimelineView(.explicit(statisticsUpdateDates)) { context in
                ScrollView {
                    VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        cardOverviewSection(at: context.date)
                        studySection(at: context.date)
                    }
                    .padding(.horizontal, Constants.horizontalPadding)
                    .padding(.vertical, 12)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Flashcards")
            .navigationDestination(item: $presentedPractice) { route in
                PracticeSessionDestination(route: route)
            }
            .navigationDestination(item: $deckForNewCard) { deck in
                CardEditor(deck: deck)
            }
            .sheet(isPresented: $isPracticePickerPresented) {
                PracticeModePickerView(
                    purpose: .selection(
                        selectedMode: selectedPracticeMode
                    ),
                    enabledModes: enabledPracticeModes,
                    onSelect: selectPracticeMode
                )
                .presentationDetents([.height(Constants.sheetHeight)])
                .presentationDragIndicator(.visible)
            }
            .sheet(
                isPresented: $isDeckEditorPresented,
                onDismiss: openCardEditorForCreatedDeck
            ) {
                NavigationStack {
                    DeckEditor(onDeckCreated: handleDeckCreated)
                }
                .interactiveDismissDisabled()
            }
            .alert(
                "Create a Deck First",
                isPresented: $isNoDeckAlertPresented
            ) {
                Button("Cancel", role: .cancel) {}

                Button("Create Deck", action: presentDeckEditor)
            } message: {
                Text("Every card needs to belong to a deck.")
            }
        }
    }


    // MARK: - Content
    private func cardOverviewSection(at date: Date) -> some View {
        VStack(alignment: .leading, spacing: Constants.sectionTitleSpacing) {
            HStack {
                Text("Your cards")
                    .font(.headline)

                Spacer()

                Button(action: addCard) {
                    Label("Add card", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                }
            }

            CardStudyOverviewView(
                readyCount: readyCardCount(at: date),
                learningCount: learningCardCount,
                masteredCount: masteredCardCount
            )

            if let nextAvailabilityText = nextAvailabilityText(at: date) {
                Text(nextAvailabilityText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 2)
            }
        }
    }

    private func studySection(at date: Date) -> some View {
        VStack(alignment: .leading, spacing: Constants.sectionTitleSpacing) {
            Text("Practice")
                .font(.headline)

            PracticeLaunchView(
                mode: selectedPracticeMode,
                cardCount: sessionCardCount(at: date),
                canStart: canStartSession(at: date),
                onChangeMode: { isPracticePickerPresented = true },
                onStart: { startSession(for: selectedPracticeMode) }
            )
        }
    }


    // MARK: - Actions
    private func addCard() {
        guard let defaultDeck = decks.first else {
            isNoDeckAlertPresented = true
            return
        }

        deckForNewCard = defaultDeck
    }

    private func presentDeckEditor() {
        Task { @MainActor in
            await Task.yield()
            isDeckEditorPresented = true
        }
    }

    private func handleDeckCreated(_ deck: Deck) {
        pendingCreatedDeck = deck
    }

    private func openCardEditorForCreatedDeck() {
        guard let deck = pendingCreatedDeck else { return }

        pendingCreatedDeck = nil
        deckForNewCard = deck
    }

    private func selectPracticeMode(_ mode: PracticeMode) {
        guard settings.practiceModes.isEnabled(mode) else { return }

        selectedPracticeMode = mode
        isPracticePickerPresented = false
    }

    private func startSession(for mode: PracticeMode) {
        guard settings.practiceModes.isEnabled(mode) else { return }

        do {
            let sessionCards = try PracticeSessionProvider().readySessionCards(
                for: mode,
                settings: settings.practiceModes,
                repeatMastered: settings.repeatLearned,
                modelContext: modelContext
            )

            guard !sessionCards.isEmpty else { return }

            presentedPractice = PracticeSessionRoute(
                mode: mode,
                cards: sessionCards
            )
        } catch {
            assertionFailure("Failed to fetch session cards: \(error)")
        }
    }
    
}





#Preview {
    Main()
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
