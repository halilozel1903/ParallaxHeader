import CoreGraphics
import Testing
@testable import ParallaxHeader

/// Compares two values to a tolerance, so the tests don't depend on floating point rounding.
func isClose(_ lhs: CGFloat, _ rhs: CGFloat, tolerance: CGFloat = 0.0001) -> Bool {
    abs(lhs - rhs) <= tolerance
}

@Suite("ParallaxGeometry")
struct ParallaxGeometryTests {
    /// 320 points tall, collapsing to 100 (a 56 pt status bar plus a 44 pt bar): 220 points to
    /// collapse.
    let geometry = ParallaxGeometry(height: 320, collapsedHeight: 100, parallaxFactor: 0.5)

    @Test("At rest nothing moves")
    func rest() {
        #expect(geometry.progress(forOffset: 0) == 0)
        #expect(geometry.stretch(forOffset: 0) == 0)
        #expect(geometry.frameHeight(forOffset: 0) == 320)
        #expect(geometry.frameOffset(forOffset: 0) == 0)
        #expect(geometry.contentOffset(forOffset: 0) == 0)
        #expect(geometry.visibleHeight(forOffset: 0) == 320)
        #expect(geometry.collapseDistance == 220)
    }

    @Test("Overscroll stretches the header and keeps its top at the top of the screen")
    func stretch() {
        #expect(geometry.stretch(forOffset: 80) == 80)
        #expect(geometry.frameHeight(forOffset: 80) == 400)
        #expect(geometry.frameOffset(forOffset: 80) == -80)
        #expect(geometry.frameMinY(forOffset: 80) == 0)
        #expect(geometry.visibleHeight(forOffset: 80) == 400)
        #expect(geometry.progress(forOffset: 80) == 0)
        #expect(geometry.contentOffset(forOffset: 80) == 0)
    }

    @Test("Without stretching, overscroll moves the header down with the content")
    func noStretch() {
        let rigid = ParallaxGeometry(height: 320, collapsedHeight: 100, stretches: false)
        #expect(rigid.stretch(forOffset: 80) == 0)
        #expect(rigid.frameHeight(forOffset: 80) == 320)
        #expect(rigid.frameOffset(forOffset: 80) == 0)
        #expect(rigid.frameMinY(forOffset: 80) == 80)
    }

    @Test("Scrolling moves the content at the parallax factor", arguments: [
        (CGFloat(0), CGFloat(0)), (40, 20), (110, 55), (220, 110),
    ])
    func parallax(distance: CGFloat, expected: CGFloat) {
        #expect(isClose(geometry.contentOffset(forOffset: -distance), expected))
        #expect(geometry.frameOffset(forOffset: -distance) == 0)
    }

    @Test("Progress grows linearly over the collapse distance and stops at 1", arguments: [
        (CGFloat(0), CGFloat(0)), (55, 0.25), (110, 0.5), (220, 1), (500, 1),
    ])
    func progress(distance: CGFloat, expected: CGFloat) {
        #expect(isClose(geometry.progress(forOffset: -distance), expected))
    }

    @Test("Once collapsed the frame pins at the collapsed height")
    func pinned() {
        for distance in [CGFloat(220), 300, 900] {
            #expect(isClose(geometry.frameMinY(forOffset: -distance), -220))
            #expect(isClose(geometry.visibleHeight(forOffset: -distance), 100))
            // The parallax stops with the frame.
            #expect(isClose(geometry.contentOffset(forOffset: -distance), 110))
        }
        #expect(isClose(geometry.frameOffset(forOffset: -300), 80))
    }

    @Test("The parallax never opens a gap at the top of the visible header")
    func noGap() {
        for distance in stride(from: CGFloat(0), through: 600, by: 25) {
            let top = geometry.frameMinY(forOffset: -distance) + geometry.contentOffset(forOffset: -distance)
            #expect(top <= 0)
        }
    }

    @Test("Without pinning the header scrolls away")
    func unpinned() {
        let scrolling = ParallaxGeometry(height: 320, collapsedHeight: 100, parallaxFactor: 0.5, pinsHeader: false)
        #expect(scrolling.frameOffset(forOffset: -300) == 0)
        #expect(scrolling.visibleHeight(forOffset: -300) == 20)
        #expect(scrolling.visibleHeight(forOffset: -400) == 0)
        #expect(isClose(scrolling.contentOffset(forOffset: -300), 150))
        #expect(isClose(scrolling.contentOffset(forOffset: -500), 160))
    }

    @Test("Inputs are clamped")
    func clamping() {
        let odd = ParallaxGeometry(height: 200, collapsedHeight: 400, parallaxFactor: 3)
        #expect(odd.collapsedHeight == 200)
        #expect(odd.parallaxFactor == 1)
        #expect(odd.collapseDistance == 0)
        #expect(odd.progress(forOffset: 0) == 0)
        #expect(odd.progress(forOffset: -1) == 1)

        let negative = ParallaxGeometry(height: -10, collapsedHeight: -5, parallaxFactor: -1)
        #expect(negative.height == 1)
        #expect(negative.collapsedHeight == 0)
        #expect(negative.parallaxFactor == 0)
    }

    @Test("Ramp", arguments: [
        (CGFloat(-1), CGFloat(0)), (0, 0), (0.5, 0.5), (1, 1), (2, 1),
    ])
    func ramp(value: CGFloat, expected: CGFloat) {
        #expect(isClose(ParallaxGeometry.ramp(value, from: 0, to: 1), expected))
    }

    @Test("An empty ramp is a step")
    func stepRamp() {
        #expect(ParallaxGeometry.ramp(0.49, from: 0.5, to: 0.5) == 0)
        #expect(ParallaxGeometry.ramp(0.5, from: 0.5, to: 0.5) == 1)
    }
}
