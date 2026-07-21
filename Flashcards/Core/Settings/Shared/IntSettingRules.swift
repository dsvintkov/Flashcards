//
//  IntSettingRules.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct IntSettingRules: Sendable {
    let range: ClosedRange<Int>
    let step: Int
    let defaultValue: Int

    var values: [Int] {
        Array(
            stride(
                from: range.lowerBound,
                through: range.upperBound,
                by: step
            )
        )
    }

    func clamp(_ value: Int) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
