//
//  CardEditor.swift
//  Flashcards
//
//  Created by Denis Svintkov on 10.07.2026.
//

import SwiftUI
import SwiftData

struct CardEditor: View {

    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Deck.title) private var decks: [Deck]
    @Query(sort: \Tag.name) private var tags: [Tag]

    private let card: Card?

    @State private var imageData: Data?
    @State private var front: String
    @State private var back: String
    @State private var example: String
    @State private var selectedColor: CardColor?
    @State private var selectedDeckID: UUID

    @State private var selectedTagIDs: Set<UUID>
    @State private var pendingTagNames: [String] = []

    @State private var isLoadingPhoto = false
    @State private var saveErrorMessage: String?

    private var canSave: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && decks.contains { $0.id == selectedDeckID }
        && !isLoadingPhoto
    }

    private var selectedDeck: Deck? {
        decks.first { $0.id == selectedDeckID }
    }

    private var cleanFront: String {
        front.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanBack: String {
        back.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var previewContent: FlashcardContent {
        FlashcardContent(
            front: cleanFront.isEmpty ? "Front text" : cleanFront,
            back: cleanBack.isEmpty ? "Back text" : cleanBack,
            example: example.nilIfEmpty,
            imageData: imageData,
            color: selectedColor
        )
    }


    // MARK: - Initialization
    init(deck: Deck, card: Card? = nil) {
        self.card = card

        _front = State(initialValue: card?.front ?? "")
        _back = State(initialValue: card?.back ?? "")
        _example = State(initialValue: card?.example ?? "")
        _imageData = State(initialValue: card?.imageData)
        _selectedColor = State(initialValue: card?.color)

        _selectedDeckID = State(
            initialValue: card?.deck.id ?? deck.id
        )
        _selectedTagIDs = State(
            initialValue: Set(card?.tags.map(\.id) ?? [])
        )
    }


    // MARK: - Body
    var body: some View {
        Form {
            frontSection
                .enclosingScrollTopEdgePinned()
            backSection
            appearanceSection

            TagSelector(
                tags: tags,
                selectedTagIDs: $selectedTagIDs,
                pendingTagNames: $pendingTagNames
            )

            if let card {
                CardProgressResetSection(card: card)
            }
        }
        .navigationTitle(card == nil ? "New Card" : "Edit Card")
        .navigationBarTitleDisplayMode(.inline)
        .scrollIndicators(.never)
        .toolbar {
            ToolbarItemGroup(placement: .confirmationAction) {
                NavigationLink {
                    CardPreview(content: previewContent)
                } label: {
                    Image(systemName: "eye")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                }
                .disabled(isLoadingPhoto)

                Button("Save", action: save)
                    .disabled(!canSave)
            }
        }
        .alert(
            "Couldn’t Save Card",
            isPresented: Binding(
                get: { saveErrorMessage != nil },
                set: { if !$0 { saveErrorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }


    // MARK: - UI Elements
    private var frontSection: some View {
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
    }

    private var backSection: some View {
        Section("Back") {
            TextField("Back", text: $back)
            TextField("Example", text: $example, axis: .vertical)
                .lineLimit(3...6)
        }
    }

    private var appearanceSection: some View {
        Section() {
            deckPicker

            HStack {
                Text("Color")

                Spacer()

                CardColorPicker(selection: $selectedColor)
            }
        }
    }

    @ViewBuilder
    private var deckPicker: some View {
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
    }


    // MARK: - Private Methods
    private func save() {
        guard let selectedDeck else { return }

        let previousDeck = card?.deck
        let previousTags = card?.tags ?? []
        let updatedTags = resolveTags()

        updateCard(deck: selectedDeck, tags: updatedTags)

        updateDates(previousDeck: previousDeck, selectedDeck: selectedDeck)

        Tag.deleteOrphans(among: previousTags, from: modelContext)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            saveErrorMessage = error.localizedDescription
        }
    }

    private func resolveTags() -> [Tag] {
        var result = tags.filter {
            selectedTagIDs.contains($0.id)
        }

        for name in pendingTagNames {
            let normalizedName = Tag.normalizedName(for: name)

            if let existingTag = tags.first(where: {
                $0.normalizedName == normalizedName
            }) {
                appendIfNeeded(existingTag, to: &result)
            } else {
                let newTag = Tag(name: name)

                modelContext.insert(newTag)
                result.append(newTag)
            }
        }

        return result
    }

    private func appendIfNeeded(_ tag: Tag, to tags: inout [Tag]) {
        guard
            !tags.contains(where: { $0.id == tag.id })
        else { return }

        tags.append(tag)
    }

    private func updateCard(deck: Deck, tags: [Tag]) {
        let editedCard: Card

        if let card {
            editedCard = card
        } else {
            editedCard = Card(
                front: cleanFront,
                back: cleanBack,
                deck: deck
            )

            modelContext.insert(editedCard)
        }

        editedCard.front = cleanFront
        editedCard.back = cleanBack
        editedCard.imageData = imageData
        editedCard.example = example.nilIfEmpty
        editedCard.color = selectedColor
        editedCard.deck = deck
        editedCard.tags = tags
    }

    private func updateDates(previousDeck: Deck?, selectedDeck: Deck) {
        let now = Date()

        selectedDeck.updatedAt = now

        if previousDeck?.id != selectedDeck.id {
            previousDeck?.updatedAt = now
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
