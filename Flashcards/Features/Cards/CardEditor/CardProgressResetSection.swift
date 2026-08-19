//
//  CardProgressResetSection.swift
//  Flashcards
//
//  Created by Codex on 19.08.2026.
//

import SwiftUI
import SwiftData

struct CardProgressResetSection: View {

    // MARK: - Properties
    @Environment(\.modelContext) private var modelContext

    let card: Card

    @State private var isResetConfirmationPresented = false
    @State private var resetErrorMessage: String?


    // MARK: - Body
    var body: some View {
        Section {
            LabeledContent("Status", value: statusTitle)

            Button(role: .destructive) {
                isResetConfirmationPresented = true
            } label: {
                Label(
                    "Reset Study Progress",
                    systemImage: "arrow.counterclockwise"
                )
                .foregroundStyle(canReset ? .red : .secondary)
            }
            .disabled(!canReset)
        } header: {
            Text("Study Progress")
        } footer: {
            Text(
                canReset
                    ? "The card will become new and available for practice again."
                    : "This card has no study progress yet."
            )
        }
        .alert(
            "Reset Study Progress?",
            isPresented: $isResetConfirmationPresented
        ) {
            Button("Cancel", role: .cancel) {}

            Button("Reset", role: .destructive, action: resetProgress)
        } message: {
            Text(
                "The review history and current interval for this card "
                + "will be permanently cleared."
            )
        }
        .alert(
            "Couldn’t Reset Progress",
            isPresented: isResetErrorPresented
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(resetErrorMessage ?? "Please try again.")
        }
    }


    // MARK: - Presentation
    private var canReset: Bool {
        switch card.progress.status {
        case .new:
            false
        case .inProgress, .mastered, .retired:
            true
        }
    }

    private var statusTitle: String {
        switch card.progress.status {
        case .new:
            "New"
        case .inProgress:
            "In Progress"
        case .mastered:
            "Mastered"
        case .retired:
            "Retired"
        }
    }

    private var isResetErrorPresented: Binding<Bool> {
        Binding(
            get: { resetErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    resetErrorMessage = nil
                }
            }
        )
    }


    // MARK: - Actions
    private func resetProgress() {
        let progress = card.progress
        let previousProgress = progress.makeSnapshot()

        withAnimation(.smooth(duration: 0.25)) {
            progress.reset()
        }

        do {
            try modelContext.save()
        } catch {
            progress.restore(from: previousProgress)
            resetErrorMessage = error.localizedDescription
        }
    }

}





#Preview {
    Form {
        CardProgressResetSection(
            card: PreviewSampleData.shared.cards.first!
        )
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
