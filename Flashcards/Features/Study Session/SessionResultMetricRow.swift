//
//  SessionResultMetricRow.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import SwiftUI

enum SessionResultMetricTone {
    case positive
    case warning
    case negative
    case neutral

    var color: Color {
        switch self {
        case .positive:
            .green

        case .warning:
            .orange

        case .negative:
            .red

        case .neutral:
            .secondary
        }
    }
    
}



struct SessionResultMetricRow: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let vPadding: CGFloat = 8
        static let hPadding: CGFloat = 10
        static let cornerRadius: CGFloat = 8
        
        static let backgroundOpacity: Double = 0.2
    }
    
    
    // MARK: - Properties
    let metric: SessionResultMetric
    
    
    // MARK: - Body
    var body: some View {
        HStack {
            Text(metric.title)
            
            Spacer()
            
            Text(metric.count, format: .number)
        }
        .fontWeight(.semibold)
        .frame(maxWidth: .infinity)
        .padding(.vertical, Constants.vPadding)
        .padding(.horizontal, Constants.hPadding)
        .background {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(
                    metric.tone.color.opacity(
                        Constants.backgroundOpacity
                    )
                )
        }
    }
    
}





#Preview {
    SessionResultMetricRow(
        metric: SessionResultMetric(
            kind: .successful,
            title: "Success",
            count: 8,
            tone: .positive
        )
    )
}
