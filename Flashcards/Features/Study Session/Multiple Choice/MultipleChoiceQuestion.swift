//
//  MultipleChoiceQuestion.swift
//  Flashcards
//
//  Created by Codex on 10.08.2026.
//

import Foundation

struct MultipleChoiceOption: Identifiable, Equatable {
    let id: UUID
    let text: String
}



struct MultipleChoiceQuestion: Identifiable {
    let sessionCard: PracticeSessionCard
    let promptText: String
    let options: [MultipleChoiceOption]

    var id: UUID { sessionCard.id }
    
    var correctOptionID: UUID { sessionCard.id }
}



@MainActor
enum MultipleChoiceQuestionFactory {

    static func makeQuestions(
        from sessionCards: [PracticeSessionCard],
        optionPool: [Card],
        optionCount: Int
    ) -> [MultipleChoiceQuestion] {
        sessionCards.map { sessionCard in
            makeQuestion(
                for: sessionCard,
                optionPool: optionPool,
                optionCount: optionCount
            )
        }
    }


    // MARK: - Private Methods
    private static func makeQuestion(
        for sessionCard: PracticeSessionCard,
        optionPool: [Card],
        optionCount: Int
    ) -> MultipleChoiceQuestion {
        let correctOption = MultipleChoiceOption(
            id: sessionCard.card.id,
            text: answerText(
                for: sessionCard.card,
                initialSide: sessionCard.initialSide
            )
        )
        let requestedDistractorCount = max(1, optionCount - 1)
        var usedAnswers: Set<String> = [normalized(correctOption.text)]
        
        let distractors = optionPool
            .shuffled()
            .filter { $0.id != sessionCard.card.id }
            .compactMap { card -> MultipleChoiceOption? in
                let text = answerText(
                    for: card,
                    initialSide: sessionCard.initialSide
                )
                let normalizedText = normalized(text)
                
                guard !usedAnswers.contains(normalizedText) else { return nil }
                
                usedAnswers.insert(normalizedText)
                return MultipleChoiceOption(id: card.id, text: text)
            }
        
        let options = (
            [correctOption] + Array(distractors.prefix(requestedDistractorCount))
        )
            .shuffled()
        
        return MultipleChoiceQuestion(
            sessionCard: sessionCard,
            promptText: promptText(for: sessionCard),
            options: options
        )
    }

    private static func promptText(
        for sessionCard: PracticeSessionCard
    ) -> String {
        switch sessionCard.initialSide {
        case .front:
            sessionCard.card.front

        case .back:
            sessionCard.card.back
        }
    }

    private static func answerText(
        for card: Card,
        initialSide: FlashcardSide
    ) -> String {
        switch initialSide {
        case .front:
            card.back

        case .back:
            card.front
        }
    }

    private static func normalized(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }
}
