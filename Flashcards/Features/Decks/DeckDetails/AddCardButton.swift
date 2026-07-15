//
//  AddCardButton.swift
//  Flashcards
//
//  Created by Denis Svintkov on 10.07.2026.
//


import SwiftUI

struct AddCardButton: View {
    
    // MARK: - Private constants
    private enum Constants {
        static let buttonSize: CGFloat = 54
        static let buttonFontSize: CGFloat = 21
    }
    
    
    // MARK: - Public API
    let action: () -> Void
    
    
    // MARK: - Body
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: Constants.buttonFontSize, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: Constants.buttonSize, height: Constants.buttonSize)
                .background(buttonBackground)
                .overlay(buttonBorder)
                .contentShape(Circle())
        }
        .buttonStyle(AddCardButtonStyle())
        .accessibilityLabel("Add card")
        .accessibilityHint("Adds a new card to this deck")
    }
    
    
    // MARK: - Private Methods
    
    private var buttonBackground: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        .accentColor,
                        .accentColor.opacity(0.72)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(
                color: Color.accentColor.opacity(0.35),
                radius: 12,
                y: 7
            )
    }

    private var buttonBorder: some View {
        Circle()
            .stroke(
                LinearGradient(
                    colors: [
                        .white.opacity(0.7),
                        .white.opacity(0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
    }
}



// MARK: - Button Style

private struct AddCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .brightness(configuration.isPressed ? -0.08 : 0)
            .animation(
                .spring(response: 0.24, dampingFraction: 0.62),
                value: configuration.isPressed
            )
    }
}





#Preview {
    AddCardButton{}
}
