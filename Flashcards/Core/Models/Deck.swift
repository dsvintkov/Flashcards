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
    
    var category: Category?
    
    @Relationship(deleteRule: .cascade, inverse: \Card.deck)
    var cards: [Card] = []
    
    
    // MARK: - Init
    
    init(
        title: String,
        imageData: Data? = nil,
        category: Category? = nil
    ) {
        self.title = title
        self.imageData = imageData
        self.category = category
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    
    // MARK: - Sample Data
    
    static let sampleData: [Deck] = [
        Deck(title: "Phrasal Verbs"),
        Deck(title: "Irregular Verbs"),
        Deck(title: "Animals"),
        
        Deck(title: "Food"),
        
        Deck(title: "Russian literature (1800-1900)"),
        Deck(title: "Ancient Greek mythology"),
        
        Deck(title: "World War II"),
        Deck(title: "Chinese history"),
        Deck(title: "World history (2000-2020)"),
        
        Deck(title: "Music"),
        Deck(title: "Movies"),
        Deck(title: "Video Games")
    ]
}
