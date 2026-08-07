//
//  SessionAccuracyChart.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import SwiftUI

struct SessionAccuracyChart: View {

    // MARK: - Private Types
    private struct Segment: Identifiable {
        let id: SessionResultMetric.Kind
        let start: Double
        let end: Double
        let color: Color
    }


    // MARK: - Private Constants
    private enum Constants {
        static let lineWidth: CGFloat = 18
        static let trackOpacity = 0.12
        static let startAngle = -90.0
    }


    // MARK: - Properties
    let summary: SessionSummary

    private var segments: [Segment] {
        let metrics = summary.accuracyMetrics
        let totalCount = metrics.reduce(0) { result, metric in
            result + max(0, metric.count)
        }

        guard totalCount > 0 else { return [] }

        var start = 0.0

        return metrics.compactMap { metric in
            guard metric.count > 0 else { return nil }

            let fraction = Double(metric.count) / Double(totalCount)
            let end = start + fraction
            let segment = Segment(
                id: metric.kind,
                start: start,
                end: end,
                color: metric.tone.color
            )

            start = end
            return segment
        }
    }


    // MARK: - Body
    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    Color.secondary.opacity(Constants.trackOpacity),
                    lineWidth: Constants.lineWidth
                )

            ForEach(segments) { segment in
                Circle()
                    .trim(from: segment.start, to: segment.end)
                    .stroke(
                        segment.color,
                        style: StrokeStyle(
                            lineWidth: Constants.lineWidth,
                            lineCap: .butt
                        )
                    )
                    .rotationEffect(.degrees(Constants.startAngle))
            }

            Text(
                summary.accuracy,
                format: .percent.precision(.fractionLength(0))
            )
            .font(.title.bold())
            .monospacedDigit()
        }
        .aspectRatio(1, contentMode: .fit)
    }
}





#Preview {
    SessionAccuracyChart(
        summary: SessionSummary(
            mode: .recall,
            totalItemCount: 14,
            successfulItemCount: 11,
            unsuccessfulItemCount: 2,
            ungradedItemCount: 1,
            accuracyItemCount: 13
        )
    )
    .frame(width: 180, height: 180)
    .padding()
}
