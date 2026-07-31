//
//  RecallSwipeActionOverlay.swift
//  Flashcards
//
//  Created by Denis Svintkov on 30.07.2026.
//

import SwiftUI

struct RecallSwipeActionOverlay: View {

    // MARK: - Private Constants
    private enum Constants {
        static let horizontalInset: CGFloat = 20
        static let topInset: CGFloat = 24
        static let cornerRadius: CGFloat = 8
        static let borderWidth: CGFloat = 3
        static let labelAngle = 12.0
    }


    // MARK: - Properties
    let horizontalSwipeProgress: Double
    let downwardSwipeProgress: Double


    // MARK: - Initialization
    init(
        horizontalSwipeProgress: CGFloat,
        downwardSwipeProgress: CGFloat
    ) {
        self.horizontalSwipeProgress = min(
            max(Double(horizontalSwipeProgress), -1),
            1
        )
        self.downwardSwipeProgress = min(
            max(Double(downwardSwipeProgress), 0),
            1
        )
    }


    // MARK: - Body
    var body: some View {
        ZStack {
            actionLabel(
                RecallSwipeAction.gotIt.title,
                color: .green
            )
            .rotationEffect(.degrees(-Constants.labelAngle))
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .topLeading
            )
            .padding(.leading, Constants.horizontalInset)
            .padding(.top, Constants.topInset)
            .opacity(max(0, horizontalSwipeProgress))

            actionLabel(
                RecallSwipeAction.reviewAgain.title,
                color: .orange
            )
            .rotationEffect(.degrees(Constants.labelAngle))
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .topTrailing
            )
            .padding(.trailing, Constants.horizontalInset)
            .padding(.top, Constants.topInset)
            .opacity(max(0, -horizontalSwipeProgress))

            actionLabel(
                RecallSwipeAction.stopReviewing.title,
                color: .secondary
            )
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .top
            )
            .padding(.top, Constants.topInset)
            .opacity(downwardSwipeProgress)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }


    // MARK: - UI Components
    private func actionLabel(_ title: LocalizedStringKey, color: Color) -> some View {
        Text(title)
            .font(.headline.weight(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .overlay {
                RoundedRectangle(cornerRadius: Constants.cornerRadius)
                    .strokeBorder(
                        color,
                        lineWidth: Constants.borderWidth
                    )
            }
    }
    
}





#Preview {
    RoundedRectangle(cornerRadius: 16)
        .fill(.background)
        .frame(width: 340, height: 500)
        .overlay {
            RecallSwipeActionOverlay(
                horizontalSwipeProgress: 0.75,
                downwardSwipeProgress: 0
            )
        }
        .padding()
}
