//
//  MatchingSessionView.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import SwiftUI
import SwiftData

struct MatchingSessionView: View {

    private enum MatchFeedback: Hashable {
        case correct(pairID: UUID)
        case incorrect(firstTileID: UUID, secondTileID: UUID)

        func contains(tile: MatchingTile) -> Bool {
            switch self {
            case let .correct(pairID):
                tile.pairID == pairID

            case let .incorrect(firstTileID, secondTileID):
                tile.id == firstTileID || tile.id == secondTileID
            }
        }
    }

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 18
        static let gridSpacing: CGFloat = 12
        static let correctFeedbackDelay: UInt64 = 500_000_000
        static let incorrectFeedbackDelay: UInt64 = 650_000_000
        static let completedRoundDelay: UInt64 = 600_000_000
        static let removalAnimationDuration = 0.24
        static let roundTransitionDuration = 0.28
    }


    // MARK: - Properties
    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var session: MatchingSessionState
    @State private var selectedTileID: UUID?
    @State private var feedback: MatchFeedback?
    @State private var shakeTrigger = 0
    @State private var nextSessionCards: [PracticeSessionCard] = []

    private let columns = [
        GridItem(.flexible(), spacing: Constants.gridSpacing),
        GridItem(.flexible(), spacing: Constants.gridSpacing)
    ]

    private var startNewSessionAction: (() -> Void)? {
        guard !nextSessionCards.isEmpty else { return nil }

        return { startNewSession() }
    }

    private var retryMissedPairsAction: (() -> Void)? {
        guard !session.missedCards.isEmpty else { return nil }

        return { retryMissedPairs() }
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        pairsPerRound: Int,
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        _session = State(
            initialValue: MatchingSessionState(
                cards: cards,
                pairsPerRound: pairsPerRound,
                progressPolicy: progressPolicy
            )
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if session.rounds.isEmpty {
                emptyContent
            } else if session.isCompleted {
                completionContent
            } else if let currentRound = session.currentRound {
                roundContent(currentRound)
            }
        }
        .navigationTitle("Match pairs")
        .navigationBarTitleDisplayMode(.inline)
    }


    // MARK: - Content
    private var emptyContent: some View {
        ContentUnavailableView(
            "No cards to match",
            systemImage: "square.grid.2x2"
        )
    }

    private var completionContent: some View {
        SessionResultView(
            summary: session.summary,
            onStartNewSession: startNewSessionAction,
            repeatSessionTitle: "Retry Missed Pairs",
            onRepeatSession: retryMissedPairsAction
        )
        .task {
            prepareNextSession()
        }
    }

    private func roundContent(_ round: MatchingRound) -> some View {
        VStack(spacing: 0) {
            ProgressView(value: session.roundProgress)
                .progressViewStyle(.linear)
                .frame(maxWidth: .infinity)

            ScrollView {
                VStack(spacing: 18) {
                    roundHeader(round)

                    LazyVGrid(columns: columns, spacing: Constants.gridSpacing) {
                        ForEach(round.tiles) { tile in
                            MatchingTileView(
                                tile: tile,
                                appearance: appearance(for: tile),
                                shakeTrigger: shakeTrigger,
                                reduceMotion: reduceMotion,
                                onSelect: { select(tile) }
                            )
                        }
                    }
                }
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.vertical, 24)
                .enclosingScrollTopEdgePinned()
                .id(round.id)
                .transition(roundTransition)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .task(id: feedback) {
            guard let feedback else { return }

            await resolve(feedback)
        }
    }

    private func roundHeader(_ round: MatchingRound) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(
                    "Round \(session.displayedRoundNumber) of \(session.rounds.count)"
                )
                    .font(.headline)

                Spacer()

                Text("\(session.completedPairIDs.count) / \(round.pairCount)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Text("Select two cards that belong together")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }


    // MARK: - Presentation
    private func appearance(
        for tile: MatchingTile
    ) -> MatchingTileView.Appearance {
        if session.completedPairIDs.contains(tile.pairID) {
            return .removed
        }

        if let feedback, feedback.contains(tile: tile) {
            switch feedback {
            case .correct:
                return .matched

            case .incorrect:
                return .incorrect
            }
        }

        if selectedTileID == tile.id {
            return .selected
        }

        return .neutral
    }
    

    // MARK: - Actions
    private func select(_ tile: MatchingTile) {
        guard
            feedback == nil,
            !session.completedPairIDs.contains(tile.pairID)
        else {
            return
        }

        guard let selectedTileID else {
            self.selectedTileID = tile.id
            return
        }

        guard selectedTileID != tile.id else {
            self.selectedTileID = nil
            return
        }

        guard let selectedTile = session.currentRound?.tiles.first(
            where: { $0.id == selectedTileID }
        ) else {
            self.selectedTileID = tile.id
            return
        }

        self.selectedTileID = nil

        if selectedTile.pairID == tile.pairID {
            feedback = .correct(pairID: tile.pairID)
        } else {
            session.recordMistake(
                between: selectedTile.pairID,
                and: tile.pairID
            )
            shakeTrigger += 1
            feedback = .incorrect(
                firstTileID: selectedTile.id,
                secondTileID: tile.id
            )
        }
    }

    private func resolve(_ feedback: MatchFeedback) async {
        switch feedback {
        case let .correct(pairID):
            guard await wait(for: Constants.correctFeedbackDelay) else { return }
            guard self.feedback == feedback else { return }

            var didCompletePair = false

            withOptionalAnimation(
                .easeInOut(duration: Constants.removalAnimationDuration)
            ) {
                didCompletePair = completePair(pairID)
            }

            guard didCompletePair else {
                self.feedback = nil
                return
            }

            if session.isCurrentRoundCompleted {
                guard await wait(for: Constants.completedRoundDelay) else {
                    return
                }

                showNextRound()
            } else {
                self.feedback = nil
            }

        case .incorrect:
            guard await wait(for: Constants.incorrectFeedbackDelay) else {
                return
            }
            guard self.feedback == feedback else { return }

            self.feedback = nil
        }
    }

    private func showNextRound() {
        let changes = {
            feedback = nil
            selectedTileID = nil
            session.advanceRound()
        }

        withOptionalAnimation(
            .easeInOut(duration: Constants.roundTransitionDuration),
            changes: changes
        )
    }

    private func completePair(_ pairID: UUID) -> Bool {
        do {
            return try session.completePair(
                pairID,
                settings: settings.repetition,
                modelContext: modelContext
            )
        } catch {
            assertionFailure("Failed to save matching result: \(error)")
            return false
        }
    }


    // MARK: - Session Actions
    private func startNewSession() {
        beginSession(with: nextSessionCards)
    }

    private func retryMissedPairs() {
        beginSession(
            with: session.missedCards.shuffled(),
            progressPolicy: .practiceOnly
        )
    }

    private func beginSession(
        with cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        guard !cards.isEmpty else { return }

        session = MatchingSessionState(
            cards: cards,
            pairsPerRound: settings.practiceModes.matching.pairsPerRound,
            progressPolicy: progressPolicy
        )
        selectedTileID = nil
        feedback = nil
        shakeTrigger = 0
        nextSessionCards = []
    }

    private func prepareNextSession() {
        do {
            nextSessionCards = try PracticeSessionProvider().readySessionCards(
                for: .matching,
                settings: settings.practiceModes,
                repeatMastered: settings.repeatLearned,
                modelContext: modelContext
            )
        } catch {
            nextSessionCards = []
            assertionFailure(
                "Failed to fetch cards for the next matching session: \(error)"
            )
        }
    }

    private func wait(for nanoseconds: UInt64) async -> Bool {
        do {
            try await Task.sleep(nanoseconds: nanoseconds)
            return !Task.isCancelled
        } catch {
            return false
        }
    }

    private func withOptionalAnimation(
        _ animation: Animation,
        changes: () -> Void
    ) {
        if reduceMotion {
            changes()
        } else {
            withAnimation(animation, changes)
        }
    }


    // MARK: - Transitions
    private var roundTransition: AnyTransition {
        guard !reduceMotion else { return .identity }

        return .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

}





#Preview {
    NavigationStack {
        MatchingSessionView(
            cards: PreviewSampleData.shared.cards.prefix(12).map {
                PracticeSessionCard(card: $0, initialSide: .front)
            },
            pairsPerRound: 4
        )
    }
    .environment(AppSettingsStore())
    .modelContainer(PreviewSampleData.shared.modelContainer)
}
