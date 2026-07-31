//
//  RecallSessionControls.swift
//  Flashcards
//
//  Created by Denis Svintkov on 29.07.2026.
//

import SwiftUI

struct RecallSessionControls: View {
    let canUndo: Bool
    let canEnterAnswer: Bool
    let onUndo: () -> Void
    let onKeyboard: () -> Void
    
    
    // MARK: - Body
    var body: some View {
        HStack {
            Button(action: onUndo) {
                Image(systemName: "arrowshape.turn.up.backward")
                    .font(.title2)
            }
            .disabled(!canUndo)
            .foregroundStyle(canUndo ? .primary : .secondary)

            Spacer()

            Button(action: onKeyboard) {
                Image(systemName: "keyboard")
                    .font(.title)
            }
            .disabled(!canEnterAnswer)
            .foregroundStyle(canEnterAnswer ? .primary : .secondary)

            Spacer()

            Button {

            } label: {
                Image(systemName: "microphone")
                    .font(.title)
            }
        }
        .foregroundStyle(.primary)
    }
}





#Preview {
    RecallSessionControls(
        canUndo: true,
        canEnterAnswer: true,
        onUndo: {},
        onKeyboard: {}
    )
}
