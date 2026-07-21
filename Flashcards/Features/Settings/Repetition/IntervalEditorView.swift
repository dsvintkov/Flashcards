//
//  IntervalEditorView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 20.07.2026.
//

import SwiftUI

struct IntervalEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let index: Int

    private let onSave: (Int) -> Void

    @State private var selectedIntervalInMinutes: Int


    // MARK: - Initialization
    init(
        index: Int,
        initialIntervalInMinutes: Int,
        onSave: @escaping (Int) -> Void
    ) {
        self.index = index
        self.onSave = onSave
        _selectedIntervalInMinutes = State(initialValue: initialIntervalInMinutes)
    }


    // MARK: - Properties
    private var availableIntervalsInMinutes: [Int] {
        AppSettingsStore.repetitionIntervalOptionsInMinutes[index]
    }


    // MARK: - Body
    var body: some View {
        NavigationStack {
            Picker("Interval", selection: $selectedIntervalInMinutes) {
                ForEach(availableIntervalsInMinutes, id: \.self) { minutes in
                    Text(formattedInterval(minutes))
                        .tag(minutes)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .navigationTitle("Repetition \(index + 1)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(selectedIntervalInMinutes)
                        dismiss()
                    }
                }
            }
        }
    }


    // MARK: - Formatting
    private func formattedInterval(_ minutes: Int) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.unitsStyle = .full
        formatter.maximumUnitCount = 1

        return formatter.string(from: TimeInterval(minutes * 60)) ?? "\(minutes) minutes"
    }
    
}





#Preview {
    IntervalEditorView(index: 2, initialIntervalInMinutes: 480) { _ in }
}
