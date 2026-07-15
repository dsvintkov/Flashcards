import SwiftUI
import UIKit

struct StoredImage: View {
    let imageData: Data?
    var fallback: Image? = nil

    var body: some View {
        Group {
            if let imageData, let image = UIImage(data: imageData) {
                Image(uiImage: image)
                    .resizable()
            } else if let fallback {
                fallback
                    .resizable()
            }
        }
    }
}
