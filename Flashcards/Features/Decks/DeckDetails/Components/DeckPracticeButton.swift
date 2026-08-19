import SwiftUI

struct DeckPracticeButton: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let buttonSize: CGFloat = 54
        static let buttonFontSize: CGFloat = 19
        static let badgeMinSize: CGFloat = 20
        static let badgeOffset: CGFloat = 4
    }
    
    
    // MARK: - Properties
    let readyCardCount: Int
    let action: () -> Void

    private var canStartPractice: Bool {
        readyCardCount > 0
    }

    private var badgeText: String {
        readyCardCount > 99 ? "99+" : "\(readyCardCount)"
    }
    
    
    // MARK: - Body
    var body: some View {
        Button(action: action) {
            Image(systemName: "play.fill")
                .font(
                    .system(
                        size: Constants.buttonFontSize,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)
                .frame(
                    width: Constants.buttonSize,
                    height: Constants.buttonSize
                )
                .background(buttonBackground)
                .overlay(buttonBorder)
                .overlay(alignment: .topTrailing) {
                    if canStartPractice {
                        badge
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(DeckPracticeButtonStyle())
        .disabled(!canStartPractice)
        .opacity(canStartPractice ? 1 : 0.45)
    }
    
    
    // MARK: - UI Components
    private var badge: some View {
        Text(badgeText)
            .font(.caption2.bold().monospacedDigit())
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .frame(minWidth: Constants.badgeMinSize)
            .frame(height: Constants.badgeMinSize)
            .background(.orange, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(.background, lineWidth: 2)
            }
            .offset(
                x: Constants.badgeOffset,
                y: -Constants.badgeOffset
            )
    }
    
    private var buttonBackground: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        .accentColor,
                        .accentColor.opacity(0.72)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(
                color: Color.accentColor.opacity(0.35),
                radius: 12,
                y: 7
            )
    }

    private var buttonBorder: some View {
        Circle()
            .stroke(
                LinearGradient(
                    colors: [
                        .white.opacity(0.7),
                        .white.opacity(0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
    }
    
}



private struct DeckPracticeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .brightness(configuration.isPressed ? -0.08 : 0)
            .animation(
                .spring(response: 0.24, dampingFraction: 0.62),
                value: configuration.isPressed
            )
    }
}





#Preview {
    HStack(spacing: 16) {
        DeckPracticeButton(readyCardCount: 8, action: {})
        DeckPracticeButton(readyCardCount: 0, action: {})
        DeckPracticeButton(readyCardCount: 120, action: {})
    }
    .padding()
}
