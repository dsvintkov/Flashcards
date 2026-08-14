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
        static let headerAndContentSpacing: CGFloat = 24
        static let contentSpacing: CGFloat = 16
        static let sectionSpacing: CGFloat = 12
        
        static let cardExitOffset: CGFloat = 700
        static let cardExitRotation = 8.0
        static let cardTransitionDuration = 0.32
    }

    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var session: TypingSessionState
    @State private var enteredAnswer = ""
    @State private var cardOffset: CGFloat = 0
    @State private var cardRotation = 0.0
    @State private var isCardTransitioning = false
    @State private var nextSessionCards: [PracticeSessionCard] = []

    @FocusState private var isAnswerFocused: Bool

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
            onStartNewSession: startNewSessionAction,
            repeatSessionTitle: "Retry Missed Cards",
            onRepeatSession: retryMissedCardsAction
        )
        .task {
            prepareNextSession()
        }
    }

    private func sessionContent(
        for currentCard: PracticeSessionCard
    ) -> some View {
        VStack(spacing: Constants.contentSpacing) {
            ScrollView {
                VStack(
                    alignment: .leading,
                    spacing: Constants.sectionSpacing
                ) {
                    Text(promptTitle(for: currentCard))
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)
                        .enclosingScrollTopEdgePinned()

                    TypingCardStack(
                        currentCard: currentCard,
                        nextCard: session.nextCard,
                        horizontalOffset: cardOffset,
                        rotation: cardRotation,
                        isTransitioning: isCardTransitioning
                    )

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
                    .allowsHitTesting(!isCardTransitioning)
                }
                .padding(.horizontal, Constants.horizontalPadding)
            }
            .safeAreaInset(edge: .top, spacing: Constants.headerAndContentSpacing) {
                progressHeader
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .scrollClipDisabled()

            if let outcome = session.outcome {
                TypingAnswerFeedbackView(outcome: outcome)
                    .padding(.horizontal, Constants.horizontalPadding)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            TypingAnswerComposer(
                answer: $enteredAnswer,
                outcome: session.outcome,
                canAdvance: session.canAdvance && !isCardTransitioning,
                isFocused: $isAnswerFocused,
                onSubmit: submitAnswer,
                onRetry: retryAnswer,
                onAdvance: advance
            )
            .padding(.horizontal, Constants.horizontalPadding)
        }
        .padding(.bottom, Constants.sectionSpacing)
        .animation(.easeInOut(duration: 0.2), value: session.outcome)
        .task(id: currentCard.id) {
            guard session.outcome == nil else { return }

            isAnswerFocused = true
        }
    }

    private var progressHeader: some View {
        VStack(spacing: 0) {
            ProgressView(value: session.progress)
                .progressViewStyle(.linear)
                .frame(maxWidth: .infinity)
        }
        .background(.background)
        .zIndex(1)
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

        session.revealAnswer()
        enteredAnswer = expectedAnswer
        isAnswerFocused = false
    }

    private func submitAnswer() {
        session.submitAnswer(enteredAnswer)
        isAnswerFocused = false
    }

    private func retryAnswer() {
        session.retryAnswer()
        isAnswerFocused = true
    }

    private func advance() {
        guard
            !isCardTransitioning,
            session.canAdvance,
            let outcome = session.outcome
        else {
            return
        }

        guard !reduceMotion else {
            completeCardTransition()
            return
        }

        let direction = exitDirection(for: outcome)

        withAnimation(.easeIn(duration: Constants.cardTransitionDuration)) {
            isCardTransitioning = true
            cardOffset = direction * Constants.cardExitOffset
            cardRotation = direction * Constants.cardExitRotation
        } completion: {
            completeCardTransition()
        }
    }


    // MARK: - Session Actions
    private func startNewSession() {
        beginSession(with: nextSessionCards)
    }

    private func retryMissedCards() {
        let missedCards = session.missedCards.shuffled()

        beginSession(
            with: missedCards,
            progressPolicy: .practiceOnly
        )
    }

    private func beginSession(
        with cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        guard !cards.isEmpty else { return }

        session = TypingSessionState(
            cards: cards,
            progressPolicy: progressPolicy
        )
        enteredAnswer = ""
        cardOffset = 0
        cardRotation = 0
        isCardTransitioning = false
        nextSessionCards = []
        isAnswerFocused = true
    }

    private func prepareNextSession() {
        do {
            nextSessionCards = try PracticeSessionProvider().readySessionCards(
                for: .typing,
                settings: settings.practiceModes,
                repeatMastered: settings.repeatLearned,
                modelContext: modelContext
            )
        } catch {
            nextSessionCards = []
            assertionFailure(
                "Failed to fetch cards for the next typing session: \(error)"
            )
        }
    }
    

    // MARK: - Transition
    private func exitDirection(for outcome: TypingAttemptOutcome) -> CGFloat {
        switch outcome {
        case .correct(_):
            1

        case .incorrect(_), .revealed(_):
            -1
        }
    }

    private func completeCardTransition() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        var didAdvance = false

        withTransaction(transaction) {
            do {
                try session.advance(
                    settings: settings.repetition,
                    modelContext: modelContext
                )
                enteredAnswer = ""
                didAdvance = true
            } catch {
                assertionFailure("Failed to save typed answer: \(error)")
            }

            cardOffset = 0
            cardRotation = 0
            isCardTransitioning = false
        }

        guard didAdvance else { return }
        guard !session.isCompleted else { return }

        isAnswerFocused = true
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
