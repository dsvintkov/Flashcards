//
//  MatchingTileView.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import SwiftUI

struct MatchingTileView: View {

    enum Appearance: Equatable {
        case neutral
        case selected
        case incorrect
        case matched
        case removed

        // Provide a nonisolated Equatable conformance to avoid main-actor isolation from SwiftUI types
        nonisolated static func == (lhs: Appearance, rhs: Appearance) -> Bool {
            switch (lhs, rhs) {
            case (.neutral, .neutral),
                 (.selected, .selected),
                 (.incorrect, .incorrect),
                 (.matched, .matched),
                 (.removed, .removed):
                return true
            default:
                return false
            }
        }

        var foregroundColor: Color {
            switch self {
            case .neutral:
                .primary

            case .selected:
                .accentColor

            case .matched, .removed:
                .green

            case .incorrect:
                .red
            }
        }

        var borderColor: Color {
            switch self {
            case .neutral:
                Color.secondary.opacity(0.22)

            case .selected, .incorrect, .matched, .removed:
                foregroundColor
            }
        }

        var backgroundColor: Color {
            switch self {
            case .neutral:
                Color(.secondarySystemBackground)

            case .selected:
                Color.accentColor.opacity(0.12)

            case .matched, .removed:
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
    let shakeTrigger: Int
    let reduceMotion: Bool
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
        .scaleEffect(appearance == .removed ? 0.05 : 1)
        .opacity(appearance == .removed ? 0 : 1)
        .disabled(appearance == .matched || appearance == .removed)
        .keyframeAnimator(
            initialValue: CGFloat.zero,
            trigger: shakeTrigger
        ) { content, horizontalOffset in
            content.offset(
                x: appearance == .incorrect && !reduceMotion
                    ? horizontalOffset
                    : 0
            )
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-7, duration: 0.07)
                CubicKeyframe(6, duration: 0.07)
                CubicKeyframe(-4, duration: 0.07)
                CubicKeyframe(3, duration: 0.07)
                CubicKeyframe(0, duration: 0.07)
            }
        }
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
        shakeTrigger: 0,
        reduceMotion: false,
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
        shakeTrigger: 1,
        reduceMotion: false,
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
        shakeTrigger: 0,
        reduceMotion: false,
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
        shakeTrigger: 0,
        reduceMotion: false,
        onSelect: {}
    )
    .padding()
}
