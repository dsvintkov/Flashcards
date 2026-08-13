//
//  PracticeModePickerView.swift
//  Flashcards
//
//  Created by Codex on 13.08.2026.
//

import SwiftUI

struct PracticeModePickerView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 18
        static let gridSpacing: CGFloat = 10
    }


    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss

    let selectedMode: PracticeMode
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
                        isSelected: mode == selectedMode,
                        isEnabled: enabledModes.contains(mode),
                        action: { onSelect(mode) }
                    )
                }
            }
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.top, 8)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Choose practice")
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

}





#Preview("All Modes Available") {
    PracticeModePickerView(
        selectedMode: .recall,
        enabledModes: Set(PracticeMode.allCases),
        onSelect: { _ in }
    )
}

#Preview("With Disabled Mode") {
    PracticeModePickerView(
        selectedMode: .recall,
        enabledModes: Set(PracticeMode.allCases.dropLast()),
        onSelect: { _ in }
    )
}
