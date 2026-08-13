//
//  CardStudyOverviewView.swift
//  Flashcards
//
//  Created by Codex on 13.08.2026.
//

import SwiftUI

struct CardStudyOverviewView: View {

    private struct Metric: Identifiable {
        let title: LocalizedStringKey
        let count: Int
        let systemImage: String
        let color: Color

        var id: String { systemImage }
    }


    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 22
        static let iconSize: CGFloat = 34
        static let iconCornerRadius: CGFloat = 11
        static let contentSpacing: CGFloat = 6
        static let verticalPadding: CGFloat = 16
        static let dividerHeight: CGFloat = 72
    }


    // MARK: - Properties
    let readyCount: Int
    let learningCount: Int
    let masteredCount: Int

    private var metrics: [Metric] {
        [
            Metric(
                title: "Ready now",
                count: readyCount,
                systemImage: "play.fill",
                color: .accentColor
            ),
            Metric(
                title: "Learning",
                count: learningCount,
                systemImage: "clock.fill",
                color: .orange
            ),
            Metric(
                title: "Mastered",
                count: masteredCount,
                systemImage: "checkmark",
                color: .green
            )
        ]
    }


    // MARK: - Body
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(metrics.enumerated()), id: \.element.id) { index, metric in
                metricView(metric)

                if index < metrics.count - 1 {
                    Divider()
                        .frame(height: Constants.dividerHeight)
                }
            }
        }
        .padding(.vertical, Constants.verticalPadding)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
        )
    }


    // MARK: - UI Components
    private func metricView(_ metric: Metric) -> some View {
        VStack(spacing: Constants.contentSpacing) {
            Image(systemName: metric.systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(metric.color)
                .frame(
                    width: Constants.iconSize,
                    height: Constants.iconSize
                )
                .background(
                    metric.color.opacity(0.12),
                    in: RoundedRectangle(
                        cornerRadius: Constants.iconCornerRadius
                    )
                )

            Text(metric.count, format: .number)
                .font(.title3.weight(.semibold))
                .monospacedDigit()

            Text(metric.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

}





#Preview {
    CardStudyOverviewView(
        readyCount: 12,
        learningCount: 36,
        masteredCount: 142
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
