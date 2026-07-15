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
    
    var colorRGB: Int?
    
    var deck: Deck?

    @Relationship(deleteRule: .nullify, inverse: \Tag.cards)
    var tags: [Tag] = []
    
    
    var color: CardColor? {
        get { colorRGB.flatMap(CardColor.init(rawValue:)) }
        set { colorRGB = newValue?.rawValue }
    }
    
    
    // MARK: - Init
    
    init(front: String,
         back: String,
         imageData: Data? = nil,
         example: String? = nil,
         color: CardColor? = nil,
         deck: Deck? = nil,
         tags: [Tag] = []
    ) {
        self.front = front
        self.back = back
        self.imageData = imageData
        self.example = example
        self.colorRGB = color?.rawValue
        self.deck = deck
        self.tags = tags
    }
    
    
    // MARK: - Sample Data
    
    static let sampleData: [Card] = [
        Card(front: "Surface", back: "Поверхность", example: "The surface of the lake is blue.", color: .blue),
        Card(front: "To leak", back: "Течь", example: "To leak water from a tap.", color: .red),
        Card(front: "Realm", back: "Сфера, цартство", color: .yellow),
        Card(front: "Ocean", back: "Океан", example: "The Atlantic Ocean is the largest ocean in the world.", color: .blue),
        Card(front: "To pour", back: "Наливать", example: "To pour a drink from a glass."),
        Card(front: "Ridiculous", back: "Нелепый", color: .orange),
        Card(front: "Noodle", back: "Лапша", example: "A bowl of noodle soup is a popular Chinese meal.", color: .blue),
        Card(front: "To be", back: "Быть"),
        Card(front: "Lever", back: "Рычаг", example: "The lever of a seesaw.", color: .green),
        Card(front: "To leave", back: "Оставлять", example: "To leave a tip at a restaurant.", color: .red),
        Card(front: "Shadow", back: "Тень", example: "The shadow of the building is long.", color: .yellow)
    ]
    
}



enum CardColor: Int, CaseIterable, Identifiable {
    case red    = 0xF6C1C1
    case orange = 0xF8D0AD
    case yellow = 0xF6E7A7
    case green  = 0xC7E6C3
    case blue   = 0xBDDFF2

    var id: Int { rawValue }
}
