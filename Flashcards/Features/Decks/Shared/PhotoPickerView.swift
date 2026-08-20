//
//  PhotoPickerView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 13.07.2026.
//

import SwiftUI
import PhotosUI

struct PhotoPickerView<Photo: View>: View {
    @Binding var imageData: Data?
    @Binding var isLoading: Bool

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var errorMessage: String?

    @ViewBuilder let photo: (Data) -> Photo
    
    
    // MARK: - Body

    var body: some View {
        ZStack(alignment: .topTrailing) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Group {
                    if let imageData {
                        photo(imageData)
                    } else {
                        placeholder
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isLoading)
            .accessibilityLabel(imageData == nil ? "Choose Image" : "Change Image")

            if imageData != nil {
                trashButton
            }
        }
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .onChange(of: selectedPhoto) {
            loadSelectedPhoto()
        }
        .onChange(of: imageData) {
            if imageData == nil {
                selectedPhoto = nil
            }
        }
        .alert(
            "Couldn’t Load Photo",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }


    // MARK: - UI Elements

    private var placeholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 44))

            Text("Choose Image")
                .font(.headline)
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }
    
    
    private var trashButton: some View {
        Button(role: .destructive) {
            imageData = nil
            selectedPhoto = nil
        } label: {
            Image(systemName: "trash")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(.red, in: Circle())
                .shadow(radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .padding(12)
        .accessibilityLabel("Remove Image")
    }
    
    
    // MARK: - Private Methods
    
    private func loadSelectedPhoto() {
        guard let selectedPhoto else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let data = try await selectedPhoto.loadTransferable(type: Data.self)

                await MainActor.run {
                    // Присваиваем только при успешной загрузке.
                    if let data {
                        imageData = data
                    }
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
}
