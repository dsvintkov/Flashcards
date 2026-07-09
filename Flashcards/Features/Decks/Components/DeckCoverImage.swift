import SwiftUI
import UIKit

struct DeckCoverImage: View {
    let imageData: Data?

    var body: some View {
        Group {
            if let imageData, let image = UIImage(data: imageData) {
                Image(uiImage: image)
                    .resizable()
            } else {
                Image(AppAssets.Images.fallbackDeckCover)
                    .resizable()
            }
        }
    }
}
