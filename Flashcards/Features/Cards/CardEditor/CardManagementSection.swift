//
//  CardManagementSection.swift
//  Flashcards
//
//  Created by Codex on 19.08.2026.
//

import SwiftUI
import SwiftData

struct CardManagementSection: View {

    private enum Action {
        case resetProgress
        case deleteCard
    }


    // MARK: - Properties
    @Environment(\.modelContext) private var modelContext

    let card: Card
    let onDeleted: () -> Void

    @State private var pendingAction: Action?
    @State private var errorMessage: String?


    // MARK: - Body
    var body: some View {
        Section("Card") {
            LabeledContent("Status", value: statusTitle)

            Button(role: .destructive) {
                pendingAction = .resetProgress
            } label: {
                Label(
                    "Reset Study Progress",
                    systemImage: "arrow.counterclockwise"
                )
                .foregroundStyle(canResetProgress ? .red : .secondary)
            }
            .disabled(!canResetProgress)

            Button(role: .destructive) {
                pendingAction = .deleteCard
            } label: {
                Label("Delete Card", systemImage: "trash")
                    .foregroundStyle(.red)
            }
        }
        .alert(
            actionTitle,
            isPresented: isActionPresented,
            presenting: pendingAction
        ) { action in
            Button("Cancel", role: .cancel) {}

            Button(actionButtonTitle(for: action), role: .destructive) {
                perform(action)
            }
        } message: { action in
            Text(actionMessage(for: action))
        }
        .alert(
            "Couldn’t Complete Action",
            isPresented: isErrorPresented
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Please try again.")
        }
    }


    // MARK: - Presentation
    private var canResetProgress: Bool {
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

    private var actionTitle: String {
        switch pendingAction {
        case .resetProgress:
            "Reset Study Progress?"
        case .deleteCard:
            "Delete Card?"
        case nil:
            ""
        }
    }

    private func actionButtonTitle(for action: Action) -> String {
        switch action {
        case .resetProgress:
            "Reset"
        case .deleteCard:
            "Delete"
        }
    }

    private func actionMessage(for action: Action) -> String {
        switch action {
        case .resetProgress:
            "The review history and current interval for this card "
                + "will be permanently cleared."
        case .deleteCard:
            "The card and its study history will be permanently deleted. "
                + "This action cannot be undone."
        }
    }

    private var isActionPresented: Binding<Bool> {
        Binding(
            get: { pendingAction != nil },
            set: { isPresented in
                if !isPresented {
                    pendingAction = nil
                }
            }
        )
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


    // MARK: - Actions
    private func perform(_ action: Action) {
        switch action {
        case .resetProgress:
            resetProgress()
        case .deleteCard:
            deleteCard()
        }
    }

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
            presentError(error.localizedDescription)
        }
    }

    private func deleteCard() {
        let affectedTags = card.tags

        card.tags.removeAll()
        card.deck.updatedAt = .now

        Tag.deleteOrphans(among: affectedTags, from: modelContext)
        modelContext.delete(card)

        do {
            try modelContext.save()
            onDeleted()
        } catch {
            modelContext.rollback()
            presentError(error.localizedDescription)
        }
    }

    private func presentError(_ message: String) {
        pendingAction = nil

        Task { @MainActor in
            await Task.yield()
            errorMessage = message
        }
    }

}





#Preview {
    Form {
        CardManagementSection(
            card: PreviewSampleData.shared.cards.first!,
            onDeleted: {}
        )
    }
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
