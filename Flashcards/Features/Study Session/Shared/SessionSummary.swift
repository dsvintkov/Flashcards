//
//  SessionSummary.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import Foundation

struct SessionSummary: Equatable {
    let mode: PracticeMode

    let totalItemCount: Int
    let successfulItemCount: Int
    let unsuccessfulItemCount: Int
    let ungradedItemCount: Int
    

    var evaluatedItemCount: Int {
        successfulItemCount + unsuccessfulItemCount
    }

    var accuracy: Double {
        guard evaluatedItemCount > 0 else { return 0 }

        return Double(successfulItemCount) / Double(evaluatedItemCount)
    }
    
}
