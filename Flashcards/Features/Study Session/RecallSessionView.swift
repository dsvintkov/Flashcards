//
//  RecallSessionView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import SwiftUI
import SwiftData

struct RecallSessionView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let swipeThreshold: CGFloat = 120
        static let cardExitOffset: CGFloat = 700
    }


    // MARK: - Properties
    let cards: [Card]

    @Environment(AppSettingsStore.self) private var settings
    @Environment(\.modelContext) private var modelContext

    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var isTransitioning = false
    @State private var isSessionCompleted = false

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        guard !isSessionCompleted else { return 1 }

        return Double(currentIndex + 1) / Double(cards.count)
    }


    // MARK: - Body
    var body: some View {
        Group {
            if cards.isEmpty {
                ContentUnavailableView(
                    "No cards to study",
                    systemImage: "rectangle.stack"
                )
            } else if isSessionCompleted {
                ContentUnavailableView(
                    "Session completed",
                    systemImage: "checkmark.circle"
                )
            } else {
                studyContent
            }
        }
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


    private var studyContent: some View {
        VStack(spacing: 32) {
            Spacer()

            FlashcardView(card: cards[currentIndex])
                .id(cards[currentIndex].id)
                .offset(dragOffset)
                .rotationEffect(.degrees(Double(dragOffset.width / 24)))    // поворачивает карту при свайпе
                .gesture(cardDragGesture)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: dragOffset)
                .allowsHitTesting(!isTransitioning)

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
        guard !isTransitioning else { return }

        let horizontalDistance = value.translation.width
        let verticalDistance = value.translation.height

        if verticalDistance > Constants.swipeThreshold && abs(verticalDistance) > abs(horizontalDistance) {
            applyReview(.retire)
            moveToNextCard(exitOffset: CGSize(width: 0, height: Constants.cardExitOffset))
        } else if horizontalDistance > Constants.swipeThreshold {
            applyReview(.good)
            moveToNextCard(exitOffset: CGSize(width: Constants.cardExitOffset, height: 0))
        } else if horizontalDistance < -Constants.swipeThreshold {
            applyReview(.again)
            moveToNextCard(exitOffset: CGSize(width: -Constants.cardExitOffset, height: 0))
        } else {
            dragOffset = .zero
        }
    }

    private func applyReview(_ result: ReviewResult) {
        let scheduler = ReviewScheduler(
            configuration: ReviewSchedulerConfiguration(
                repeatMasteredCards: settings.repeatLearned
            )
        )

        scheduler.apply(
            result,
            to: cards[currentIndex].progress,
            settings: settings.repetition
        )

        do {
            try modelContext.save()
        } catch {
            assertionFailure("Failed to save card progress: \(error)")
        }
    }

    private func moveToNextCard(exitOffset: CGSize) {
        isTransitioning = true
        dragOffset = exitOffset

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if currentIndex < cards.count - 1 {
                currentIndex += 1
            } else {
                isSessionCompleted = true
            }

            dragOffset = .zero
            isTransitioning = false
        }
    }
}





#Preview {
    RecallSessionView(cards: PreviewSampleData.shared.cards)
        .environment(AppSettingsStore())
        .modelContainer(PreviewSampleData.shared.modelContainer)
}
