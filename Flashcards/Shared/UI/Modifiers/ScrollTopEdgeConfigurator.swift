//
//  ScrollTopEdgeConfigurator.swift
//  Flashcards
//
//  Created by Codex on 14.08.2026.
//

import Foundation
import SwiftUI
import UIKit

struct ScrollTopEdgeConfigurator: UIViewRepresentable {
    func makeUIView(context: Context) -> ConfigurationView {
        let view = ConfigurationView()
        view.isUserInteractionEnabled = false

        return view
    }

    func updateUIView(
        _ uiView: ConfigurationView,
        context: Context
    ) {
        uiView.configure()
    }

    static func dismantleUIView(
        _ uiView: ConfigurationView,
        coordinator: ()
    ) {
        uiView.stopConfiguring()
    }
}



extension View {

    func enclosingScrollTopEdgePinned() -> some View {
        background {
            ScrollTopEdgeConfigurator()
                .frame(width: 0, height: 0)
        }
    }

}



extension ScrollTopEdgeConfigurator {

    final class ConfigurationView: UIView {
        private weak var configuredScrollView: UIScrollView?
        private var originalBounceValue: Bool?
        private var contentOffsetObservation: NSKeyValueObservation?

        override func didMoveToSuperview() {
            super.didMoveToSuperview()
            applyConfigurationIfPossible()
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            applyConfigurationIfPossible()
        }

        func configure() {
            applyConfigurationIfPossible()
        }

        func stopConfiguring() {
            contentOffsetObservation?.invalidate()
            contentOffsetObservation = nil

            if let originalBounceValue {
                configuredScrollView?.bounces = originalBounceValue
            }

            configuredScrollView = nil
            originalBounceValue = nil
        }

        private func applyConfigurationIfPossible() {
            guard let scrollView = enclosingScrollView else { return }

            if configuredScrollView !== scrollView {
                stopConfiguring()
                configuredScrollView = scrollView
                originalBounceValue = scrollView.bounces
                scrollView.bounces = true

                contentOffsetObservation = scrollView.observe(
                    \.contentOffset,
                    options: [.new]
                ) { scrollView, _ in
                    Self.pinTopEdge(of: scrollView)
                }
            }

            Self.pinTopEdge(of: scrollView)
        }

        private static func pinTopEdge(of scrollView: UIScrollView) {
            let minimumOffset = -scrollView.adjustedContentInset.top

            guard scrollView.contentOffset.y < minimumOffset else { return }

            scrollView.contentOffset.y = minimumOffset
        }
    }

}



private extension UIView {

    var enclosingScrollView: UIScrollView? {
        var currentView = superview

        while let view = currentView {
            if let scrollView = view as? UIScrollView {
                return scrollView
            }

            currentView = view.superview
        }

        return nil
    }

}
