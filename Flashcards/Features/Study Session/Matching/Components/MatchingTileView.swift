//
//  MatchingTileView.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import SwiftUI

struct MatchingTileView: View {

    enum Appearance {
        case neutral
        case selected
        case incorrect
        case matched

        var foregroundColor: Color {
            switch self {
            case .neutral:
                .primary

            case .selected:
                .accentColor

            case .matched:
                .green

            case .incorrect:
                .red
            }
        }

        var borderColor: Color {
            switch self {
            case .neutral:
                Color.secondary.opacity(0.22)

            case .selected, .incorrect, .matched:
                foregroundColor
            }
        }

        var backgroundColor: Color {
            switch self {
            case .neutral:
                Color(.secondarySystemBackground)

            case .selected:
                Color.accentColor.opacity(0.12)

            case .matched:
                Color.green.opacity(0.14)

            case .incorrect:
                Color.red.opacity(0.14)
            }
        }
    }


    // MARK: - Private Constants
    private enum Constants {
        static let minimumHeight: CGFloat = 104
        static let cornerRadius: CGFloat = 18
    }


    // MARK: - Properties
    let tile: MatchingTile
    let appearance: Appearance
    let onSelect: () -> Void


    // MARK: - Body
    var body: some View {
        Button(action: onSelect) {
            Text(tile.text)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(appearance.foregroundColor)
                .frame(maxWidth: .infinity, minHeight: Constants.minimumHeight)
                .padding(.horizontal, 12)
                .background(
                    appearance.backgroundColor,
                    in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: Constants.cornerRadius)
                        .strokeBorder(appearance.borderColor, lineWidth: 1.5)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(appearance == .matched)
    }

}




#Preview("Correct") {
    MatchingTileView(
        tile: MatchingTile(
            pairID: UUID(),
            text: "Resilent",
            side: .front
        ),
        appearance: .matched,
        onSelect: {}
    )
    .padding()
}

#Preview("Incorrect") {
    MatchingTileView(
        tile: MatchingTile(
            pairID: UUID(),
            text: "Measure",
            side: .front
        ),
        appearance: .incorrect,
        onSelect: {}
    )
    .padding()
}

#Preview("Selected") {
    MatchingTileView(
        tile: MatchingTile(
            pairID: UUID(),
            text: "Able to recover quickly",
            side: .back
        ),
        appearance: .selected,
        onSelect: {}
    )
    .padding()
}

#Preview("Neutral") {
    MatchingTileView(
        tile: MatchingTile(
            pairID: UUID(),
            text: "Crown",
            side: .front
        ),
        appearance: .neutral,
        onSelect: {}
    )
    .padding()
}
