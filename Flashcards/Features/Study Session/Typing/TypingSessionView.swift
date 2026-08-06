//
//  TypingSessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 05.08.2026.
//

import SwiftUI
import SwiftData

struct TypingSessionView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 20
        static let progressViewBottomPadding: CGFloat = 28
        static let contentSpacing: CGFloat = 16
        static let sectionSpacing: CGFloat = 12
    }

    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext

    @State private var session: TypingSessionState
    @State private var enteredAnswer = ""

    @FocusState private var isAnswerFocused: Bool

    private var undoAction: (() -> Void)? {
        guard session.canUndo else { return nil }

        return undoLastReview
    }
    
    
    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        _session = State(
            initialValue: TypingSessionState(
                cards: cards,
                progressPolicy: progressPolicy
            )
        )
    }
    
    
    // MARK: - Body
    var body: some View {
        Group {
            if session.cards.isEmpty {
                emptyContent
            } else if session.isCompleted {
                completionContent
            } else if let currentCard = session.currentCard {
                sessionContent(for: currentCard)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(
                    "\(session.displayedCardNumber) / \(session.cards.count)"
                )
                .font(.headline)
            }
        }
    }


    // MARK: - Content
    private var emptyContent: some View {
        ContentUnavailableView(
            "No cards to study",
            systemImage: "keyboard"
        )
    }

    private var completionContent: some View {
        SessionResultView(
            summary: session.summary,
            onUndo: undoAction
        )
    }

    private func sessionContent(
        for currentCard: PracticeSessionCard
    ) -> some View {
        VStack(spacing: Constants.progressViewBottomPadding) {
            ProgressView(value: session.progress)
                .progressViewStyle(.linear)
                .frame(maxWidth: .infinity)

            VStack(spacing: Constants.contentSpacing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        Text(promptTitle(for: currentCard))
                            .font(.caption.weight(.bold))
                            .tracking(1.2)
                            .foregroundStyle(.secondary)

                        TypingPromptCard(sessionCard: currentCard)

                        TypingSupportControls(
                            canRevealFirstLetter:
                                session.canSubmitAnswer && enteredAnswer.isEmpty,
                            canRevealAnswer: session.canRevealAnswer,
                            onListen: {},
                            onRevealFirstLetter: revealFirstLetter,
                            onRevealAnswer: revealAnswer
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)

                if let outcome = session.outcome {
                    TypingAnswerFeedbackView(outcome: outcome)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                TypingAnswerComposer(
                    answer: $enteredAnswer,
                    outcome: session.outcome,
                    isFocused: $isAnswerFocused,
                    onSubmit: submitAnswer,
                    onAdvance: advance
                )
            }
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.bottom, Constants.sectionSpacing)
        }
        .animation(.easeInOut(duration: 0.2), value: session.outcome)
        .task(id: currentCard.id) {
            guard session.outcome == nil else { return }

            isAnswerFocused = true
        }
    }


    // MARK: - Presentation
    private func promptTitle(
        for sessionCard: PracticeSessionCard
    ) -> LocalizedStringKey {
        switch sessionCard.initialSide {
        case .front:
            "TYPE THE DEFINITION"
        case .back:
            "TYPE THE TERM"
        }
    }


    // MARK: - Actions
    private func revealFirstLetter() {
        guard
            session.canSubmitAnswer,
            enteredAnswer.isEmpty,
            let firstLetter = session.currentCard?.expectedTextAnswer.first
        else {
            return
        }

        enteredAnswer = String(firstLetter)
        isAnswerFocused = true
    }

    private func revealAnswer() {
        guard let expectedAnswer = session.currentCard?.expectedTextAnswer else {
            return
        }

        do {
            try session.revealAnswer(
                settings: settings.repetition,
                modelContext: modelContext
            )
            enteredAnswer = expectedAnswer
            isAnswerFocused = false
        } catch {
            assertionFailure("Failed to reveal answer: \(error)")
        }
    }

    private func submitAnswer() {
        do {
            try session.submitAnswer(
                enteredAnswer,
                settings: settings.repetition,
                modelContext: modelContext
            )
            isAnswerFocused = false
        } catch {
            assertionFailure("Failed to submit answer: \(error)")
        }
    }

    private func advance() {
        session.advance()
        enteredAnswer = ""

        guard !session.isCompleted else { return }

        isAnswerFocused = true
    }

    private func undoLastReview() {
        do {
            try session.undo(modelContext: modelContext)
            enteredAnswer = ""
            isAnswerFocused = true
        } catch {
            assertionFailure("Failed to undo typed answer: \(error)")
        }
    }
    
}





#Preview {
    NavigationStack {
        TypingSessionView(
            cards: PreviewSampleData.shared.cards.map {
                PracticeSessionCard(
                    card: $0,
                    initialSide: .front
                )
            }
        )
    }
    .environment(AppSettingsStore())
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
