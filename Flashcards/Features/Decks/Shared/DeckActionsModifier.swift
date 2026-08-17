import SwiftUI
import SwiftData

enum DeckAnimation {
    static let removal = Animation.spring(
        response: 0.4,
        dampingFraction: 0.86,
        blendDuration: 0.12
    )
}



enum DeckAction: Identifiable {
    case edit(Deck)
    case delete(Deck)

    var id: String {
        switch self {
        case .edit(let deck):
            "edit-\(deck.id)"
        case .delete(let deck):
            "delete-\(deck.id)"
        }
    }
}



extension View {
    func deckActions(
        action: Binding<DeckAction?>,
        onDeckDeleted: (() -> Void)? = nil
    ) -> some View {
        modifier(
            DeckActionsModifier(
                action: action,
                onDeckDeleted: onDeckDeleted
            )
        )
    }
}



private struct DeckActionsModifier: ViewModifier {
    @Environment(\.modelContext) private var modelContext

    @Binding var action: DeckAction?
    let onDeckDeleted: (() -> Void)?

    @State private var errorMessage: String?

    func body(content: Content) -> some View {
        content
            .sheet(item: editedDeck) { deck in
                NavigationStack {
                    DeckEditor(deck: deck, showsCancelButton: true)
                }
            }
            .alert(
                "Delete Deck?",
                isPresented: isDeletionPresented,
                presenting: deckToDelete
            ) { deck in
                Button("Cancel", role: .cancel) {}

                Button("Delete", role: .destructive) {
                    delete(deck)
                }
            } message: { deck in
                Text(deletionMessage(for: deck))
            }
            .alert(
                "Couldn’t Delete Deck",
                isPresented: isErrorPresented
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
    }
}



// MARK: - Presentation State
private extension DeckActionsModifier {
    var editedDeck: Binding<Deck?> {
        Binding(
            get: {
                guard case .edit(let deck) = action else { return nil }
                return deck
            },
            set: { deck in
                if deck == nil {
                    action = nil
                }
            }
        )
    }

    var deckToDelete: Deck? {
        guard case .delete(let deck) = action else { return nil }
        return deck
    }

    var isDeletionPresented: Binding<Bool> {
        Binding(
            get: { deckToDelete != nil },
            set: { isPresented in
                if !isPresented {
                    action = nil
                }
            }
        )
    }

    var isErrorPresented: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    errorMessage = nil
                }
            }
        )
    }
}



// MARK: - Actions
private extension DeckActionsModifier {
    func delete(_ deck: Deck) {
        action = nil

        Task { @MainActor in
            await Task.yield()

            do {
                try withAnimation(DeckAnimation.removal) {
                    try deck.delete(from: modelContext)
                }

                onDeckDeleted?()
            } catch {
                errorMessage = "Couldn’t delete the deck. Please try again."
            }
        }
    }

    func deletionMessage(for deck: Deck) -> String {
        switch deck.cards.count {
        case 0:
            "The deck “\(deck.title)” will be permanently deleted."
        case 1:
            "The deck “\(deck.title)” and its card will be permanently deleted."
        default:
            "The deck “\(deck.title)” and its \(deck.cards.count) cards will be permanently deleted."
        }
    }
}
