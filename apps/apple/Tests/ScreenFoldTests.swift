import CoreGraphics
import XCTest
@testable import FreyaPlayerCore

final class ScreenFoldTests: XCTestCase {
    private let size = CGSize(width: 951, height: 669)

    func testTallDivisionThroughTheMiddleIsVertical() {
        let division = CGRect(x: 465, y: 0, width: 20, height: 669)
        XCTAssertEqual(ScreenFold(division: division, in: size), .vertical(division))
    }

    func testWideDivisionThroughTheMiddleIsHorizontal() {
        let tall = CGSize(width: 669, height: 951)
        let division = CGRect(x: 0, y: 465, width: 669, height: 20)
        XCTAssertEqual(ScreenFold(division: division, in: tall), .horizontal(division))
    }

    func testNoDivisionHasNoFold() {
        XCTAssertNil(ScreenFold(division: nil, in: size))
        XCTAssertNil(ScreenFold(division: .null, in: size))
        XCTAssertNil(ScreenFold(division: CGRect(x: 465, y: 0, width: 20, height: 669), in: .zero))
    }

    func testDivisionNearAnEdgeIsIgnored() {
        XCTAssertNil(ScreenFold(division: CGRect(x: 100, y: 0, width: 20, height: 669), in: size))
        XCTAssertNil(ScreenFold(division: CGRect(x: 850, y: 0, width: 20, height: 669), in: size))
        XCTAssertNil(ScreenFold(division: CGRect(x: 0, y: 40, width: 951, height: 20), in: size))
    }

    func testDivisionAtAQuarterCounts() {
        let division = CGRect(x: 237.75, y: 0, width: 20, height: 669)
        XCTAssertEqual(ScreenFold(division: division, in: size), .vertical(division))
    }
}
