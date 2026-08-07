//
//  TypingAnswerComposer.swift
//  Flashcards
//
//  Created by Codex on 05.08.2026.
//

import SwiftUI

struct TypingAnswerComposer: View {

    private struct AttentionAnimationValues {
        var horizontalOffset: CGFloat = 0
    }

    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 18
        static let buttonCornerRadius: CGFloat = 13
        static let buttonSize: CGFloat = 48
        static let fieldHeight: CGFloat = 62
        static let attentionIntervalNanoseconds: UInt64 = 4_000_000_000
    }


    // MARK: - Properties
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding var answer: String

    @State private var shakeTrigger = 0

    let outcome: TypingAttemptOutcome?
    let canAdvance: Bool
    let isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    let onRetry: () -> Void
    let onAdvance: () -> Void

    private var canSubmit: Bool {
        outcome == nil &&
        !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canPerformPrimaryAction: Bool {
        outcome == nil ? canSubmit : canAdvance
    }

    private var borderColor: Color {
        switch outcome {
        case .correct(_):
            .green

        case .incorrect(_):
            .red

        case .revealed(_):
            .orange

        case nil:
            .accentColor
        }
    }

    private var fieldBackgroundColor: Color {
        switch outcome {
        case .revealed(_):
            .orange.opacity(0.12)

        default:
            Color(.systemBackground)
        }
    }

    private var fieldTitle: LocalizedStringKey {
        switch outcome {
        case .revealed(_):
            "Correct answer"

        default:
            "Your answer"
        }
    }

    private var actionSystemImage: String {
        outcome == nil ? "arrow.up" : "arrow.right"
    }


    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fieldTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("Type the answer…", text: $answer)
                    .font(.body)
                    .textFieldStyle(.plain)
                    .focused(isFocused)
                    .disabled(outcome != nil)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit(submitIfPossible)

                if case .incorrect = outcome {
                    Button(action: onRetry) {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.headline.bold())
                            .foregroundStyle(Color.accentColor)
                            .frame(
                                width: Constants.buttonSize,
                                height: Constants.buttonSize
                            )
                            .background(
                                Color.accentColor.opacity(0.12),
                                in: RoundedRectangle(
                                    cornerRadius: Constants.buttonCornerRadius
                                )
                            )
                    }
                }

                Button(action: performPrimaryAction) {
                    Image(systemName: actionSystemImage)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(
                            width: Constants.buttonSize,
                            height: Constants.buttonSize
                        )
                        .background(
                            canPerformPrimaryAction
                                ? Color.accentColor
                                : Color.secondary,
                            in: RoundedRectangle(cornerRadius: Constants.buttonCornerRadius)
                        )
                }
                .disabled(!canPerformPrimaryAction)
                .keyframeAnimator(
                    initialValue: AttentionAnimationValues(),
                    trigger: shakeTrigger
                ) { content, values in
                    content.offset(x: values.horizontalOffset)
                } keyframes: { _ in
                    KeyframeTrack(\.horizontalOffset) {
                        LinearKeyframe(-5, duration: 0.06)
                        LinearKeyframe(5, duration: 0.08)
                        LinearKeyframe(-3, duration: 0.07)
                        LinearKeyframe(3, duration: 0.07)
                        LinearKeyframe(0, duration: 0.06)
                    }
                }
                .task(id: outcome) {
                    await runAttentionAnimation()
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 7)
            .frame(height: Constants.fieldHeight)
            .background(
                fieldBackgroundColor,
                in: RoundedRectangle(cornerRadius: Constants.cornerRadius)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Constants.cornerRadius)
                    .strokeBorder(borderColor, lineWidth: 2)
            }
        }
    }


    // MARK: - Actions
    private func submitIfPossible() {
        guard canSubmit else { return }

        onSubmit()
    }

    private func performPrimaryAction() {
        if outcome == nil {
            submitIfPossible()
        } else if canAdvance {
            onAdvance()
        }
    }

    @MainActor
    private func runAttentionAnimation() async {
        guard outcome != nil, canAdvance, !reduceMotion else { return }

        while !Task.isCancelled {
            do {
                try await Task.sleep(
                    nanoseconds: Constants.attentionIntervalNanoseconds
                )
            } catch {
                return
            }

            guard outcome != nil, canAdvance, !reduceMotion else { return }

            shakeTrigger += 1
        }
    }
}





// MARK: - Preview

private struct TypingAnswerComposerPreview: View {
    @State private var answer = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TypingAnswerComposer(
            answer: $answer,
            outcome: nil,
            canAdvance: true,
            isFocused: $isFocused,
            onSubmit: {},
            onRetry: {},
            onAdvance: {}
        )
        .padding()
    }
}



#Preview {
    TypingAnswerComposerPreview()
}
