//
//  CardColorPicker.swift
//  Flashcards
//
//  Created by Denis Svintkov on 14.07.2026.
//

import SwiftUI

struct CardColorPicker: View {
    
    //MARK: - Private Constants
    private enum Constants {
        static let circleSize: CGFloat = 32
        static let buttonSize: CGFloat = 42
        
        static let spacing: CGFloat = 4
    }
    
    
    // MARK: - Properties
    @Binding var selection: CardColor?
    
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: Constants.spacing) {
            ForEach(CardColor.allCases) { color in
                colorButton(for: color)
            }
            
            colorButton(for: nil)
        }
    }
    
    
    // MARK: - UI Elements

    private func colorButton(for color: CardColor?) -> some View {
        let isSelected = selection == color

        return Button {
            selection = color
        } label: {
            ZStack {
                Circle()
                    .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 3)
                    .frame(width: Constants.buttonSize, height: Constants.buttonSize)

                if let color {
                    Circle()
                        .fill(color.swiftUIColor)
                        .frame(width: Constants.circleSize, height: Constants.circleSize)
                        .overlay {
                            Circle()
                                .stroke(.primary.opacity(0.1))
                        }
                } else {
                    noColorCircle
                }
            }
            .frame(width: Constants.buttonSize, height: Constants.buttonSize)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private var noColorCircle: some View {
        ZStack {
            Circle()
                .fill(.secondary.opacity(0.12))

            Circle()
                .stroke(.secondary.opacity(0.5))

            Rectangle()
                .fill(.secondary)
                .frame(width: 2, height: 24)
                .rotationEffect(.degrees(45))
        }
        .frame(width: Constants.circleSize, height: Constants.circleSize)
        .clipShape(Circle())
    }
    
}





#Preview {
    @Previewable @State var color: CardColor?
    
    CardColorPicker(selection: $color)
}
