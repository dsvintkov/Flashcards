//
//  MultipleChoiceSessionView.swift
//  Flashcards
//
//  Created by Codex on 10.08.2026.
//

import SwiftUI
import SwiftData

struct MultipleChoiceSessionView: View {


    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 20
        static let contentSpacing: CGFloat = 20
        static let optionSpacing: CGFloat = 11
        
        static let correctAnswerDelay: UInt64 = 900_000_000
        static let incorrectAnswerDelay: UInt64 = 1_800_000_000
        static let questionTransitionDuration = 0.28
    }


    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var session: MultipleChoiceSessionState
    @State private var nextSessionCards: [PracticeSessionCard] = []

    private var startNewSessionAction: (() -> Void)? {
        guard !nextSessionCards.isEmpty else { return nil }

        return { startNewSession() }
    }

    private var retryMissedCardsAction: (() -> Void)? {
        guard !session.missedCards.isEmpty else { return nil }

        return { retryMissedCards() }
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        optionPool: [Card],
        optionCount: Int,
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        _session = State(
            initialValue: MultipleChoiceSessionState(
                cards: cards,
                optionPool: optionPool,
                optionCount: optionCount,
                progressPolicy: progressPolicy
            )
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if session.questions.isEmpty {
                emptyContent
            } else if session.isCompleted {
                completionContent
            } else if let currentQuestion = session.currentQuestion {
                studyContent(for: currentQuestion)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(
                    "\(session.displayedQuestionNumber) / \(session.questions.count)"
                )
                    .font(.headline)
            }
        }
    }


    // MARK: - Content
    private var emptyContent: some View {
        ContentUnavailableView(
            "No cards to display",
            systemImage: "checkmark.circle"
        )
    }

    private var completionContent: some View {
        SessionResultView(
            summary: session.summary,
            onStartNewSession: startNewSessionAction,
            repeatSessionTitle: "Retry Missed Questions",
            onRepeatSession: retryMissedCardsAction
        )
        .task {
            prepareNextSession()
        }
    }

    private func studyContent(
        for question: MultipleChoiceQuestion
    ) -> some View {
        VStack(spacing: 0) {
            ProgressView(value: session.progress)
                .progressViewStyle(.linear)
                .frame(maxWidth: .infinity)

            ScrollView {
                ZStack(alignment: .top) {
                    questionContent(for: question)
                        .padding(.horizontal, Constants.horizontalPadding)
                        .padding(.vertical, 28)
                        .id(question.id)
                        .transition(questionTransition)
                }
                .frame(maxWidth: .infinity)
                .enclosingScrollTopEdgePinned()
            }
            .scrollIndicators(.hidden)
        }
        .task(id: session.outcome) {
            guard session.outcome != nil else { return }

            await advanceAfterFeedback(for: question)
        }
    }

    private func questionContent(
        for question: MultipleChoiceQuestion
    ) -> some View {
        VStack(spacing: Constants.contentSpacing) {
            VStack(alignment: .leading, spacing: 10) {
                Text(instructionTitle(for: question))
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)

                MultipleChoicePromptCard(text: question.promptText)
            }

            VStack(spacing: Constants.optionSpacing) {
                ForEach(
                    Array(question.options.enumerated()),
                    id: \.element.id
                ) { index, option in
                    MultipleChoiceOptionRow(
                        option: option,
                        index: index,
                        selectedOptionID: session.selectedOptionID,
                        correctOptionID: session.isAnswerRevealed
                            ? question.correctOptionID
                            : nil,
                        onSelect: { select(option) }
                    )
                }
            }

            Button("I don’t know", action: revealAnswer)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
                .opacity(session.isAnswerRevealed ? 0 : 1)
                .disabled(!session.canAnswer)
                .accessibilityHidden(session.isAnswerRevealed)
        }
    }


    // MARK: - Presentation
    private func instructionTitle(
        for question: MultipleChoiceQuestion
    ) -> LocalizedStringKey {
        switch question.sessionCard.initialSide {
        case .front:
            "CHOOSE THE DEFINITION"

        case .back:
            "CHOOSE THE TERM"
        }
    }

    private var questionTransition: AnyTransition {
        guard !reduceMotion else { return .identity }

        return .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }


    // MARK: - Actions
    private func select(_ option: MultipleChoiceOption) {
        session.selectOption(id: option.id)
    }

    private func revealAnswer() {
        session.revealAnswer()
    }

    private func advanceAfterFeedback(
        for question: MultipleChoiceQuestion
    ) async {
        guard let outcome = session.outcome else { return }

        let delay: UInt64 = outcome == .correct
            ? Constants.correctAnswerDelay
            : Constants.incorrectAnswerDelay

        do {
            try await Task.sleep(nanoseconds: delay)
        } catch {
            return
        }

        guard
            !Task.isCancelled,
            session.outcome == outcome,
            session.currentQuestion?.id == question.id
        else { return }

        if reduceMotion {
            completeQuestion()
        } else {
            withAnimation(
                .easeInOut(duration: Constants.questionTransitionDuration)
            ) {
                completeQuestion()
            }
        }
    }

    private func completeQuestion() {
        do {
            try session.advance(
                settings: settings.repetition,
                modelContext: modelContext
            )
        } catch {
            assertionFailure("Failed to save multiple-choice answer: \(error)")
        }
    }


    // MARK: - Session Actions
    private func startNewSession() {
        beginSession(with: nextSessionCards)
    }

    private func retryMissedCards() {
        beginSession(
            with: session.missedCards.shuffled(),
            optionPool: session.optionPool,
            progressPolicy: .practiceOnly
        )
    }

    private func beginSession(
        with cards: [PracticeSessionCard],
        optionPool: [Card]? = nil,
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        guard !cards.isEmpty else { return }

        let resolvedOptionPool = optionPool ?? cards.map(\.card)

        session = MultipleChoiceSessionState(
            cards: cards,
            optionPool: resolvedOptionPool,
            optionCount: session.optionCount,
            progressPolicy: progressPolicy
        )
        nextSessionCards = []
    }

    private func prepareNextSession() {
        do {
            nextSessionCards = try PracticeSessionProvider().readySessionCards(
                for: .multipleChoice,
                settings: settings.practiceModes,
                repeatMastered: settings.repeatLearned,
                modelContext: modelContext
            )
        } catch {
            nextSessionCards = []
            assertionFailure(
                "Failed to fetch cards for the next multiple-choice session: \(error)"
            )
        }
    }
    
}





#Preview {
    let cards = PreviewSampleData.shared.cards

    NavigationStack {
        MultipleChoiceSessionView(
            cards: cards.prefix(5).map {
                PracticeSessionCard(
                    card: $0,
                    initialSide: .front
                )
            },
            optionPool: cards,
            optionCount: 4
        )
    }
    .environment(AppSettingsStore())
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
