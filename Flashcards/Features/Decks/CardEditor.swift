//
//  CardEditor.swift
//  Flashcards
//
//  Created by Denis Svintkov on 10.07.2026.
//

import SwiftUI
import SwiftData

struct CardEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Deck.title) private var decks: [Deck]
    
    private let card: Card?
    
    @State private var imageData: Data?
    @State private var front: String
    @State private var back: String
    @State private var example: String
    @State private var selectedColor: CardColor?
    @State private var selectedDeckID: UUID
    
    @State private var isLoadingPhoto = false
    
    private var canSave: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && decks.contains { $0.id == selectedDeckID }
        && !isLoadingPhoto
    }
    
    
    // MARK: - Init
    
    init(deck: Deck, card: Card? = nil) {
        self.card = card
        
        _front = State(initialValue: card?.front ?? "")
        _back = State(initialValue: card?.back ?? "")
        _example = State(initialValue: card?.example ?? "")
        _imageData = State(initialValue: card?.imageData)
        _selectedColor = State(initialValue: card?.color)
        
        _selectedDeckID = State(
            initialValue: card?.deck?.id ?? deck.id
        )
    }
    
    
    // MARK: - Body
    
    var body: some View {
        Form {
            Section("Front") {
                PhotoPickerView(imageData: $imageData, isLoading: $isLoadingPhoto) { imageData in
                    StoredImage(imageData: imageData)
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                TextField("Front", text: $front)
            }
            
            Section("Back") {
                TextField("Back", text: $back)
                TextField("Example", text: $example, axis: .vertical)
                    .lineLimit(3...6)
            }
            
            Section() {
                if decks.isEmpty {
                    ContentUnavailableView(
                        "No Decks",
                        systemImage: "books.vertical",
                        description: Text("Create a deck before adding a card.")
                    )
                } else {
                    Picker("Deck", selection: $selectedDeckID) {
                        ForEach(decks) { deck in
                            Text(deck.title)
                                .tag(deck.id)
                        }
                    }
                }
                
                HStack {
                    Text("Color")
                    
                    Spacer()
                    
                    CardColorPicker(selection: $selectedColor)
                }
            }
        }
        .navigationTitle(card == nil ? "New Card" : "Edit Card")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!canSave)
            }
        }
    }
    
    
    // MARK: - Private Methods
    
    private func save() {
        guard let selectedDeck = decks.first(where: {
            $0.id == selectedDeckID
        }) else { return }
        
        let cleanFront = front.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanBack = back.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let previousDeck = card?.deck
        
        if let card {
            card.front = cleanFront
            card.back = cleanBack
            card.imageData = imageData
            card.example = example.nilIfEmpty
            card.color = selectedColor
            card.deck = selectedDeck
        } else {
            let newCard = Card(
                front: front,
                back: back,
                imageData: imageData,
                example: example.nilIfEmpty,
                color: selectedColor,
                deck: selectedDeck
            )
            
            modelContext.insert(newCard)
        }
        
        previousDeck?.updatedAt = Date()
        selectedDeck.updatedAt = Date()
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            // Здесь желательно показать alert.
        }
    }
    
    
}



private extension String {
    
    var nilIfEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
    
}





#Preview("New Card") {
    NavigationStack {
        CardEditor(deck: PreviewSampleData.shared.deck)
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}

#Preview("Edit Card") {
    NavigationStack {
        CardEditor(deck: PreviewSampleData.shared.deck,
                   card: PreviewSampleData.shared.cards.first!)
            .modelContainer(PreviewSampleData.shared.modelContainer)
    }
}
