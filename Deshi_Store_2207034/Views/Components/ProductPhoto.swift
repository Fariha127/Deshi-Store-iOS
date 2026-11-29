import SwiftUI

enum PhotoCache {
    static let cache = NSCache<NSString, UIImage>()

    static func image(key: String, base64: String) -> UIImage? {
        if let hit = cache.object(forKey: key as NSString) { return hit }
        guard let data = Data(base64Encoded: base64), let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key as NSString)
        return image
    }
}

/// Square product picture: the photo chosen from the device (stored in Firestore),
/// else the image link, else a placeholder.
struct ProductPhoto: View {
    let product: Product

    var body: some View {
        if let image = deviceImage {
            Theme.greenSoft
                .aspectRatio(1, contentMode: .fit)
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipped()
        } else {
            ProductImageView(urlString: product.imageURL)
        }
    }

    private var deviceImage: UIImage? {
        guard !product.imageData.isEmpty else { return nil }
        return PhotoCache.image(key: "\(product.id)-\(product.imageData.count)", base64: product.imageData)
    }
}
