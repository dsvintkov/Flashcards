import SwiftUI

struct DeckMasteryProgressView: View {
    
    // MARK: - Private Constants
    private enum Constants {
        static let height: CGFloat = 5
        static let trackOpacity = 0.12
    }
    
    
    // MARK: - Properties
    let masteredCardCount: Int
    let totalCardCount: Int
    
    private var completedFraction: CGFloat {
        guard totalCardCount > 0 else { return 0 }

        return CGFloat(normalizedMasteredCardCount)
            / CGFloat(totalCardCount)
    }

    private var normalizedMasteredCardCount: Int {
        min(max(0, masteredCardCount), max(0, totalCardCount))
    }
    
    
    // MARK: - Body
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(Constants.trackOpacity))

                Capsule()
                    .fill(Color.green)
                    .frame(width: proxy.size.width * completedFraction)
            }
        }
        .frame(height: Constants.height)
        .animation(.smooth(duration: 0.3), value: completedFraction)
    }
    
}





#Preview {
    DeckMasteryProgressView(
        masteredCardCount: 4,
        totalCardCount: 10
    )
    .padding()
}
