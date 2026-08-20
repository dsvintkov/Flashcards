//
//  IntervalSettingsView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 17.07.2026.
//

import SwiftUI
import SwiftData

struct IntervalSettingsView: View {
    private typealias Rules = RepetitionSettings.Rules
    
    // MARK: - Private Constants
    private enum Constants {
        static let modalScreenHeight: CGFloat = 300
    }
    
    
    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext

    @Query private var cards: [Card]

    @State private var intervalEditorRoute: IntervalEditorRoute?
    @State private var pendingErrorMessage: String?
    @State private var errorMessage: String?
    
    
    // MARK: - Body
    var body: some View {
        Form {
            Section {
                IntegerSettingStepper(
                    title: "Repetition Stages",
                    rules: Rules.stageCount,
                    value: stageCountBinding
                )
            } footer: {
                Text("You can use between 5 and 7 stages")
            }
            
            Section {
                ForEach(0..<settings.repetition.stageCount, id: \.self) { index in
                    Button {
                        intervalEditorRoute = IntervalEditorRoute(index: index)
                    } label: {
                        RepetitionRow(index: index)
                    }
                    .foregroundStyle(.primary)
                }
            } footer: {
                Text(
                    "Each interval is counted after a successful response"
                )
            }
        }
        .navigationTitle("Intervals")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(
            item: $intervalEditorRoute,
            onDismiss: presentPendingError
        ) { route in
            IntervalEditorView(
                index: route.index,
                initialIntervalInMinutes: settings.repetition.intervalsInMinutes[route.index]
            ) { intervalInMinutes in
                updateInterval(
                    at: route.index,
                    to: intervalInMinutes
                )
            }
            .presentationDetents([.height(Constants.modalScreenHeight)])
            .presentationDragIndicator(.visible)
        }
        .alert(
            "Couldn’t Update Repetition Settings",
            isPresented: isErrorPresented
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Please try again.")
        }
    }


    // MARK: - Actions
    private func updateStageCount(to stageCount: Int) {
        let previousStageCount = settings.repetition.stageCount
        let newStageCount = Rules.stageCount.clamp(stageCount)

        guard previousStageCount != newStageCount else { return }

        let snapshot = ReviewScheduler().normalize(
            cards: cards,
            forStageCount: newStageCount,
            intervalsInMinutes: settings.repetition.intervalsInMinutes
        )

        settings.repetition.stageCount = newStageCount

        do {
            try modelContext.save()
        } catch {
            snapshot.restore()
            settings.repetition.stageCount = previousStageCount
            errorMessage = error.localizedDescription
        }
    }

    private func updateInterval(
        at index: Int,
        to intervalInMinutes: Int
    ) {
        let previousInterval = settings.repetition.intervalsInMinutes[index]

        guard previousInterval != intervalInMinutes else { return }

        let snapshot = ReviewScheduler().reschedule(
            cards: cards,
            forIntervalAt: index,
            intervalInMinutes: intervalInMinutes
        )

        settings.repetition.intervalsInMinutes[index] = intervalInMinutes

        do {
            try modelContext.save()
        } catch {
            snapshot.restore()
            settings.repetition.intervalsInMinutes[index] = previousInterval
            pendingErrorMessage = error.localizedDescription
        }
    }

    private func presentPendingError() {
        guard let pendingErrorMessage else { return }

        self.pendingErrorMessage = nil
        errorMessage = pendingErrorMessage
    }

    private var isErrorPresented: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    errorMessage = nil
                }
            }
        )
    }

    private var stageCountBinding: Binding<Int> {
        Binding(
            get: { settings.repetition.stageCount },
            set: updateStageCount(to:)
        )
    }

}



private struct IntervalEditorRoute: Identifiable {
    let index: Int

    var id: Int { index }
}





#Preview {
    NavigationStack {
        IntervalSettingsView()
            .environment(AppSettingsStore())
    }
}
