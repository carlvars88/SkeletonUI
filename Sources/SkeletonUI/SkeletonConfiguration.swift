#if canImport(SwiftUI)
import SwiftUI

/// Configuration for the visual and behavioral aspects of a skeleton loader.
public struct SkeletonConfiguration: Sendable {
    /// The primary color of the skeleton placeholder.
    public let baseColor: Color
    /// The color of the moving shimmer highlight.
    public let highlightColor: Color
    /// The duration of one full shimmer cycle in seconds.
    public let speed: Double
    
    public let shape: SkeletonShape
    
    /// Creates a custom skeleton configuration.
    public init(
        baseColor: Color = .gray.opacity(0.3),
        highlightColor: Color = .gray.opacity(0.1),
        speed: Double = 1.5,
        shape: SkeletonShape = .rectangle(cornerRadius: 8)
    ) {
        self.baseColor = baseColor
        self.highlightColor = highlightColor
        self.speed = speed
        self.shape = shape
    }
    
    
    /// The standard ErsanQ skeleton style.
    public static let `default` = SkeletonConfiguration()
}
#endif
