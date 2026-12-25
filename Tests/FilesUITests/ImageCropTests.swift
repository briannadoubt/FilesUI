#if os(macOS)
import AppKit
import XCTest
@testable import FilesUI

final class ImageCropTests: XCTestCase {
    func testLandscapeCropPreservesCenterWithoutStretching() throws {
        try assertCenterCrop(vertical: false)
    }

    func testPortraitCropPreservesCenterWithoutStretching() throws {
        try assertCenterCrop(vertical: true)
    }

    private func assertCenterCrop(vertical: Bool) throws {
        let size = vertical ? NSSize(width: 40, height: 120) : NSSize(width: 120, height: 40)
        let source = NSImage(size: size, flipped: false) { _ in
            for (index, color) in [NSColor.red, .green, .blue].enumerated() {
                color.setFill()
                let rect = NSRect(x: vertical ? 0 : index * 40,
                                  y: vertical ? index * 40 : 0,
                                  width: 40,
                                  height: 40)
                NSBezierPath(rect: rect).fill()
            }
            return true
        }
        for side: CGFloat in [40, 20] {
            let target = NSSize(width: side, height: side)
            let cropped = try XCTUnwrap(source.crop(toSize: target))
            XCTAssertEqual(cropped.size, target)
            let bitmap = try XCTUnwrap(NSBitmapImageRep(data: XCTUnwrap(cropped.tiffRepresentation)))
            for fraction in [1, 3] {
                let x = vertical ? bitmap.pixelsWide / 2 : fraction * bitmap.pixelsWide / 4
                let y = vertical ? fraction * bitmap.pixelsHigh / 4 : bitmap.pixelsHigh / 2
                let color = try XCTUnwrap(bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB))
                XCTAssertGreaterThan(color.greenComponent, 0.8)
                XCTAssertLessThan(color.redComponent, 0.2)
                XCTAssertLessThan(color.blueComponent, 0.2)
            }
        }
    }
}
#endif
