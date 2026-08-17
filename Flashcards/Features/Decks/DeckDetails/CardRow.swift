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
        
        static let defaultColor = Color.gray.opacity(0.1)
    }
    
    
    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings

    let card: Card
    
    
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Constants.padding)
        .background {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(card.color?.swiftUIColor ?? Constants.defaultColor)
                .shadow(
                    color: Constants.shadowColor,
                    radius: Constants.shadowRadius,
                    x: 0,
                    y: Constants.shadowYOffset
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .stroke(Color.black, lineWidth: 0.1)
        }
    }
}





#Preview {
    CardRow(card: PreviewSampleData.shared.cards.first!)
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
