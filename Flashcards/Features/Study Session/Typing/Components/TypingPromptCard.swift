//
//  TypingPromptCard.swift
//  Flashcards
//
//  Created by Codex on 05.08.2026.
//

import SwiftUI

struct TypingPromptCard: View {

    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 24
        static let contentSpacing: CGFloat = 18
        static let minimumHeight: CGFloat = 280
        static let horizontalPadding: CGFloat = 28
        static let imageHeight: CGFloat = 110
        static let dividerWidth: CGFloat = 180
    }


    // MARK: - Properties
    @Environment(\.colorScheme) private var colorScheme

    let sessionCard: PracticeSessionCard

    private var promptText: String {
        switch sessionCard.initialSide {
        case .front:
            sessionCard.card.front
        case .back:
            sessionCard.card.back
        }
    }

    private var displayedExample: String? {
        switch sessionCard.initialSide {
        case .front:
            sessionCard.card.example
        case .back:
            nil
        }
    }

    private var palette: CardPalette {
        CardPalette(
            color: sessionCard.card.color,
            colorScheme: colorScheme
        )
    }


    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.contentSpacing) {
            if let imageData = sessionCard.card.imageData {
                StoredImage(imageData: imageData)
                    .scaledToFit()
                    .frame(maxHeight: Constants.imageHeight)
            }

            Text(promptText)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            if let displayedExample {
                Divider()
                    .frame(width: Constants.dividerWidth)
                    .overlay(palette.divider)
                
                HighlightedText(
                    text: displayedExample,
                    highlightedText: sessionCard.card.front
                )
                .font(.callout.italic())
                .foregroundStyle(palette.secondaryForeground)
                .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(palette.foreground)
        .frame(maxWidth: .infinity, minHeight: Constants.minimumHeight)
        .padding(.horizontal, Constants.horizontalPadding)
        .background {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(palette.background)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .strokeBorder(palette.divider, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 14, y: 6)
    }
}





#Preview {
    TypingPromptCard(
        sessionCard: PracticeSessionCard(
            card: Card.sampleData[0],
            initialSide: .front
        )
    )
    .padding()
}
