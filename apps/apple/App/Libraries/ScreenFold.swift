import CoreGraphics

enum ScreenFold: Equatable {
    case vertical(CGRect)
    case horizontal(CGRect)

    init?(division: CGRect?, in size: CGSize) {
        guard let division, !division.isNull, !division.isInfinite, size.width > 0, size.height > 0 else { return nil }
        if division.height >= division.width {
            guard min(division.minX, size.width - division.maxX) >= size.width / 4 else { return nil }
            self = .vertical(division)
        } else {
            guard min(division.minY, size.height - division.maxY) >= size.height / 4 else { return nil }
            self = .horizontal(division)
        }
    }
}
