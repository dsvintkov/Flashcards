//
//  PracticeModeOptionView.swift
//  Flashcards
//
//  Created by Codex on 13.08.2026.
//

import SwiftUI

struct PracticeModeOptionView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let optionHeight: CGFloat = 82
        static let optionCornerRadius: CGFloat = 16
        static let iconSize: CGFloat = 36
        static let iconCornerRadius: CGFloat = 11
    }


    // MARK: - Properties
    let mode: PracticeMode
    let isSelected: Bool
    let isEnabled: Bool
    let subtitle: String?
    let action: () -> Void


    // MARK: - Initialization
    init(
        mode: PracticeMode,
        isSelected: Bool,
        isEnabled: Bool,
        subtitle: String? = nil,
        action: @escaping () -> Void
    ) {
        self.mode = mode
        self.isSelected = isSelected
        self.isEnabled = isEnabled
        self.subtitle = subtitle
        self.action = action
    }


    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                modeIcon
                modeDescription

                Spacer(minLength: 0)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: Constants.optionHeight)
            .background(
                optionBackground,
                in: RoundedRectangle(
                    cornerRadius: Constants.optionCornerRadius
                )
            )
            .overlay { optionBorder }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
    }


    // MARK: - UI Components
    private var modeIcon: some View {
        Image(systemName: mode.systemImage)
            .font(.headline)
            .foregroundStyle(
                isSelected ? Color.accentColor : Color.primary
            )
            .frame(
                width: Constants.iconSize,
                height: Constants.iconSize
            )
            .background(
                isSelected
                    ? Color.accentColor.opacity(0.14)
                    : Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(
                    cornerRadius: Constants.iconCornerRadius
                )
            )
    }

    private var modeDescription: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(mode.pickerTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(
                    isSelected ? Color.accentColor : Color.primary
                )
                .lineLimit(1)

            optionSubtitle
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var optionSubtitle: some View {
        if !isEnabled {
            Text("Disabled")
        } else if let subtitle {
            Text(subtitle)
        } else {
            Text(mode.pickerSubtitle)
        }
    }

    private var optionBackground: Color {
        isSelected
            ? Color.accentColor.opacity(0.1)
            : Color(.secondarySystemGroupedBackground)
    }

    private var optionBorder: some View {
        RoundedRectangle(cornerRadius: Constants.optionCornerRadius)
            .strokeBorder(
                isSelected
                    ? Color.accentColor
                    : Color.secondary.opacity(0.18),
                lineWidth: isSelected ? 1.5 : 1
            )
    }

}



private extension PracticeMode {

    var pickerTitle: LocalizedStringKey {
        switch self {
        case .recall:
            "Recall"

        case .typing:
            "Type"

        case .multipleChoice:
            "Choice"

        case .matching:
            "Match"
        }
    }

    var pickerSubtitle: LocalizedStringKey {
        switch self {
        case .recall:
            "Self-check"

        case .typing:
            "Written answer"

        case .multipleChoice:
            "Pick an answer"

        case .matching:
            "Find pairs"
        }
    }

}





#Preview("Selected") {
    PracticeModeOptionView(
        mode: .recall,
        isSelected: true,
        isEnabled: true,
        action: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Neutral") {
    PracticeModeOptionView(
        mode: .recall,
        isSelected: false,
        isEnabled: true,
        action: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Disabled") {
    PracticeModeOptionView(
        mode: .matching,
        isSelected: false,
        isEnabled: false,
        action: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
