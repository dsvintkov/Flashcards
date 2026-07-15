//
//  Tag.swift
//  Flashcards
//

import Foundation
import SwiftData

@Model
final class Tag {
    var id = UUID()
    private(set) var name: String

    /// The value used for identity. Keeping it separate lets the UI preserve
    /// the user's capitalization while the store treats "Swift" and "swift"
    /// as the same tag.
    @Attribute(.unique) private(set) var normalizedName: String

    var cards: [Card] = []


    // MARK: - Init

    init(name: String) {
        self.name = Self.displayName(for: name)
        self.normalizedName = Self.normalizedName(for: name)
    }


    // MARK: - Name Normalization

    static func displayName(for name: String) -> String {
        name
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }

    static func normalizedName(for name: String) -> String {
        displayName(for: name).lowercased()
    }


    // MARK: - Lifecycle

    /// Call after changing a card's relationships. SwiftData updates the
    /// inverse `cards` collection immediately, so unreferenced tags can be
    /// removed in the same transaction as the card change.
    static func deleteOrphans<S: Sequence>(
        among candidates: S,
        from modelContext: ModelContext
    ) where S.Element == Tag {
        var visitedIDs = Set<UUID>()

        for tag in candidates where visitedIDs.insert(tag.id).inserted {
            if tag.cards.isEmpty {
                modelContext.delete(tag)
            }
        }
    }


    // MARK: - Sample Data

    static let sampleData: [Tag] = [
        Tag(name: "Vocabulary"),
        Tag(name: "Verbs"),
        Tag(name: "Difficult")
    ]
}
