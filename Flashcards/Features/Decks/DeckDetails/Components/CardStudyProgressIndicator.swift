//
//  CardStudyProgressIndicator.swift
//  Flashcards
//
//  Created by Denis Svintkov on 17.08.2026.
//

import SwiftUI

struct CardStudyProgressIndicator: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let spacing: CGFloat = 4
        static let barWidth: CGFloat = 5
        static let barHeight: CGFloat = 40
        static let trackOpacity = 0.12
    }
    
    
    // MARK: - Properties
    let progress: CardProgress
    let stageCount: Int
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.spacing) {
            Text(stageLabel)
                .font(.caption2.bold().monospacedDigit())
                .foregroundStyle(tint)
                .frame(minWidth: 16)

            GeometryReader { proxy in
                ZStack(alignment: .bottom) {
                    Capsule()
                        .fill(Color.primary.opacity(Constants.trackOpacity))

                    Capsule()
                        .fill(tint)
                        .frame(height: proxy.size.height * completedFraction)
                }
            }
            .frame(width: Constants.barWidth, height: Constants.barHeight)
        }
        .animation(.smooth(duration: 0.25), value: completedFraction)
    }


    // MARK: - Presentation
    private var normalizedStageCount: Int {
        max(1, stageCount)
    }

    private var completedIntervalCount: Int {
        min(
            max(0, progress.completedIntervalCount),
            normalizedStageCount
        )
    }

    private var currentIntervalNumber: Int {
        switch progress.status {
        case .new:
            0
        case .inProgress:
            min(completedIntervalCount + 1, normalizedStageCount)
        case .mastered:
            normalizedStageCount
        case .retired:
            max(1, completedIntervalCount)
        }
    }

    private var stageLabel: String {
        if case .retired = progress.status {
            "–"
        } else {
            "\(currentIntervalNumber)"
        }
    }

    private var completedFraction: CGFloat {
        if case .retired = progress.status {
            return 0
        }

        return CGFloat(completedIntervalCount) / CGFloat(normalizedStageCount)
    }

    private var tint: Color {
        switch progress.status {
        case .new:
            .gray
        case .inProgress where progress.isAwaitingRetry:
            .orange
        case .inProgress:
            .accentColor
        case .mastered:
            .green
        case .retired:
            .gray.opacity(0.6)
        }
    }

}





#Preview {
    let card = PreviewSampleData.shared.cards.first!
    
    CardStudyProgressIndicator(progress: card.progress, stageCount: 7)
}
