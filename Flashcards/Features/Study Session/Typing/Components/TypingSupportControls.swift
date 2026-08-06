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
    let canRevealAnswer: Bool
    let onListen: () -> Void
    let onRevealFirstLetter: () -> Void
    let onRevealAnswer: () -> Void


    // MARK: - Body
    var body: some View {
        HStack(spacing: 16) {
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

            supportButton(
                title: "Show answer",
                systemImage: "eye",
                action: onRevealAnswer
            )
            .disabled(!canRevealAnswer)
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
        canRevealAnswer: true,
        onListen: {},
        onRevealFirstLetter: {},
        onRevealAnswer: {}
    )
    .padding()
}
