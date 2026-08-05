//
//  TypingSessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 05.08.2026.
//

import SwiftUI

struct TypingSessionView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 20
        static let progressViewBottomPadding: CGFloat = 28
        static let contentSpacing: CGFloat = 16
        static let sectionSpacing: CGFloat = 12
    }

    // MARK: - Properties
    @State private var session: TypingSessionState
    @State private var enteredAnswer = ""
    
    
    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
    ) {
        _session = State(initialValue: TypingSessionState(cards: cards))
    }
    
    
    // MARK: - Body
    var body: some View {
        Group {
            if let currentCard = session.currentCard {
                sessionContent(for: currentCard)
            } else {
                emptyContent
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
                            onListen: {},
                            onRevealFirstLetter: revealFirstLetter
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)

                TypingAnswerComposer(
                    answer: $enteredAnswer,
                    onSubmit: submitAnswer
                )
            }
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.bottom, Constants.sectionSpacing)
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
        
    }
    
    private func submitAnswer() {
        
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
}
