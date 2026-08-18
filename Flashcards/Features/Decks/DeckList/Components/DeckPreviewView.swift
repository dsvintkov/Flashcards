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
    @Environment(AppSettingsStore.self) private var settings

    @ScaledMetric(relativeTo: .body)
    private var coverImageHeight = Constants.coverImageHeight
    
    @Bindable var deck: Deck

    private func activeCardCount(at date: Date) -> Int {
        deck.cards.filter { card in
            let progress = card.progress

            guard progress.retiredAt == nil else { return false }

            return progress.totalReviews == 0 ||
            (
                (progress.masteredAt == nil || settings.repeatLearned) &&
                (progress.nextReviewAt ?? .distantPast) <= date
            )
        }.count
    }

    private var statisticsUpdateDates: [Date] {
        let now = Date.now
        let futureReviewDates = deck.cards.compactMap { card -> Date? in
            let progress = card.progress

            guard
                progress.retiredAt == nil,
                progress.totalReviews > 0,
                progress.masteredAt == nil || settings.repeatLearned,
                let nextReviewAt = progress.nextReviewAt,
                nextReviewAt > now
            else {
                return nil
            }

            return nextReviewAt
        }

        return ([now] + futureReviewDates).sorted()
    }
    
    private var learningCardCount: Int {
        deck.cards.filter { $0.progress.status == .inProgress }.count
    }
    
    private var masteredCardCount: Int {
        deck.cards.filter { $0.progress.status == .mastered }.count
    }

    private var studyableCardCount: Int {
        deck.cards.filter { $0.progress.status != .retired }.count
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.verticalSpacing) {
            ZStack(alignment: .bottom) {
                ZStack(alignment: .topTrailing) {
                    deckCover

                    FavoriteButton(isFavorite: $deck.isFavorite)
                        .padding(Constants.favoriteDeckImagePadding)
                }

                if studyableCardCount > 0 {
                    DeckMasteryProgressView(
                        masteredCardCount: masteredCardCount,
                        totalCardCount: studyableCardCount
                    )
                }
            }
            
            deckTitle
            
            TimelineView(.explicit(statisticsUpdateDates)) { context in
                DeckStatsView(
                    activeCardCount: activeCardCount(at: context.date),
                    learningCardCount: learningCardCount,
                    masteredCardCount: masteredCardCount
                )
            }
            .padding(.bottom, Constants.bottomPadding)
        }
        .background(
            .background,
            in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
        )
        .clipShape(RoundedRectangle(cornerRadius: Constants.cornerRadius))
        .contentShape(
            .contextMenuPreview,
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
        )
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .stroke(Color.black, lineWidth: 0.2)
        }
    }


    // MARK: - Cover
    private var deckCover: some View {
        GeometryReader { proxy in
            coverImage
                .frame(
                    width: proxy.size.width,
                    height: proxy.size.height
                )
        }
        .frame(height: coverImageHeight)
    }

    private var coverImage: some View {
        StoredImage(
            imageData: deck.imageData,
            fallback: Image(AppAssets.Images.fallbackDeckCover)
        )
    }


    // MARK: - Title
    private var deckTitle: some View {
        ZStack(alignment: .center) {
            Text("A\nA")
                .font(.headline)
                .hidden()
                .accessibilityHidden(true)

            Text(deck.title)
                .font(.headline)
                .lineLimit(Constants.titleLineLimit)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
    
}





#Preview {
    DeckPreviewView(deck: PreviewSampleData.shared.deck)
        .frame(width: 200)
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
