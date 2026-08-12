//
//  MatchingSessionView.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import SwiftUI

struct MatchingSessionView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalPadding: CGFloat = 18
        static let gridSpacing: CGFloat = 12
    }


    // MARK: - Properties
    @State private var rounds: [MatchingRound]
    @State private var currentRoundIndex = 0
    @State private var selectedTileID: UUID?
    @State private var incorrectTileIDs: Set<UUID> = []
    @State private var matchedPairIDs: Set<UUID> = []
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
                                onSelect: { select(tile) }
                            )
                        }
                    }

                    if matchedPairIDs == round.pairIDs {
                        Button(action: showNextRound) {
                            Label(
                                currentRoundIndex < rounds.count - 1
                                    ? "Next Round"
                                    : "Finish Preview",
                                systemImage: "arrow.right"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.vertical, 24)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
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
            return .matched
        }

        if incorrectTileIDs.contains(tile.id) {
            return .incorrect
        }

        if selectedTileID == tile.id {
            return .selected
        }

        return .neutral
    }
    

    // MARK: - Actions
    private func select(_ tile: MatchingTile) {
        guard !matchedPairIDs.contains(tile.pairID) else {
            return
        }

        if !incorrectTileIDs.isEmpty {
            incorrectTileIDs = []
            selectedTileID = tile.id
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

        if selectedTile.pairID == tile.pairID {
            matchedPairIDs.insert(tile.pairID)
            self.selectedTileID = nil
        } else {
            incorrectTileIDs = [selectedTile.id, tile.id]
            self.selectedTileID = nil
        }
    }

    private func showNextRound() {
        if currentRoundIndex < rounds.count - 1 {
            currentRoundIndex += 1
            matchedPairIDs = []
            selectedTileID = nil
            incorrectTileIDs = []
        } else {
            isCompleted = true
        }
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
