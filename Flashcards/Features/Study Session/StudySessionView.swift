//
//  StudySessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI

struct StudySessionView: View {
    
    let cards: [Card]
    
    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    
    var progress: Double {
        Double(currentIndex + 1) / Double(cards.count)
    }
    
    private let swipeThreshold: CGFloat = 120
    private let cardExitOffset: CGFloat = 700
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            FlashcardView(card: cards[currentIndex])
                .id(cards[currentIndex].id)
                .background(Color.yellow.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.black, lineWidth: 0.2)
                }
                .offset(dragOffset)
                .rotationEffect(.degrees(Double(dragOffset.width / 24)))    // поворачивает карту при свайпе
                .gesture(cardDragGesture)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: dragOffset)
            
            HStack {
                Button {
                    
                } label: {
                    Image(systemName: "gear")
                        .font(.title2)
                }
                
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
        .padding(.horizontal, 24)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .frame(width: 180)
            }
        }
        
    }
    
    
    // MARK: - Gestures
    
    private var cardDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                handleSwipe(value)
            }
    }
    
    private func handleSwipe(_ value: DragGesture.Value) {
        let horizontalDistance = value.translation.width
        let verticalDistance = value.translation.height
        
        if verticalDistance > swipeThreshold && abs(verticalDistance) > abs(horizontalDistance) {
            // TODO: Mark card as fully learned.
            moveToNextCard(exitOffset: CGSize(width: 0, height: cardExitOffset))
        } else if horizontalDistance > swipeThreshold {
            // TODO: Mark card as passed.
            moveToNextCard(exitOffset: CGSize(width: cardExitOffset, height: 0))
        } else if horizontalDistance < -swipeThreshold {
            // TODO: Mark card as not passed.
            moveToNextCard(exitOffset: CGSize(width: -cardExitOffset, height: 0))
        } else {
            dragOffset = .zero
        }
    }
    
    private func moveToNextCard(exitOffset: CGSize) {
        guard currentIndex < cards.count - 1 else {
            // TODO: Продумать логику по завершению прохода по карточкам
            dragOffset = .zero
            return
        }
        
        dragOffset = exitOffset
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            currentIndex += 1
            dragOffset = .zero
        }
    }
}





#Preview {
    let cards: [Card] = [
        Card(front: "Front #1", back: "Back #1", imagePath: "question"),
        Card(front: "Front #2", back: "Back #2"),
        Card(front: "Front #3", back: "Back #3"),
        Card(front: "Front #4", back: "Back #4", imagePath: "question"),
        Card(front: "Front #5", back: "Back #5")
    ]
    
    StudySessionView(cards: cards)
}
