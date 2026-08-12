//
//  MatchingSessionView.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import SwiftUI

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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var rounds: [MatchingRound]
    @State private var currentRoundIndex = 0
    @State private var selectedTileID: UUID?
    @State private var feedback: MatchFeedback?
    @State private var matchedPairIDs: Set<UUID> = []
    @State private var shakeTrigger = 0
    @State private var isCompleted = false

    private let columns = [
        GridItem(.flexible(), spacing: Constants.gridSpacing),
        GridItem(.flexible(), spacing: Constants.gridSpacing)
    ]

    private var currentRound: MatchingRound? {
        guard rounds.indices.contains(currentRoundIndex) else { return nil }

        return rounds[currentRoundIndex]
    }

    private var roundProgress: Double {
        guard let currentRound, currentRound.pairCount > 0 else { return 0 }

        return Double(matchedPairIDs.count) / Double(currentRound.pairCount)
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        pairsPerRound: Int
    ) {
        _rounds = State(
            initialValue: MatchingRoundFactory.makeRounds(
                from: cards,
                pairsPerRound: pairsPerRound
            )
        )
    }


    // MARK: - Body
    var body: some View {
        Group {
            if rounds.isEmpty {
                emptyContent
            } else if isCompleted {
                completionContent
            } else if let currentRound {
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
        ContentUnavailableView(
            "Practice completed",
            systemImage: "checkmark.circle.fill",
            description: Text("All pairs have been matched.")
        )
    }

    private func roundContent(_ round: MatchingRound) -> some View {
        VStack(spacing: 0) {
            ProgressView(value: roundProgress)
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
                .id(round.id)
                .transition(roundTransition)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .task(id: feedback) {
            guard let feedback else { return }

            await resolve(feedback, in: round)
        }
    }

    private func roundHeader(_ round: MatchingRound) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text("Round \(currentRoundIndex + 1) of \(rounds.count)")
                    .font(.headline)

                Spacer()

                Text("\(matchedPairIDs.count) / \(round.pairCount)")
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
        if matchedPairIDs.contains(tile.pairID) {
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
            !matchedPairIDs.contains(tile.pairID)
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

        guard let selectedTile = currentRound?.tiles.first(
            where: { $0.id == selectedTileID }
        ) else {
            self.selectedTileID = tile.id
            return
        }

        self.selectedTileID = nil

        if selectedTile.pairID == tile.pairID {
            feedback = .correct(pairID: tile.pairID)
        } else {
            shakeTrigger += 1
            feedback = .incorrect(
                firstTileID: selectedTile.id,
                secondTileID: tile.id
            )
        }
    }

    private func resolve(
        _ feedback: MatchFeedback,
        in round: MatchingRound
    ) async {
        switch feedback {
        case let .correct(pairID):
            guard await wait(for: Constants.correctFeedbackDelay) else { return }
            guard self.feedback == feedback else { return }

            withOptionalAnimation(
                .easeInOut(duration: Constants.removalAnimationDuration)
            ) {
                matchedPairIDs.insert(pairID)
            }

            if matchedPairIDs == round.pairIDs {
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

            if currentRoundIndex < rounds.count - 1 {
                currentRoundIndex += 1
                matchedPairIDs = []
                selectedTileID = nil
            } else {
                isCompleted = true
            }
        }

        withOptionalAnimation(
            .easeInOut(duration: Constants.roundTransitionDuration),
            changes: changes
        )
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
}
