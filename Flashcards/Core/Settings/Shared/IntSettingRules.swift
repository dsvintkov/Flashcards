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
}
