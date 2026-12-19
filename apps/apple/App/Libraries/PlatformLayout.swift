import SwiftUI

struct PlatformLayout: Equatable {
    let isCompact: Bool

    static let regular = PlatformLayout(isCompact: false)
    static let compact = PlatformLayout(isCompact: true)

    init(isCompact: Bool) {
        self.isCompact = isCompact
    }

    init(horizontalSizeClass: UserInterfaceSizeClass?, verticalSizeClass: UserInterfaceSizeClass?) {
        isCompact = horizontalSizeClass == .compact || verticalSizeClass == .compact
    }
}
