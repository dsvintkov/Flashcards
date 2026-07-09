//
//  FavoriteButton.swift
//  Flashcards
//
//  Created by Denis Svintkov on 09.07.2026.
//

import SwiftUI

struct FavoriteButton: View {
    
    // MARK: - Private Constansts
    private enum Constants {
        static let imageSize: CGFloat = 24
    }
    
    
    // MARK: - Properties
    @Binding var isFavorite: Bool
    
    
    // MARK: - Body
    
    var body: some View {
        Button {
            isFavorite.toggle()
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: Constants.imageSize))
        }
        .foregroundStyle(isFavorite ? .red : .primary)
    }
}

#Preview {
    @Previewable @State var isFavorite = false
    
    FavoriteButton(isFavorite: $isFavorite)
}
