//
//  MatchingRound.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import Foundation

struct MatchingTile: Identifiable {
    enum Side {
        case front
        case back
    }

    let id = UUID()
    let pairID: UUID
    let text: String
    let side: Side
}



struct MatchingRound: Identifiable {
    let id = UUID()
    let pairIDs: Set<UUID>
    let tiles: [MatchingTile]

    var pairCount: Int {
        pairIDs.count
    }
}



enum MatchingRoundFactory {

    static func makeRounds(
        from cards: [PracticeSessionCard],
        pairsPerRound: Int
    ) -> [MatchingRound] {
        let roundSize = max(1, pairsPerRound)

        return cards.shuffled().chunked(into: roundSize).map { cards in
            let tiles = cards.flatMap { sessionCard in
                [
                    MatchingTile(
                        pairID: sessionCard.id,
                        text: sessionCard.card.front,
                        side: .front
                    ),
                    MatchingTile(
                        pairID: sessionCard.id,
                        text: sessionCard.card.back,
                        side: .back
                    )
                ]
            }

            return MatchingRound(
                pairIDs: Set(cards.map(\.id)),
                tiles: tiles.shuffled()
            )
        }
    }

}



private extension Array {

    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map { startIndex in
            let endIndex = Swift.min(startIndex + size, count)

            return Array(self[startIndex..<endIndex])
        }
    }

}
