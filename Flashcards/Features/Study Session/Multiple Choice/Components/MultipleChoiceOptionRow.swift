//
//  MultipleChoiceOptionRow.swift
//  Flashcards
//
//  Created by Codex on 10.08.2026.
//

import SwiftUI

struct MultipleChoiceOptionRow: View {

    private enum Appearance {
        case neutral
        case correct
        case incorrect

        var borderColor: Color {
            switch self {
            case .neutral:
                Color.secondary.opacity(0.25)

            case .correct:
                .green

            case .incorrect:
                .red
            }
        }

        var backgroundColor: Color {
            switch self {
            case .neutral:
                Color(.secondarySystemBackground)

            case .correct:
                .green.opacity(0.14)

            case .incorrect:
                .red.opacity(0.14)
            }
        }

        var markSystemImage: String? {
            switch self {
            case .neutral:
                nil

            case .correct:
                "checkmark"

            case .incorrect:
                "xmark"
            }
        }
    }


    // MARK: - Private Constants
    private enum Constants {
        static let minimumHeight: CGFloat = 64
        static let cornerRadius: CGFloat = 17
        static let letterSize: CGFloat = 30
        static let letters = ["A", "B", "C", "D", "E", "F"]
    }


    // MARK: - Properties
    let option: MultipleChoiceOption
    let index: Int
    let selectedOptionID: UUID?
    let correctOptionID: UUID?
    let onSelect: () -> Void

    private var appearance: Appearance {
        if option.id == correctOptionID {
            return .correct
        }

        if option.id == selectedOptionID {
            return .incorrect
        }

        return .neutral
    }

    private var letter: String {
        guard Constants.letters.indices.contains(index) else { return "" }

        return Constants.letters[index]
    }


    // MARK: - Body
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                Text(letter)
                    .font(.caption.bold())
                    .foregroundStyle(letterForegroundStyle)
                    .frame(
                        width: Constants.letterSize,
                        height: Constants.letterSize
                    )
                    .background(
                        letterBackgroundStyle,
                        in: RoundedRectangle(cornerRadius: 9)
                    )

                Text(option.text)
                    .font(.body.weight(.medium))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let markSystemImage = appearance.markSystemImage {
                    Image(systemName: markSystemImage)
                        .font(.headline.bold())
                        .foregroundStyle(appearance.borderColor)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: Constants.minimumHeight)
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
        .disabled(correctOptionID != nil)
        .animation(.easeInOut(duration: 0.18), value: correctOptionID)
    }


    // MARK: - Presentation
    private var letterForegroundStyle: Color {
        switch appearance {
        case .neutral:
            .secondary

        case .correct, .incorrect:
            appearance.borderColor
        }
    }

    private var letterBackgroundStyle: Color {
        switch appearance {
        case .neutral:
            Color.secondary.opacity(0.1)

        case .correct, .incorrect:
            appearance.borderColor.opacity(0.14)
        }
    }
    
}





#Preview("Correct") {
    let optionID = UUID()
    
    MultipleChoiceOptionRow(
        option: MultipleChoiceOption(id: optionID, text: "Fish"),
        index: 1,
        selectedOptionID: optionID,
        correctOptionID: optionID
    ) {}
        .padding()
}

#Preview("Incorrect") {
    let optionID = UUID()
    
    MultipleChoiceOptionRow(
        option: MultipleChoiceOption(id: optionID, text: "Ocean"),
        index: 1,
        selectedOptionID: optionID,
        correctOptionID: UUID()
    ) {}
        .padding()
}

#Preview("Neutral") {
    MultipleChoiceOptionRow(
        option: MultipleChoiceOption(id: UUID(), text: "Swim"),
        index: 1,
        selectedOptionID: nil,
        correctOptionID: nil
    ) {}
        .padding()
}
