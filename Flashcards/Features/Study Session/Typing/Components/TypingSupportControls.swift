//
//  TypingSupportControls.swift
//  Flashcards
//
//  Created by Codex on 05.08.2026.
//

import SwiftUI

struct TypingSupportControls: View {

    // MARK: - Properties
    let canRevealFirstLetter: Bool
    let onListen: () -> Void
    let onRevealFirstLetter: () -> Void


    // MARK: - Body
    var body: some View {
        HStack(spacing: 28) {
            supportButton(
                title: "Listen",
                systemImage: "speaker.wave.2",
                action: onListen
            )

            supportButton(
                title: "First letter",
                systemImage: "lightbulb",
                action: onRevealFirstLetter
            )
            .disabled(!canRevealFirstLetter)
        }
    }


    // MARK: - UI Components
    private func supportButton(
        title: LocalizedStringKey,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
    }
}





#Preview {
    TypingSupportControls(
        canRevealFirstLetter: true,
        onListen: {},
        onRevealFirstLetter: {}
    )
    .padding()
}
