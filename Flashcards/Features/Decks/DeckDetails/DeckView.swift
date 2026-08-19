//
//  DeckView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 08.07.2026.
//

import SwiftUI
import SwiftData

struct DeckView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let practicePickerHeight: CGFloat = 330
        static let readyCountRefreshInterval: TimeInterval = 60

        static let verticalPadding: CGFloat = 6
        static let horizontalPadding: CGFloat = 8
        static let headerBottomPadding: CGFloat = 12
    }
    
    
    // MARK: - Properties
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettingsStore.self) private var settings

    @State private var isPresentingCardEditor = false
    @State private var isPresentingPracticePicker = false
    @State private var cardToEdit: Card?
    @State private var presentedPractice: PracticeSessionRoute?

    @AppStorage("deckCardSortOption")
    private var storedSortOption = CardSortOption.progress.rawValue
    
    @Bindable var deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        List {
            Group {
                TimelineView(
                    .periodic(
                        from: .now,
                        by: Constants.readyCountRefreshInterval
                    )
                ) { context in
                    DeckHeaderView(
                        deck: deck,
                        readyCardCount: readyCards(at: context.date).count,
                        sortOption: sortOptionBinding
                    ) {
                        isPresentingCardEditor = true
                    } onPractice: {
                        isPresentingPracticePicker = true
                    }
                }
                .padding(.bottom, Constants.headerBottomPadding)
                .enclosingScrollTopEdgePinned()
                
                ForEach(sortedCards) { card in
                    Button {
                        cardToEdit = card
                    } label: {
                        CardRow(card: card)
                    }
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteCard(indexes:))
                .padding(.vertical, Constants.verticalPadding)
                .padding(.horizontal, Constants.horizontalPadding)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationLinkIndicatorVisibility(.hidden)
        .navigationDestination(isPresented: $isPresentingCardEditor) {
            CardEditor(deck: deck)
        }
        .navigationDestination(item: $cardToEdit) { card in
            CardEditor(deck: deck, card: card)
        }
        .navigationDestination(item: $presentedPractice) { route in
            PracticeSessionDestination(route: route)
        }
        .sheet(isPresented: $isPresentingPracticePicker) {
            PracticeModePickerView(
                purpose: .launch(cardCounts: sessionCardCounts),
                enabledModes: enabledPracticeModes,
                onSelect: startPractice
            )
            .presentationDetents([.height(Constants.practicePickerHeight)])
            .presentationDragIndicator(.visible)
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                FavoriteButton(isFavorite: $deck.isFavorite)
                
                NavigationLink {
                    DeckEditor(
                        deck: deck,
                        onDeckDeleted: { dismiss() }
                    )
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
            }
        }
    }
    
    
    // MARK: - Actions
    private func deleteCard(indexes: IndexSet) {
        let visibleCards = sortedCards
        let cardsToDelete = indexes.compactMap { index in
            visibleCards.indices.contains(index) ? visibleCards[index] : nil
        }

        for card in cardsToDelete {
            let affectedTags = card.tags

            card.tags.removeAll()
            Tag.deleteOrphans(among: affectedTags, from: context)
            context.delete(card)
        }

        deck.updatedAt = Date()
    }

    private func startPractice(_ mode: PracticeMode) {
        guard settings.practiceModes.isEnabled(mode) else { return }

        let sessionCards = PracticeSessionProvider().readySessionCards(
            from: deck.cards,
            for: mode,
            settings: settings.practiceModes,
            repeatMastered: settings.repeatLearned
        )

        guard !sessionCards.isEmpty else { return }

        let route = PracticeSessionRoute(
            mode: mode,
            cards: sessionCards,
            optionPool: deck.cards.filter { $0.progress.retiredAt == nil }
        )

        isPresentingPracticePicker = false

        Task { @MainActor in
            await Task.yield()
            presentedPractice = route
        }
    }


    // MARK: - Practice Availability
    private var enabledPracticeModes: Set<PracticeMode> {
        Set(
            PracticeMode.allCases.filter {
                settings.practiceModes.isEnabled($0)
            }
        )
    }

    private var sessionCardCounts: [PracticeMode: Int] {
        let readyCardCount = readyCards(at: .now).count

        return Dictionary(
            uniqueKeysWithValues: PracticeMode.allCases.map { mode in
                (
                    mode,
                    min(
                        readyCardCount,
                        settings.practiceModes.cardsPerSession(for: mode)
                    )
                )
            }
        )
    }

    private func readyCards(at date: Date) -> [Card] {
        PracticeSessionProvider().readyCards(
            from: deck.cards,
            repeatMastered: settings.repeatLearned,
            at: date
        )
    }


    // MARK: - Sorting
    private var sortOption: CardSortOption {
        CardSortOption(rawValue: storedSortOption) ?? .progress
    }

    private var sortOptionBinding: Binding<CardSortOption> {
        Binding(
            get: { sortOption },
            set: { option in
                withAnimation(.smooth(duration: 0.3)) {
                    storedSortOption = option.rawValue
                }
            }
        )
    }

    private var sortedCards: [Card] {
        sortOption.sorted(deck.cards)
    }
    
}





#Preview {
    NavigationStack {
        DeckView(deck: PreviewSampleData.shared.deck)
            .environment(AppSettingsStore())
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
