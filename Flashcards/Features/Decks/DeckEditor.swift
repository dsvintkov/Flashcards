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

    @State private var title: String
    @State private var imageData: Data?

    @State private var categorySelectionMode: CategorySelectionMode
    @State private var selectedCategoryID: UUID?
    @State private var newCategoryName = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?


    // MARK: - Init

    init(onDeckCreated: ((Deck) -> Void)? = nil) {
        self.deck = nil
        self.onDeckCreated = onDeckCreated
        _title = State(initialValue: "")
        _imageData = State(initialValue: nil)
        _categorySelectionMode = State(initialValue: .existing)
        _selectedCategoryID = State(initialValue: nil)
    }

    init(deck: Deck) {
        self.deck = deck
        self.onDeckCreated = nil
        _title = State(initialValue: deck.title)
        _imageData = State(initialValue: deck.imageData)
        _categorySelectionMode = State(
            initialValue: deck.category == nil ? .new : .existing
        )
        _selectedCategoryID = State(initialValue: deck.category?.id)
    }


    // MARK: - Body
    
    var body: some View {
        Form {
            photoSection
            detailsSection
            categorySection
        }
        .navigationTitle(deck == nil ? "New Deck" : "Edit Deck")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            editorToolbar
        }
        .onChange(of: selectedPhoto) {
            loadSelectedPhoto()
        }
        .onAppear {
            prepareCategorySelectionIfNeeded()
        }
        .alert(
            "Couldn’t Load Photo",
            isPresented: Binding(
                get: { photoError != nil },
                set: { isPresented in
                    if !isPresented {
                        photoError = nil
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                photoError = nil
            }
        } message: {
            Text(photoError ?? "")
        }
    }


    // MARK: - Content

    private var photoSection: some View {
        Section {
            DeckCoverImage(imageData: imageData)
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Label(
                    imageData == nil ? "Choose Photo" : "Change Photo",
                    systemImage: "photo.on.rectangle"
                )
            }
            .disabled(isLoadingPhoto)

            if imageData != nil {
                Button("Remove Photo", role: .destructive) {
                    imageData = nil
                    selectedPhoto = nil
                }
            }
        }
    }

    private var detailsSection: some View {
        Section("Details") {
            TextField("Title", text: $title)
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
                                .tag(Optional(category.id))
                        }
                    }
                }

            case .new:
                TextField("New category name", text: $newCategoryName)
            }
        }
    }


    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var editorToolbar: some ToolbarContent {
        if deck == nil {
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


    // MARK: - Photo

    private func loadSelectedPhoto() {
        guard let selectedPhoto else { return }

        isLoadingPhoto = true
        photoError = nil

        Task {
            do {
                let data = try await selectedPhoto.loadTransferable(type: Data.self)
                await MainActor.run {
                    imageData = data
                    isLoadingPhoto = false
                }
            } catch {
                await MainActor.run {
                    photoError = error.localizedDescription
                    isLoadingPhoto = false
                }
            }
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
