//
//  Card.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import Foundation


final class Card {
    let id = UUID()
    var front: String
    var back: String
    var imagePath: String?
    var example: String?
    
    
    // MARK: - Init
    
    init(front: String, back: String, imagePath: String? = nil, example: String? = nil) {
        self.front = front
        self.back = back
        self.imagePath = imagePath
        self.example = example
    }
    
}
