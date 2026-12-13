import UIKit
import ImageIO

enum Photos {
    private static let cache = NSCache<NSString, UIImage>()

    static func url(_ name: String) -> URL { Shared.photoDir.appendingPathComponent(name) }

    static func image(_ name: String?, maxPixel: CGFloat = 500) -> UIImage? {
        guard let name else { return nil }
        let key = "\(name)@\(Int(maxPixel))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let src = CGImageSourceCreateWithURL(url(name) as CFURL, nil) else { return nil }
        let img = thumbnail(src, maxPixel: maxPixel)
        if let img { cache.setObject(img, forKey: key) }
        return img
    }

    /// Stores a picked photo (downscaled) in the shared container and returns its file name.
    static func save(_ data: Data) -> String? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil),
              let img = thumbnail(src, maxPixel: 900),
              let jpg = img.jpegData(compressionQuality: 0.85) else { return nil }
        let name = UUID().uuidString + ".jpg"
        do { try jpg.write(to: url(name), options: .atomic) } catch { return nil }
        return name
    }

    static func delete(_ name: String) {
        try? FileManager.default.removeItem(at: url(name))
    }

    private static func thumbnail(_ src: CGImageSource, maxPixel: CGFloat) -> UIImage? {
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        return UIImage(cgImage: cg)
    }
}
