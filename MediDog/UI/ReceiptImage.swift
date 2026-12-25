//
//  ReceiptImage.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI
import UIKit

/// The photo of a receipt. It covers the space that it gets and keeps its proportions, so clip it
/// when it must not be larger. Empty while the photo is being decoded.
struct ReceiptImage: View {
    let photo: Data
    /// In points. Decides how many of the photo's pixels are read.
    let width: CGFloat

    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.clear
            }
        }
        .task(id: photo) {
            image = await UIImage.decoded(photo, width: width * displayScale)
        }
    }
}

extension UIImage {
    /// Reads a photo before it is shown, so that the main actor does not have to.
    ///
    /// - Parameter width: In pixels. The photo never gets larger than it is. `nil` for its full size.
    @concurrent static func decoded(_ photo: Data, width: CGFloat? = nil) async -> UIImage? {
        guard let image = UIImage(data: photo) else { return nil }
        guard let width, width < image.size.width else {
            return await image.byPreparingForDisplay()
        }
        let scale = width / image.size.width
        return await image.byPreparingThumbnail(
            ofSize: CGSize(
                width: (image.size.width * scale).rounded(.up),
                height: (image.size.height * scale).rounded(.up)
            )
        )
    }
}

#if DEBUG
    extension Data {
        /// A drawn receipt, for previews.
        @MainActor static let exampleReceipt: Data = {
            let size = CGSize(width: 900, height: 1200)
            return UIGraphicsImageRenderer(size: size).jpegData(withCompressionQuality: 0.7) {
                UIColor.gray.setFill()
                $0.fill(CGRect(origin: .zero, size: size))
                UIColor.white.setFill()
                $0.fill(CGRect(x: 150, y: 100, width: 600, height: 1000))
                UIColor.darkGray.setFill()
                for row in 0..<10 {
                    let y = 200 + 80 * CGFloat(row)
                    let width: CGFloat = row.isMultiple(of: 3) ? 280 : 200
                    $0.fill(CGRect(x: 220, y: y, width: width, height: 16))
                    $0.fill(CGRect(x: 580, y: y, width: 100, height: 16))
                }
            }
        }()
    }
#endif
