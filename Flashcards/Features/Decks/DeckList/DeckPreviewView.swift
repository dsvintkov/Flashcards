//
//  DeckPreviewView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct DeckPreviewView: View {
    
    //MARK: - Private Constants
    private enum Constants {
        static let coverImageHeight: CGFloat = 180
        
        static let verticalSpacing: CGFloat = 8
        static let bottomPadding: CGFloat = 8
        static let favoriteDeckImagePadding: CGFloat = 8
        
        static let cornerRadius: CGFloat = 12
        
        static let titleLineLimit = 2
    }
    
    
    // MARK: - Properties
    @Bindable var deck: Deck
    
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Constants.verticalSpacing) {
            ZStack(alignment: .topTrailing) {
                StoredImage(
                    imageData: deck.imageData,
                    fallback: Image(AppAssets.Images.fallbackDeckCover)
                )
                    .scaledToFit()
                    .frame(height: Constants.coverImageHeight)
                    .frame(maxWidth: .infinity)
                
                FavoriteButton(isFavorite: $deck.isFavorite)
                    .padding(Constants.favoriteDeckImagePadding)
            }
            
            Text(deck.title)
                .font(.headline)
                .lineLimit(Constants.titleLineLimit)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            DeckStatsView(cardsCount: deck.cards.count)
                .padding(.bottom, Constants.bottomPadding)
        }
        .clipShape(RoundedRectangle(cornerRadius: Constants.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .stroke(Color.black, lineWidth: 0.2)
        }
    }
}





#Preview {
    DeckPreviewView(deck: PreviewSampleData.shared.deck)
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
