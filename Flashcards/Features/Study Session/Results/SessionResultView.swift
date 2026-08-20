//
//  SessionResultView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import SwiftUI

struct SessionResultView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let imageSize: CGFloat = 150
        static let chartSize: CGFloat = 110
        static let buttonHeight: CGFloat = 35

        static let titleVerticalPadding: CGFloat = 52
        static let contentSpacing: CGFloat = 24
        static let metricRowSpacing: CGFloat = 12
    }
    
    
    // MARK: - Properties
    let summary: SessionSummary

    let onUndo: (() -> Void)?
    let onStartNewSession: (() -> Void)?
    let repeatSessionTitle: LocalizedStringKey
    let onRepeatSession: (() -> Void)?
    
    
    // MARK: - Initialization
    init(
        summary: SessionSummary,
        onUndo: (() -> Void)? = nil,
        onStartNewSession: (() -> Void)? = nil,
        repeatSessionTitle: LocalizedStringKey = "Repeat This Session",
        onRepeatSession: (() -> Void)? = nil
    ) {
        self.summary = summary
        self.onUndo = onUndo
        self.onStartNewSession = onStartNewSession
        self.repeatSessionTitle = repeatSessionTitle
        self.onRepeatSession = onRepeatSession
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.contentSpacing) {
            completionHeader
            resultsOverview
            undoAction

            Spacer()

            sessionActions
        }
    }


    // MARK: - UI Components
    private var completionHeader: some View {
        VStack {
            Image(systemName: "checkmark.seal.fill")
                .resizable()
                .foregroundStyle(.green)
                .frame(
                    width: Constants.imageSize,
                    height: Constants.imageSize
                )

            Text("Session completed!")
                .font(.title.bold())
        }
        .padding(.vertical, Constants.titleVerticalPadding)
    }

    private var resultsOverview: some View {
        HStack(spacing: Constants.contentSpacing) {
            SessionAccuracyChart(summary: summary)
                .frame(
                    width: Constants.chartSize,
                    height: Constants.chartSize
                )

            VStack(spacing: Constants.metricRowSpacing) {
                ForEach(summary.resultMetrics) { metric in
                    SessionResultMetricRow(metric: metric)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Constants.contentSpacing)
    }

    @ViewBuilder
    private var undoAction: some View {
        if let onUndo {
            Button(action: onUndo) {
                Label(
                    "Undo last review",
                    systemImage: "arrowshape.turn.up.backward"
                )
            }
        }
    }

    @ViewBuilder
    private var sessionActions: some View {
        if onStartNewSession != nil || onRepeatSession != nil {
            VStack(spacing: Constants.metricRowSpacing) {
                Group {
                    if let onStartNewSession {
                        Button(action: onStartNewSession) {
                            Label(
                                "Start New Session",
                                systemImage: "play.fill"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(height: Constants.buttonHeight)
                    }

                    if let onRepeatSession {
                        VStack(spacing: 6) {
                            Button(action: onRepeatSession) {
                                Label(
                                    repeatSessionTitle,
                                    systemImage: "arrow.clockwise"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .foregroundStyle(.primary)
                            .frame(height: Constants.buttonHeight)

                            Label(
                                "Practice only. Repeating won’t change the status or progress of cards already reviewed.",
                                systemImage: "info.circle"
                            )
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        }
                    }
                }
                .font(.title3.bold())
            }
            .padding(.horizontal, Constants.contentSpacing)
        }
    }

}





#Preview {
    let summary = SessionSummary(
        mode: .recall,
        totalItemCount: 23,
        successfulItemCount: 17,
        unsuccessfulItemCount: 4,
        ungradedItemCount: 2,
        accuracyItemCount: 21
    )
    
    SessionResultView(
        summary: summary,
        onUndo: {},
        onStartNewSession: {},
        onRepeatSession: {}
    )
}
