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

    let onSubmit: () -> Void

    private var canSubmit: Bool {
        !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit(submitIfPossible)

                Button(action: submitIfPossible) {
                    Image(systemName: "arrow.up")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(
                            width: Constants.buttonSize,
                            height: Constants.buttonSize
                        )
                        .background(
                            canSubmit ? Color.accentColor : Color.secondary,
                            in: RoundedRectangle(cornerRadius: Constants.buttonCornerRadius)
                        )
                }
                .disabled(!canSubmit)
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
                    .strokeBorder(.tint, lineWidth: 2)
            }
        }
    }


    // MARK: - Actions
    private func submitIfPossible() {
        guard canSubmit else { return }

        onSubmit()
    }
}





#Preview {
    @Previewable @State var answer = ""

    TypingAnswerComposer(answer: $answer, onSubmit: {})
        .padding()
}
