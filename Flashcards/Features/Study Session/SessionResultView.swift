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
        static let contentSpacing: CGFloat = 24
        static let metricRowSpacing: CGFloat = 12
    }
    
    
    // MARK: - Properties
    let summary: SessionSummary

    let onUndo: (() -> Void)?
    
    
    // MARK: - Initialization
    init(summary: SessionSummary, onUndo: (() -> Void)? = nil) {
        self.summary = summary
        self.onUndo = onUndo
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: Constants.contentSpacing) {
            Image(systemName: "checkmark.seal.fill")
                .resizable()
                .foregroundStyle(.green)
                .frame(width: Constants.imageSize, height: Constants.imageSize)
            
            Text("Session completed!")
                .font(.title.bold())
            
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
            
            if let onUndo {
                Button(action: onUndo) {
                    Label(
                        "Undo last review",
                        systemImage: "arrowshape.turn.up.backward"
                    )
                }
            }
        }
    }
    
}





#Preview {
    let summary = SessionSummary(
        mode: .recall,
        totalItemCount: 23,
        successfulItemCount: 17,
        unsuccessfulItemCount: 4,
        ungradedItemCount: 2
    )
    
    SessionResultView(summary: summary) {}
}
