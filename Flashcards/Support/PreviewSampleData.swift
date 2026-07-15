//
//  PreviewSampleData.swift
//  Flashcards
//
//  Created by Denis Svintkov on 08.07.2026.
//

import Foundation
import SwiftData

@MainActor
final class PreviewSampleData {
    static let shared = PreviewSampleData()
    
    
    let modelContainer: ModelContainer
    
    var context: ModelContext {
        modelContainer.mainContext
    }
    
    var categories: [Category] {
        Category.sampleData
    }
    
    var deck: Deck {
        Deck.sampleData.first!
    }
    
    var cards: [Card] {
        Card.sampleData
    }
    
    
    // MARK: - Init
    
    private init() {
        let schema = Schema([
            Category.self,
            Deck.self,
            Card.self,
            Tag.self,
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            insertSampleData()
            
            try context.save()
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    
    // MARK: - Methods
    
    private func insertSampleData() {
        for category in Category.sampleData {
            context.insert(category)
        }
        
        for deck in Deck.sampleData {
            context.insert(deck)
        }
        
        for card in Card.sampleData {
            context.insert(card)
        }

        for tag in Tag.sampleData {
            context.insert(tag)
        }
        
        Category.sampleData[0].decks = [
            Deck.sampleData[0],
            Deck.sampleData[1],
            Deck.sampleData[2],
        ]
        
        Category.sampleData[1].decks = [
            Deck.sampleData[3],
        ]
        
        Category.sampleData[2].decks = [
            Deck.sampleData[4],
            Deck.sampleData[5],
        ]
        
        Category.sampleData[3].decks = [
            Deck.sampleData[6],
            Deck.sampleData[7],
            Deck.sampleData[8],
        ]
        
        Category.sampleData[4].decks = [
            Deck.sampleData[9],
            Deck.sampleData[10],
            Deck.sampleData[11],
        ]
        
        for card in Card.sampleData {
            Deck.sampleData[0].cards.append(card)
        }


        Card.sampleData[0].tags = [Tag.sampleData[0]]
        Card.sampleData[1].tags = [Tag.sampleData[0], Tag.sampleData[1]]
        Card.sampleData[2].tags = [Tag.sampleData[2]]
    }
}
