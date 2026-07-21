//
//  IntegerSettingStepper.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct IntegerSettingStepper: View {
    let title: LocalizedStringKey
    let rules: IntSettingRules
    
    @Binding var value: Int
    
    
    var body: some View {
        Stepper(value: $value, in: rules.range, step: rules.step) {
            LabeledContent(title, value: value.formatted())
        }
    }
    
}
