//
//  Deck.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import Foundation
import SwiftData

@Model
final class Deck {
    var id = UUID()
    var title: String
    @Attribute(.externalStorage) var imageData: Data?
    var isFavorite = false
    var createdAt: Date
    var updatedAt: Date
    
    var category: Category
    
    @Relationship(deleteRule: .cascade, inverse: \Card.deck)
    var cards: [Card] = []
    
    
    // MARK: - Initialization
    init(
        title: String,
        imageData: Data? = nil,
        category: Category
    ) {
        self.title = title
        self.imageData = imageData
        self.category = category
        self.createdAt = Date()
        self.updatedAt = Date()
    }


    // MARK: - Lifecycle
    func delete(from modelContext: ModelContext) throws {
        let parentCategory = category
        let isLastDeckInCategory = parentCategory.decks.count == 1
            && parentCategory.decks.first?.id == id
        let affectedTags = cards.flatMap(\.tags)

        for card in cards {
            card.tags.removeAll()
        }

        Tag.deleteOrphans(among: affectedTags, from: modelContext)

        if isLastDeckInCategory {
            modelContext.delete(parentCategory)
        } else {
            modelContext.delete(self)
        }

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    
    // MARK: - Sample Data
    static let sampleData: [Deck] = [
        Deck(title: "Phrasal Verbs", category: Category.sampleData[0]),
        Deck(title: "Irregular Verbs", category: Category.sampleData[0]),
        Deck(title: "Animals", category: Category.sampleData[0]),
        
        Deck(title: "Food", category: Category.sampleData[1]),
        
        Deck(title: "Russian literature (1800-1900)", category: Category.sampleData[2]),
        Deck(title: "Ancient Greek mythology", category: Category.sampleData[2]),
        
        Deck(title: "World War II", category: Category.sampleData[3]),
        Deck(title: "Chinese history", category: Category.sampleData[3]),
        Deck(title: "World history (2000-2020)", category: Category.sampleData[3]),
        
        Deck(title: "Music", category: Category.sampleData[4]),
        Deck(title: "Movies", category: Category.sampleData[4]),
        Deck(title: "Video Games", category: Category.sampleData[4])
    ]
}
