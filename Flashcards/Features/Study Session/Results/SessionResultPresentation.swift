//
//  SessionResultPresentation.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import SwiftUI

struct SessionResultMetric: Identifiable {

    enum Kind: Hashable {
        case successful
        case unsuccessful
        case ungraded
    }

    let kind: Kind
    let title: LocalizedStringKey
    let count: Int
    let tone: SessionResultMetricTone

    var id: Kind { kind }
}



private struct SessionResultMetricConfiguration {
    let successfulTitle: LocalizedStringKey
    let unsuccessfulTitle: LocalizedStringKey
    let ungradedTitle: LocalizedStringKey
    let unsuccessfulTone: SessionResultMetricTone
    let ungradedTone: SessionResultMetricTone
    let includesUngradedInAccuracy: Bool
    let showsUngradedMetric: Bool
}



private extension PracticeMode {

    var resultMetricConfiguration: SessionResultMetricConfiguration {
        switch self {
        case .recall:
            SessionResultMetricConfiguration(
                successfulTitle: "Got It",
                unsuccessfulTitle: "Review Again",
                ungradedTitle: "Stopped Reviewing",
                unsuccessfulTone: .warning,
                ungradedTone: .neutral,
                includesUngradedInAccuracy: false,
                showsUngradedMetric: true
            )

        case .typing:
            SessionResultMetricConfiguration(
                successfulTitle: "Correct",
                unsuccessfulTitle: "Incorrect",
                ungradedTitle: "Revealed",
                unsuccessfulTone: .negative,
                ungradedTone: .warning,
                includesUngradedInAccuracy: true,
                showsUngradedMetric: true
            )

        case .multipleChoice:
            SessionResultMetricConfiguration(
                successfulTitle: "Correct",
                unsuccessfulTitle: "Incorrect",
                ungradedTitle: "Revealed",
                unsuccessfulTone: .negative,
                ungradedTone: .warning,
                includesUngradedInAccuracy: true,
                showsUngradedMetric: true
            )

        case .matching:
            SessionResultMetricConfiguration(
                successfulTitle: "Correct",
                unsuccessfulTitle: "Missed",
                ungradedTitle: "Skipped",
                unsuccessfulTone: .negative,
                ungradedTone: .neutral,
                includesUngradedInAccuracy: false,
                showsUngradedMetric: false
            )
        }
    }
    
}



extension SessionSummary {

    var resultMetrics: [SessionResultMetric] {
        let configuration = mode.resultMetricConfiguration

        var metrics = [
            SessionResultMetric(
                kind: .successful,
                title: configuration.successfulTitle,
                count: successfulItemCount,
                tone: .positive
            ),
            SessionResultMetric(
                kind: .unsuccessful,
                title: configuration.unsuccessfulTitle,
                count: unsuccessfulItemCount,
                tone: configuration.unsuccessfulTone
            )
        ]

        if configuration.showsUngradedMetric {
            metrics.append(
                SessionResultMetric(
                    kind: .ungraded,
                    title: configuration.ungradedTitle,
                    count: ungradedItemCount,
                    tone: configuration.ungradedTone
                )
            )
        }

        return metrics
    }

    var accuracyMetrics: [SessionResultMetric] {
        let configuration = mode.resultMetricConfiguration

        return resultMetrics.filter { metric in
            metric.kind != .ungraded || configuration.includesUngradedInAccuracy
        }
    }
    
}
