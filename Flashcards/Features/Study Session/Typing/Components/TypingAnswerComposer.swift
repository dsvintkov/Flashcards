//
//  TypingAnswerComposer.swift
//  Flashcards
//
//  Created by Codex on 05.08.2026.
//

import SwiftUI

struct TypingAnswerComposer: View {

    // MARK: - Private Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 18
        static let buttonCornerRadius: CGFloat = 13
        static let buttonSize: CGFloat = 48
        static let fieldHeight: CGFloat = 62
    }


    // MARK: - Properties
    @Binding var answer: String

    let evaluation: TextAnswerEvaluation?
    let isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    let onAdvance: () -> Void

    private var canSubmit: Bool {
        evaluation == nil &&
        !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canPerformPrimaryAction: Bool {
        evaluation != nil || canSubmit
    }

    private var borderColor: Color {
        guard let evaluation else { return .accentColor }

        return evaluation.isCorrect ? .green : .red
    }

    private var actionSystemImage: String {
        evaluation == nil ? "arrow.up" : "arrow.right"
    }


    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your answer")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("Type the answer…", text: $answer)
                    .font(.body)
                    .textFieldStyle(.plain)
                    .focused(isFocused)
                    .disabled(evaluation != nil)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit(submitIfPossible)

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
            }
            .padding(.leading, 16)
            .padding(.trailing, 7)
            .frame(height: Constants.fieldHeight)
            .background(
                .background,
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
        if evaluation == nil {
            submitIfPossible()
        } else {
            onAdvance()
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
            evaluation: nil,
            isFocused: $isFocused,
            onSubmit: {},
            onAdvance: {}
        )
        .padding()
    }
}



#Preview {
    TypingAnswerComposerPreview()
}
