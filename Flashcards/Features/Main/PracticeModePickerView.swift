//
//  PracticeModePickerView.swift
//  Flashcards
//
//  Created by Codex on 13.08.2026.
//

import SwiftUI

enum PracticeModePickerPurpose {
    case selection(selectedMode: PracticeMode)
    case launch(cardCounts: [PracticeMode: Int])
}



struct PracticeModePickerView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 18
        static let gridSpacing: CGFloat = 10
    }


    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss

    let purpose: PracticeModePickerPurpose
    let enabledModes: Set<PracticeMode>
    let onSelect: (PracticeMode) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: Constants.gridSpacing),
        GridItem(.flexible(), spacing: Constants.gridSpacing)
    ]


    // MARK: - Body
    var body: some View {
        NavigationStack {
            LazyVGrid(columns: columns, spacing: Constants.gridSpacing) {
                ForEach(PracticeMode.allCases) { mode in
                    PracticeModeOptionView(
                        mode: mode,
                        isSelected: isSelected(mode),
                        isEnabled: isEnabled(mode),
                        subtitle: subtitle(for: mode),
                        action: { onSelect(mode) }
                    )
                }
            }
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.top, 8)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Color(.systemGroupedBackground))
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") {
                        dismiss()
                    }
                    .labelStyle(.iconOnly)
                }
            }
        }
    }


    // MARK: - Presentation
    private var navigationTitle: String {
        switch purpose {
        case .selection:
            "Choose practice"
        case .launch:
            "Practice this deck"
        }
    }

    private func isSelected(_ mode: PracticeMode) -> Bool {
        guard case .selection(let selectedMode) = purpose else {
            return false
        }

        return mode == selectedMode
    }

    private func isEnabled(_ mode: PracticeMode) -> Bool {
        guard enabledModes.contains(mode) else { return false }

        if case .launch(let cardCounts) = purpose {
            return cardCounts[mode, default: 0] > 0
        }

        return true
    }

    private func subtitle(for mode: PracticeMode) -> String? {
        guard case .launch(let cardCounts) = purpose else { return nil }

        let count = cardCounts[mode, default: 0]
        return count == 1 ? "1 card" : "\(count) cards"
    }

}





#Preview("All Modes Available") {
    PracticeModePickerView(
        purpose: .selection(selectedMode: .recall),
        enabledModes: Set(PracticeMode.allCases),
        onSelect: { _ in }
    )
}

#Preview("With Disabled Mode") {
    PracticeModePickerView(
        purpose: .selection(selectedMode: .recall),
        enabledModes: Set(PracticeMode.allCases.dropLast()),
        onSelect: { _ in }
    )
}

#Preview("Launch Deck Practice") {
    PracticeModePickerView(
        purpose: .launch(
            cardCounts: Dictionary(
                uniqueKeysWithValues: PracticeMode.allCases.map { ($0, 8) }
            )
        ),
        enabledModes: Set(PracticeMode.allCases),
        onSelect: { _ in }
    )
}
