import SwiftUI
import SwiftData
import PhotosUI

struct DeckEditor: View {
    
    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    private let deck: Deck?
    private let category: Category?
    
    @State private var title: String
    @State private var imageData: Data?
    
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?
    
    
    // MARK: - Init
    
    init(category: Category) {
        self.category = category
        self.deck = nil
        _title = State(initialValue: "")
        _imageData = State(initialValue: nil)
    }
    
    init(deck: Deck) {
        self.deck = deck
        self.category = deck.category
        _title = State(initialValue: deck.title)
        _imageData = State(initialValue: deck.imageData)
    }
    
    
    // MARK: - Body
    var body: some View {
        Form {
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
            
            Section {
                TextField("Title", text: $title)
            }
        }
        .navigationTitle(deck == nil ? "New Deck" : "Edit Deck")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if deck == nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(
                        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || isLoadingPhoto
                    )
            }
        }
        .onChange(of: selectedPhoto) {
            loadSelectedPhoto()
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

        if let deck {
            deck.title = cleanTitle
            deck.imageData = imageData
            deck.updatedAt = Date()
        } else if let category {
            let newDeck = Deck(title: cleanTitle, imageData: imageData, category: category)
            modelContext.insert(newDeck)
        }

        try? modelContext.save()
        dismiss()
    }
}





#Preview("Create") {
    NavigationStack {
        DeckEditor(category: PreviewSampleData.shared.categories.first!)
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}

#Preview("Edit") {
    NavigationStack {
        DeckEditor(deck: PreviewSampleData.shared.deck)
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
