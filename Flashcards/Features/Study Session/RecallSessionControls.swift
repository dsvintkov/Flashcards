//
//  RecallSessionControls.swift
//  Flashcards
//
//  Created by Denis Svintkov on 29.07.2026.
//

import SwiftUI

struct RecallSessionControls: View {
    let canUndo: Bool
    let onUndo: () -> Void
    
    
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

            Button {

            } label: {
                Image(systemName: "keyboard")
                    .font(.title)
            }

            Button {

            } label: {
                Image(systemName: "microphone")
                    .font(.title)
            }

            Spacer()

            Button {

            } label: {
                Image(systemName: "plus")
                    .font(.title2)
            }

        }
        .foregroundStyle(.primary)
    }
}





#Preview {
    RecallSessionControls(
        canUndo: true,
        onUndo: {}
    )
}
