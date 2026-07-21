//
//  StudyDirectionPicker.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import SwiftUI

struct StudyDirectionPicker: View {
    @Binding var selection: StudyDirection
    
    
    var body: some View {
        Picker("Direction", selection: $selection) {
            ForEach(StudyDirection.allCases) { direction in
                Text(direction.rawValue)
                    .tag(direction)
            }
        }
    }
    
}
