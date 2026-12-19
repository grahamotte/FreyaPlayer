import SwiftUI
import XCTest
@testable import FreyaPlayerCore

final class PlatformLayoutTests: XCTestCase {
    func testCompactWhenEitherSizeClassIsCompact() {
        XCTAssertTrue(PlatformLayout(horizontalSizeClass: .compact, verticalSizeClass: .regular).isCompact)
        XCTAssertTrue(PlatformLayout(horizontalSizeClass: .regular, verticalSizeClass: .compact).isCompact)
        XCTAssertTrue(PlatformLayout(horizontalSizeClass: .compact, verticalSizeClass: .compact).isCompact)
    }

    func testRegularWhenNeitherSizeClassIsCompact() {
        XCTAssertFalse(PlatformLayout(horizontalSizeClass: .regular, verticalSizeClass: .regular).isCompact)
        XCTAssertFalse(PlatformLayout(horizontalSizeClass: nil, verticalSizeClass: nil).isCompact)
        XCTAssertFalse(PlatformLayout(horizontalSizeClass: .regular, verticalSizeClass: nil).isCompact)
    }

    func testPresets() {
        XCTAssertTrue(PlatformLayout.compact.isCompact)
        XCTAssertFalse(PlatformLayout.regular.isCompact)
        XCTAssertEqual(PlatformLayout(isCompact: true), .compact)
    }
}
