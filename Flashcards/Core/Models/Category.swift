//
//  Category.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import Foundation
import SwiftData

@Model
final class Category {
    var id = UUID()
    @Attribute(.unique) var name: String
    
    @Relationship(deleteRule: .cascade, inverse: \Deck.category)
    var decks = [Deck]()
    
    
    //MARK: - Init
    
    init(name: String, decks: [Deck] = []) {
        self.name = name
        self.decks = decks
    }
    
    
    // MARK: - Sample Data
    
    static let sampleData: [Category] = [
        Category(name: "English"),
        Category(name: "Spanish"),
        Category(name: "Literature"),
        Category(name: "History"),
        Category(name: "Art")
    ]
}
