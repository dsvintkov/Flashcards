//
//  PracticeLaunchView.swift
//  Flashcards
//
//  Created by Codex on 13.08.2026.
//

import SwiftUI

struct PracticeLaunchView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 22
        static let contentSpacing: CGFloat = 16
        static let iconSize: CGFloat = 48
        static let iconCornerRadius: CGFloat = 16
        static let buttonCornerRadius: CGFloat = 15
        static let buttonHeight: CGFloat = 52
    }


    // MARK: - Properties
    let mode: PracticeMode
    let cardCount: Int
    let canStart: Bool
    let onChangeMode: () -> Void
    let onStart: () -> Void

    private var modeDescription: LocalizedStringKey {
        switch mode {
        case .recall:
            "Swipe through cards at your own pace"

        case .typing:
            "Recall and type the exact answer"

        case .multipleChoice:
            "Choose the correct answer from options"

        case .matching:
            "Connect terms with their definitions"
        }
    }


    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.contentSpacing) {
            Button(action: onChangeMode) {
                HStack(spacing: 12) {
                    Image(systemName: mode.systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                        .frame(
                            width: Constants.iconSize,
                            height: Constants.iconSize
                        )
                        .background(
                            Color.accentColor.opacity(0.12),
                            in: RoundedRectangle(
                                cornerRadius: Constants.iconCornerRadius
                            )
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        Text(mode.title)
                            .font(.headline)

                        Text(modeDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    HStack(spacing: 2) {
                        Text("Change")
                        Image(systemName: "chevron.right")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
                }
            }
            .buttonStyle(.plain)

            Button(action: onStart) {
                Text("Start \(mode.title) · \(cardCount) cards")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.buttonHeight)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(
                canStart ? Color.accentColor : Color.secondary.opacity(0.35),
                in: RoundedRectangle(
                    cornerRadius: Constants.buttonCornerRadius
                )
            )
            .disabled(!canStart)
        }
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
        )
    }

}



#Preview {
    PracticeLaunchView(
        mode: .recall,
        cardCount: 12,
        canStart: true,
        onChangeMode: {},
        onStart: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
