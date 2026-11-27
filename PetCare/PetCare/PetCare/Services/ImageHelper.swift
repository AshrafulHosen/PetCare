//
//  ImageHelper.swift
//  Makes a picked photo small so it fits inside a Firestore document
//  (Firestore documents have a 1 MB limit).
//

import UIKit

enum ImageHelper {
    // Default parameter value: maxSize = 300 points.
    static func compressedJPEG(from data: Data, maxSize: CGFloat = 300) -> Data? {
        guard let image = UIImage(data: data) else {
            return nil
        }

        let scale = min(maxSize / image.size.width, maxSize / image.size.height, 1)
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.6)
    }
}
