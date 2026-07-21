//
//  RepetitionRow.swift
//  Flashcards
//
//  Created by Denis Svintkov on 20.07.2026.
//

import SwiftUI

struct RepetitionRow: View {
    @Environment(AppSettingsStore.self) private var settings
    
    let index: Int
    
    
    // MARK: - Body
    var body: some View {
        HStack {
            Label(
                "Repetition \(index + 1)",
                systemImage: "\(index + 1).circle"
            )

            Spacer()

            Text(formattedInterval(at: index))
                .foregroundStyle(.secondary)

            Image(systemName: "chevron.up.chevron.down")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
    
    // MARK: - Formatting
    private func formattedInterval(at index: Int) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.unitsStyle = .abbreviated
        formatter.maximumUnitCount = 1

        let minutes = settings.repetition.intervalsInMinutes[index]
        return formatter.string(from: TimeInterval(minutes * 60)) ?? "\(minutes) min"
    }
}

#Preview {
    RepetitionRow(index: 5)
        .environment(AppSettingsStore())
}
