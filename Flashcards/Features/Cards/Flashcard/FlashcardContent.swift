//
//  FlashcardContent.swift
//  Flashcards
//
//  Created by Denis Svintkov on 16.07.2026.
//

import Foundation

struct FlashcardContent {
    let front: String
    let back: String
    let example: String?
    let imageData: Data?
    let color: CardColor?
}



extension FlashcardContent {
    
    init(card: Card) {
        front = card.front
        back = card.back
        example = card.example
        imageData = card.imageData
        color = card.color
    }
    
}
