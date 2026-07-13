//
//  Card.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import Foundation
import SwiftData

@Model
final class Card {
    var id = UUID()
    var front: String
    var back: String
    @Attribute(.externalStorage) var imageData: Data?
    var example: String?
    
    var deck: Deck?
    
    
    // MARK: - Init
    
    init(front: String,
         back: String,
         imageData: Data? = nil,
         example: String? = nil,
         deck: Deck? = nil
    ) {
        self.front = front
        self.back = back
        self.imageData = imageData
        self.example = example
        self.deck = deck
    }
    
    
    // MARK: - Sample Data
    
    static let sampleData: [Card] = [
        Card(front: "Surface", back: "Поверхность", example: "The surface of the lake is blue."),
        Card(front: "To leak", back: "Течь", example: "To leak water from a tap."),
        Card(front: "Realm", back: "Сфера, цартство"),
        Card(front: "Ocean", back: "Океан", example: "The Atlantic Ocean is the largest ocean in the world."),
        Card(front: "To pour", back: "Наливать", example: "To pour a drink from a glass."),
        Card(front: "Ridiculous", back: "Нелепый"),
        Card(front: "Noodle", back: "Лапша", example: "A bowl of noodle soup is a popular Chinese meal."),
        Card(front: "To be", back: "Быть"),
        Card(front: "Lever", back: "Рычаг", example: "The lever of a seesaw."),
        Card(front: "To leave", back: "Оставлять", example: "To leave a tip at a restaurant."),
        Card(front: "Shadow", back: "Тень", example: "The shadow of the building is long.")
    ]
    
}
