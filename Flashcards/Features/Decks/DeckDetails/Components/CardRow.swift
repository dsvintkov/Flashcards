//
//  CardRow.swift
//  Flashcards
//
//  Created by Denis Svintkov on 08.07.2026.
//

import SwiftUI
import SwiftData

struct CardRow: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let padding: CGFloat = 8
        static let contentSpacing: CGFloat = 10
        static let textSpacing: CGFloat = 8
        static let cornerRadius: CGFloat = 10
        
        static let shadowColor: Color = .black.opacity(0.15)
        static let shadowRadius: CGFloat = 6
        static let shadowYOffset: CGFloat = 2
        
    }
    
    
    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.colorScheme) private var colorScheme

    let card: Card

    private var palette: CardPalette {
        CardPalette(color: card.color, colorScheme: colorScheme)
    }
    
    
    // MARK: - Body
    var body: some View {
        HStack(spacing: Constants.contentSpacing) {
            CardStudyProgressIndicator(
                progress: card.progress,
                stageCount: settings.repetition.stageCount
            )

            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(card.front)
                    .bold()

                Text(card.back)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(palette.foreground)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Constants.padding)
        .background {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(palette.background)
                .shadow(
                    color: Constants.shadowColor,
                    radius: Constants.shadowRadius,
                    x: 0,
                    y: Constants.shadowYOffset
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .stroke(palette.divider, lineWidth: 0.5)
        }
    }
}





#Preview {
    CardRow(card: PreviewSampleData.shared.cards.first!)
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
