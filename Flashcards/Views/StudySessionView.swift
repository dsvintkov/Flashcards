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
    
    var progress: Double {
        Double(currentIndex + 1) / Double(cards.count)
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            FlashcardView(card: cards[currentIndex])
                .background(Color.yellow.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.black, lineWidth: 0.2)
                }
            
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
        .border(Color.blue, width: 1)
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
