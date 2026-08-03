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
        static let metricRowSpacing: CGFloat = 12
    }
    
    
    // MARK: - Properties
    let summary: SessionSummary
    
    var onUndo: (() -> Void)?
    
    
    // MARK: - Initialization
    init(summary: SessionSummary, onUndo: (() -> Void)? = nil) {
        self.summary = summary
        self.onUndo = onUndo
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack {
            Image(systemName: "checkmark.seal.fill")
                .resizable()
                .foregroundStyle(.green)
                .frame(width: Constants.imageSize, height: Constants.imageSize)
            
            Text("Session completed!")
                .font(.title.bold())
            
            VStack(spacing: Constants.metricRowSpacing) {
                ForEach(summary.resultMetrics) { metric in
                    SessionResultMetricRow(metric: metric)
                }
            }
            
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
        mode: .matching,
        totalItemCount: 23,
        successfulItemCount: 17,
        unsuccessfulItemCount: 4,
        ungradedItemCount: 2
    )
    
    SessionResultView(summary: summary) {}
}
