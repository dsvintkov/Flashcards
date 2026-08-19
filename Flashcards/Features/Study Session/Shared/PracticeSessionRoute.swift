import SwiftUI

struct PracticeSessionRoute: Identifiable, Hashable {
    let id = UUID()
    let mode: PracticeMode
    let cards: [PracticeSessionCard]
    let optionPool: [Card]

    init(
        mode: PracticeMode,
        cards: [PracticeSessionCard],
        optionPool: [Card]? = nil
    ) {
        self.mode = mode
        self.cards = cards
        self.optionPool = optionPool ?? cards.map(\.card)
    }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}



struct PracticeSessionDestination: View {
    
    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings

    let route: PracticeSessionRoute
    
    
    // MARK: - Body
    var body: some View {
        Group {
            switch route.mode {
            case .recall:
                RecallSessionView(cards: route.cards)

            case .typing:
                TypingSessionView(cards: route.cards)

            case .multipleChoice:
                MultipleChoiceSessionView(
                    cards: route.cards,
                    optionPool: route.optionPool,
                    optionCount:
                        settings.practiceModes.multipleChoice.answerOptionCount
                )

            case .matching:
                MatchingSessionView(
                    cards: route.cards,
                    pairsPerRound:
                        settings.practiceModes.matching.pairsPerRound
                )
            }
        }
        .toolbarVisibility(.hidden, for: .tabBar)
    }
    
}
