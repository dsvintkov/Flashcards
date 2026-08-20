import SwiftUI
import SwiftData
import PhotosUI

struct DeckEditor: View {
    
    // MARK: - Private enums
    private enum CategorySelectionMode: String, CaseIterable, Identifiable {
        case existing = "Existing"
        case new = "New"

        var id: Self { self }
    }
    
    
    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Category.name) private var categories: [Category]

    private let deck: Deck?
    private let onDeckCreated: ((Deck) -> Void)?
    private let onDeckDeleted: (() -> Void)?
    private let showsCancelButton: Bool

    @State private var title: String
    @State private var imageData: Data?

    @State private var categorySelectionMode: CategorySelectionMode
    @State private var selectedCategoryID: UUID?
    @State private var newCategoryName = ""
    
    @State private var isLoadingPhoto = false
    @State private var deckAction: DeckAction?
    @State private var saveErrorMessage: String?


    // MARK: - Initialization
    init(onDeckCreated: ((Deck) -> Void)? = nil) {
        self.deck = nil
        self.onDeckCreated = onDeckCreated
        self.onDeckDeleted = nil
        self.showsCancelButton = true
        _title = State(initialValue: "")
        _imageData = State(initialValue: nil)
        _categorySelectionMode = State(initialValue: .existing)
        _selectedCategoryID = State(initialValue: nil)
    }

    init(
        deck: Deck,
        showsCancelButton: Bool = false,
        onDeckDeleted: (() -> Void)? = nil
    ) {
        self.deck = deck
        self.onDeckCreated = nil
        self.onDeckDeleted = onDeckDeleted
        self.showsCancelButton = showsCancelButton
        _title = State(initialValue: deck.title)
        _imageData = State(initialValue: deck.imageData)
        _categorySelectionMode = State(initialValue: .existing)
        _selectedCategoryID = State(initialValue: deck.category.id)
    }


    // MARK: - Body
    var body: some View {
        Form {
            detailsSection
            categorySection
        }
        .navigationTitle(deck == nil ? "New Deck" : "Edit Deck")
        .scrollBounceBehavior(.basedOnSize)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            editorToolbar
        }
        .onAppear {
            prepareCategorySelectionIfNeeded()
        }
        .deckActions(
            action: $deckAction,
            onDeckDeleted: handleDeckDeleted
        )
        .alert(
            "Couldn’t Save Deck",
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


    // MARK: - Content
    private var detailsSection: some View {
        Section {
            PhotoPickerView(imageData: $imageData, isLoading: $isLoadingPhoto) { imageData in
                StoredImage(imageData: imageData)
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            TextField("Title", text: $title)

            if deck != nil { deleteButton }
        }
    }

    private var categorySection: some View {
        Section("Category") {
            Picker("Category source", selection: $categorySelectionMode) {
                ForEach(CategorySelectionMode.allCases) { mode in
                    Text(mode.rawValue)
                        .tag(mode)
                }
            }
            .pickerStyle(.segmented)

            switch categorySelectionMode {
            case .existing:
                if categories.isEmpty {
                    ContentUnavailableView(
                        "No Categories",
                        systemImage: "folder",
                        description: Text("Choose New to create the first category.")
                    )
                } else {
                    Picker("Category", selection: $selectedCategoryID) {
                        ForEach(categories) { category in
                            Text(category.name)
                                .tag(category.id)
                        }
                    }
                }

            case .new:
                TextField("New category name", text: $newCategoryName)
            }
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            if let deck {
                deckAction = .delete(deck)
            }
        } label: {
            Label("Delete Deck", systemImage: "trash")
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
        }
    }


    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var editorToolbar: some ToolbarContent {
        if showsCancelButton {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }

        ToolbarItem(placement: .confirmationAction) {
            Button("Save", action: save)
                .disabled(!canSave)
        }
    }
    
    
    // MARK: - Private Methods
    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let selectedCategory = resolveSelectedCategory() else { return }

        let savedDeck: Deck
        let isNewDeck: Bool

        if let deck {
            deck.title = cleanTitle
            deck.imageData = imageData
            deck.category = selectedCategory
            deck.updatedAt = Date()
            savedDeck = deck
            isNewDeck = false
        } else {
            let newDeck = Deck(
                title: cleanTitle,
                imageData: imageData,
                category: selectedCategory
            )
            modelContext.insert(newDeck)
            savedDeck = newDeck
            isNewDeck = true
        }

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            saveErrorMessage = error.localizedDescription
            return
        }

        if isNewDeck, let onDeckCreated {
            onDeckCreated(savedDeck)

            Task { @MainActor in
                await Task.yield()
                dismiss()
            }
        } else {
            dismiss()
        }
    }

    private func resolveSelectedCategory() -> Category? {
        switch categorySelectionMode {
        case .existing:
            return categories.first { $0.id == selectedCategoryID }

        case .new:
            let cleanName = newCategoryName
                .trimmingCharacters(in: .whitespacesAndNewlines)

            if let existingCategory = categories.first(where: {
                $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
            }) {
                return existingCategory
            }

            let category = Category(name: cleanName)
            modelContext.insert(category)
            return category
        }
    }

    private func prepareCategorySelectionIfNeeded() {
        guard deck == nil, selectedCategoryID == nil else { return }

        if let firstCategory = categories.first {
            selectedCategoryID = firstCategory.id
        } else {
            categorySelectionMode = .new
        }
    }

    private func handleDeckDeleted() {
        let completion = onDeckDeleted
        dismiss()

        guard let completion else { return }

        Task { @MainActor in
            await Task.yield()
            completion()
        }
    }
    
    
    // MARK: - Helpers
    private var canSave: Bool {
        let hasTitle = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        let hasCategory = switch categorySelectionMode {
        case .existing:
            categories.contains { $0.id == selectedCategoryID }
        case .new:
            !newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        return hasTitle && hasCategory && !isLoadingPhoto
    }

}





#Preview("Create") {
    NavigationStack {
        DeckEditor()
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}

#Preview("Edit") {
    NavigationStack {
        DeckEditor(deck: PreviewSampleData.shared.deck)
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
