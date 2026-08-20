//
//  FlashcardView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct FlashcardView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 16
        static let borderWidth: CGFloat = 0.5
    }


    // MARK: - Properties
    let content: FlashcardContent
    let initialSide: FlashcardSide
    let revealsAnswer: Bool

    @Environment(\.colorScheme) private var colorScheme
    @State private var isFlipped: Bool

    private var palette: CardPalette {
        CardPalette(color: content.color, colorScheme: colorScheme)
    }
    
    
    // MARK: - Initialization
    init(
        content: FlashcardContent,
        initialSide: FlashcardSide = .front,
        revealsAnswer: Bool = false
    ) {
        self.content = content
        self.initialSide = initialSide
        self.revealsAnswer = revealsAnswer
        _isFlipped = State(
            initialValue: revealsAnswer
                ? initialSide == .front
                : initialSide == .back
        )
    }
    
    init(
        card: Card,
        initialSide: FlashcardSide = .front,
        revealsAnswer: Bool = false
    ) {
        self.init(
            content: FlashcardContent(card: card),
            initialSide: initialSide,
            revealsAnswer: revealsAnswer
        )
    }


    // MARK: - Body
    var body: some View {
        ZStack {
            AnimatedCardFace(rotation: isFlipped ? 180 : 0, face: .front) {
                CardFrontView(imageData: content.imageData, text: content.front)
            }

            AnimatedCardFace(rotation: isFlipped ? 180 : 0,face: .back) {
                CardBackView(
                    text: content.back,
                    example: content.example,
                    highlightedText: content.front,
                    isInitial: initialSide == .back,
                    secondaryColor: palette.secondaryForeground,
                    dividerColor: palette.divider,
                    highlightColor: palette.highlight
                )
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            }
        }
        .foregroundStyle(palette.foreground)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(palette.background)
        }
        .clipShape(RoundedRectangle(cornerRadius: Constants.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .stroke(palette.divider, lineWidth: Constants.borderWidth)
        }
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.45), value: isFlipped)
        .onTapGesture {
            guard !revealsAnswer else { return }
            isFlipped.toggle()
        }
        .onChange(of: revealsAnswer) {
            guard revealsAnswer else { return }

            isFlipped = initialSide == .front
        }
    }

}



private struct AnimatedCardFace<Content: View>: View, Animatable {
    
    enum Face {
        case front
        case back
    }
    
    // MARK: - Properties
    var rotation: Double
    let face: Face
    let content: Content
    
    var animatableData: Double {
        get { rotation }
        set { rotation = newValue }
    }

    private var isVisible: Bool {
        let normalizedRotation = rotation
            .truncatingRemainder(dividingBy: 360)
        let isFrontFacing = normalizedRotation < 90 || normalizedRotation > 270

        switch face {
        case .front:
            return isFrontFacing
        case .back:
            return !isFrontFacing
        }
    }
    
    
    // MARK: - Init
    init(rotation: Double, face: Face, @ViewBuilder content: () -> Content) {
        self.rotation = rotation
        self.face = face
        self.content = content()
    }
    
    
    // MARK: - Body
    var body: some View {
        content.opacity(isVisible ? 1 : 0)
    }
    
}





#Preview {
    FlashcardView(card: PreviewSampleData.shared.cards.first!)
        .modelContainer(PreviewSampleData.shared.modelContainer)
        .padding(.horizontal, 24)
        .padding(.vertical, 32)
}
