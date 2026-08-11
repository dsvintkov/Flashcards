//
//  MultipleChoiceSessionView.swift
//  Flashcards
//
//  Created by Codex on 10.08.2026.
//

import SwiftUI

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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var questions: [MultipleChoiceQuestion]
    @State private var currentIndex = 0
    @State private var selectedOptionID: UUID?
    @State private var isAnswerRevealed = false

    private var currentQuestion: MultipleChoiceQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }

        return questions[currentIndex]
    }

    private var progress: Double {
        guard !questions.isEmpty else { return 0 }

        return Double(currentIndex + 1) / Double(questions.count)
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        optionPool: [Card],
        optionCount: Int
    ) {
        _questions = State(
            initialValue: MultipleChoiceQuestionFactory.makeQuestions(
                from: cards,
                optionPool: optionPool,
                optionCount: optionCount
            )
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if questions.isEmpty {
                emptyContent
            } else if let currentQuestion {
                studyContent(for: currentQuestion)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(currentIndex + 1) / \(questions.count)")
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

    private func studyContent(
        for question: MultipleChoiceQuestion
    ) -> some View {
        VStack(spacing: 0) {
            ProgressView(value: progress)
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
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .task(id: isAnswerRevealed) {
            guard isAnswerRevealed else { return }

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
                        selectedOptionID: selectedOptionID,
                        correctOptionID: isAnswerRevealed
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
                .opacity(isAnswerRevealed ? 0 : 1)
                .disabled(isAnswerRevealed)
                .accessibilityHidden(isAnswerRevealed)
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


    // MARK: - Temporary UI Actions
    private func select(_ option: MultipleChoiceOption) {
        guard !isAnswerRevealed else { return }

        selectedOptionID = option.id
        isAnswerRevealed = true
    }

    private func revealAnswer() {
        guard !isAnswerRevealed else { return }

        selectedOptionID = nil
        isAnswerRevealed = true
    }

    private func advanceAfterFeedback(
        for question: MultipleChoiceQuestion
    ) async {
        let isCorrect = selectedOptionID == question.correctOptionID
        let delay = isCorrect
            ? Constants.correctAnswerDelay
            : Constants.incorrectAnswerDelay

        do {
            try await Task.sleep(nanoseconds: delay)
        } catch {
            return
        }

        guard
            !Task.isCancelled,
            isAnswerRevealed,
            currentQuestion?.id == question.id
        else { return }

        if reduceMotion {
            showNextQuestion()
        } else {
            withAnimation(
                .easeInOut(duration: Constants.questionTransitionDuration)
            ) {
                showNextQuestion()
            }
        }
    }

    private func showNextQuestion() {
        guard !questions.isEmpty else { return }

        currentIndex = (currentIndex + 1) % questions.count
        selectedOptionID = nil
        isAnswerRevealed = false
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
}
