//
//  CardFrontView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 01.07.2026.
//

import SwiftUI

struct CardFrontView: View {

    // MARK: - Private Constants
    private enum Constants {
        static let imageCornerRadius: CGFloat = 14
        static let imageHorizontalPadding: CGFloat = 16
        static let imageTopPadding: CGFloat = 16
        static let imageMaxHeightFraction: CGFloat = 0.35

        static let imageTextSpacing: CGFloat = 12
        static let textHorizontalPadding: CGFloat = 24
        static let textBottomPadding: CGFloat = 16
        static let minimumTextScaleFactor: CGFloat = 0.6
    }


    // MARK: - Properties
    var imageData: Data?
    let text: String

    @State private var firstLineHeight: CGFloat = 0


    // MARK: - Body
    var body: some View {
        GeometryReader { proxy in
            let textTop = max(
                0,
                proxy.size.height / 2 - firstLineHeight / 2
            )
            let textWidth = max(
                0,
                proxy.size.width - Constants.textHorizontalPadding * 2
            )
            let imageHeight = min(
                proxy.size.height * Constants.imageMaxHeightFraction,
                max(
                    0,
                    textTop - Constants.imageTopPadding - Constants.imageTextSpacing
                )
            )
            let availableTextHeight = max(
                0,
                proxy.size.height - textTop - Constants.textBottomPadding
            )

            ZStack(alignment: .top) {
                frontText
                    .frame(width: textWidth)
                    .frame(
                        height: availableTextHeight,
                        alignment: .top
                    )
                    .clipped()
                    .offset(y: textTop)

                if imageData != nil {
                    StoredImage(imageData: imageData)
                        .scaledToFill()
                        .frame(
                            width: max(
                                0,
                                proxy.size.width - Constants.imageHorizontalPadding * 2
                            ),
                            height: imageHeight
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: Constants.imageCornerRadius
                            )
                        )
                        .position(
                            x: proxy.size.width / 2,
                            y: Constants.imageTopPadding + imageHeight / 2
                        )
                }

                Text("Ag")
                    .font(.title)
                    .fixedSize()
                    .hidden()
                    .onGeometryChange(for: CGFloat.self) { geometry in
                        geometry.size.height
                    } action: { height in
                        firstLineHeight = height
                    }
            }
            .frame(
                width: proxy.size.width,
                height: proxy.size.height,
                alignment: .top
            )
        }
    }


    // MARK: - UI Components
    private var frontText: some View {
        Text(text)
            .font(.title)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(Constants.minimumTextScaleFactor)
    }

}





#Preview("Without image") {
    let card = Card.sampleData[1]

    CardFrontView(imageData: card.imageData, text: card.front)
}
