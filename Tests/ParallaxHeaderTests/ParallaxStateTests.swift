import CoreGraphics
import Testing
@testable import ParallaxHeader

@Suite("ParallaxHeaderConfiguration and state")
struct ParallaxStateTests {
    let configuration = ParallaxHeaderConfiguration(
        height: 320,
        barHeight: 44,
        collapseEffects: .all,
        maxBlurRadius: 10,
        maxDimOpacity: 0.4,
        minimumFadeOpacity: 0.2,
        titleHandoff: 0.6...1
    )

    @Test("The collapsed height depends on the bar placement")
    func collapsedHeight() {
        #expect(configuration.collapsedHeight(safeAreaTop: 62) == 106)

        var navigation = configuration
        navigation.barPlacement = .navigationBar
        // The safe area already includes the navigation bar.
        #expect(navigation.collapsedHeight(safeAreaTop: 116) == 116)
        // Never shorter than the title row.
        #expect(navigation.collapsedHeight(safeAreaTop: 0) == 44)
        #expect(ParallaxHeaderConfiguration.navigation(height: 400).barPlacement == .navigationBar)
        #expect(ParallaxHeaderConfiguration.navigation(height: 400).height == 400)
    }

    @Test("At rest every effect is off and the large title is visible")
    func rest() {
        let state = configuration.state(offset: 0, safeAreaTop: 56)
        #expect(state.progress == 0)
        #expect(state.blurRadius == 0)
        #expect(state.dimOpacity == 0)
        #expect(state.contentOpacity == 1)
        #expect(state.largeTitleOpacity == 1)
        #expect(state.miniTitleOpacity == 0)
        #expect(state.miniTitleOffset == 8)
        #expect(state.barBackgroundOpacity == 0)
        #expect(!state.isCollapsed)
        #expect(!state.isStretched)
        #expect(state.collapsedHeight == 100)
        #expect(state.visibleHeight == 320)
    }

    @Test("Stretching reports the stretch without collapsing")
    func stretched() {
        let state = configuration.state(offset: 160, safeAreaTop: 56)
        #expect(state.isStretched)
        #expect(state.stretch == 160)
        #expect(isClose(state.stretchProgress, 0.5))
        #expect(state.progress == 0)
        #expect(state.visibleHeight == 480)
        #expect(state.largeTitleOpacity == 1)
    }

    @Test("Effects scale with the progress")
    func halfway() {
        // 220 points to collapse; 110 is halfway.
        let state = configuration.state(offset: -110, safeAreaTop: 56)
        #expect(isClose(state.progress, 0.5))
        #expect(isClose(state.blurRadius, 5))
        #expect(isClose(state.dimOpacity, 0.2))
        #expect(isClose(state.contentOpacity, 0.6))
        // The handoff starts at 0.6.
        #expect(state.largeTitleOpacity == 1)
        #expect(state.miniTitleOpacity == 0)
    }

    @Test("The large title hands off to the mini title", arguments: [
        // progress, large title, mini title
        (CGFloat(0.6), CGFloat(1), CGFloat(0)),
        (0.7, 0.5, 0),
        (0.8, 0, 0),
        (0.9, 0, 0.5),
        (1, 0, 1),
    ])
    func handoff(progress: CGFloat, large: CGFloat, mini: CGFloat) {
        let state = configuration.state(offset: -progress * 220, safeAreaTop: 56)
        #expect(isClose(state.largeTitleOpacity, large))
        #expect(isClose(state.miniTitleOpacity, mini))
        #expect(isClose(state.miniTitleOffset, (1 - mini) * 8))
    }

    @Test("Collapsed: full effects, mini title in place")
    func collapsed() {
        let state = configuration.state(offset: -600, safeAreaTop: 56)
        #expect(state.isCollapsed)
        #expect(state.blurRadius == 10)
        #expect(isClose(state.dimOpacity, 0.4))
        #expect(isClose(state.contentOpacity, 0.2))
        #expect(state.miniTitleOpacity == 1)
        #expect(state.miniTitleOffset == 0)
        #expect(state.barBackgroundOpacity == 1)
        #expect(state.visibleHeight == 100)
    }

    @Test("Effects that are not in the set stay off")
    func effectsOff() {
        var plain = configuration
        plain.collapseEffects = []
        let state = plain.state(offset: -600, safeAreaTop: 56)
        #expect(state.blurRadius == 0)
        #expect(state.dimOpacity == 0)
        #expect(state.contentOpacity == 1)
    }

    @Test("Reduce Motion turns parallax, blur and the title slide off")
    func reduceMotion() {
        let state = configuration.state(offset: -600, safeAreaTop: 56, reduceMotion: true)
        #expect(state.isReduceMotionActive)
        #expect(state.blurRadius == 0)
        #expect(state.miniTitleOffset == 0)
        // Dim and fade are not motion, so they stay.
        #expect(isClose(state.dimOpacity, 0.4))
        #expect(configuration.geometry(safeAreaTop: 56, reduceMotion: true).parallaxFactor == 0)
        #expect(configuration.geometry(safeAreaTop: 56, reduceMotion: false).parallaxFactor == 0.5)
    }

    @Test("Reduce Motion is ignored when the configuration says so")
    func reduceMotionIgnored() {
        var always = configuration
        always.respectsReduceMotion = false
        let state = always.state(offset: -110, safeAreaTop: 56, reduceMotion: true)
        #expect(!state.isReduceMotionActive)
        #expect(isClose(state.blurRadius, 5))
        #expect(always.geometry(safeAreaTop: 56, reduceMotion: true).parallaxFactor == 0.5)
    }

    @Test("Collapse effects option set")
    func effects() {
        #expect(ParallaxCollapseEffects.all.contains(.fade))
        #expect(ParallaxCollapseEffects.all.contains(.blur))
        #expect(ParallaxCollapseEffects.all.contains(.dim))
        #expect(ParallaxHeaderConfiguration.standard.collapseEffects == [.blur, .dim])
    }
}
