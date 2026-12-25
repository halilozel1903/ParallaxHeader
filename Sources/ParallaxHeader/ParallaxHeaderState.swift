import SwiftUI

/// The header's state for the current scroll offset, handed to the header and mini bar closures,
/// published to the content through `@Environment(\.parallaxHeaderState)` and, if you ask for it,
/// to a binding.
public struct ParallaxHeaderState: Sendable, Equatable {
    /// The offset of the header's slot in the scroll view: positive while stretched, negative
    /// while scrolled.
    public var offset: CGFloat
    /// The header's height at rest.
    public var height: CGFloat
    /// The height the header pins at once collapsed (top safe area plus mini bar).
    public var collapsedHeight: CGFloat
    /// How much of the header is on screen.
    public var visibleHeight: CGFloat
    /// The collapse progress: 0 at rest or stretched, 1 once collapsed.
    public var progress: CGFloat
    /// How far the header is pulled down past its rest height, in points.
    public var stretch: CGFloat
    /// The stretch as a fraction of the rest height.
    public var stretchProgress: CGFloat
    /// The blur applied to the header content.
    public var blurRadius: CGFloat
    /// The opacity of the black overlay on the header content.
    public var dimOpacity: CGFloat
    /// The opacity of the header content.
    public var contentOpacity: CGFloat
    /// The opacity for the large title in the header (see `parallaxLargeTitle()`).
    public var largeTitleOpacity: CGFloat
    /// The opacity of the mini bar title.
    public var miniTitleOpacity: CGFloat
    /// How far below its place the mini bar title is, sliding up to 0 as it appears.
    public var miniTitleOffset: CGFloat
    /// The opacity of the mini bar background.
    public var barBackgroundOpacity: CGFloat
    /// Whether Reduce Motion is on and respected: no parallax, blur or title slide.
    public var isReduceMotionActive: Bool

    public init(
        offset: CGFloat = 0,
        height: CGFloat = 0,
        collapsedHeight: CGFloat = 0,
        visibleHeight: CGFloat = 0,
        progress: CGFloat = 0,
        stretch: CGFloat = 0,
        stretchProgress: CGFloat = 0,
        blurRadius: CGFloat = 0,
        dimOpacity: CGFloat = 0,
        contentOpacity: CGFloat = 1,
        largeTitleOpacity: CGFloat = 1,
        miniTitleOpacity: CGFloat = 0,
        miniTitleOffset: CGFloat = 0,
        barBackgroundOpacity: CGFloat = 0,
        isReduceMotionActive: Bool = false
    ) {
        self.offset = offset
        self.height = height
        self.collapsedHeight = collapsedHeight
        self.visibleHeight = visibleHeight
        self.progress = progress
        self.stretch = stretch
        self.stretchProgress = stretchProgress
        self.blurRadius = blurRadius
        self.dimOpacity = dimOpacity
        self.contentOpacity = contentOpacity
        self.largeTitleOpacity = largeTitleOpacity
        self.miniTitleOpacity = miniTitleOpacity
        self.miniTitleOffset = miniTitleOffset
        self.barBackgroundOpacity = barBackgroundOpacity
        self.isReduceMotionActive = isReduceMotionActive
    }

    /// The state of a header at rest.
    public static let rest = ParallaxHeaderState()

    /// Whether the header is fully collapsed.
    public var isCollapsed: Bool { progress >= 1 }

    /// Whether the header is pulled down past its rest height.
    public var isStretched: Bool { stretch > 0 }
}

private struct ParallaxHeaderStateKey: EnvironmentKey {
    static let defaultValue = ParallaxHeaderState.rest
}

private struct ParallaxDebugOffsetKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    /// The state of the nearest enclosing ``ParallaxScrollView``'s header. Read it in the content
    /// to react to the collapse progress or the stretch.
    public var parallaxHeaderState: ParallaxHeaderState {
        get { self[ParallaxHeaderStateKey.self] }
        set { self[ParallaxHeaderStateKey.self] = newValue }
    }

    /// A fixed scroll offset for ``ParallaxScrollView``s inside, set with `parallaxDebugOffset(_:)`.
    public var parallaxDebugOffset: CGFloat? {
        get { self[ParallaxDebugOffsetKey.self] }
        set { self[ParallaxDebugOffsetKey.self] = newValue }
    }
}

extension View {
    /// Freezes the ``ParallaxScrollView``s inside at a scroll offset, for previews, screenshots
    /// and UI tests. A positive offset shows the header stretched by that many points (as if
    /// pulled down), a negative one shows the content scrolled up. Scrolling is disabled while
    /// it is set; pass `nil` to measure the real offset again.
    public func parallaxDebugOffset(_ offset: CGFloat?) -> some View {
        environment(\.parallaxDebugOffset, offset)
    }

    /// Fades this view out as the header collapses, so the mini bar title can take over. Use it
    /// on the large title inside a ``ParallaxScrollView``'s header.
    public func parallaxLargeTitle() -> some View {
        modifier(ParallaxLargeTitleModifier())
    }

    /// Fills the proposed size with this view, centered and cropped by the header's clip. Use it
    /// on a `scaledToFill()` image so overlays such as the large title stay inside the header:
    ///
    /// ```swift
    /// Image("hero").resizable().scaledToFill().parallaxFill()
    /// ```
    public func parallaxFill(alignment: Alignment = .center) -> some View {
        Color.clear.overlay(alignment: alignment) { self }
    }
}

private struct ParallaxLargeTitleModifier: ViewModifier {
    @Environment(\.parallaxHeaderState) private var state

    func body(content: Content) -> some View {
        content
            .opacity(state.largeTitleOpacity)
            .accessibilityHidden(state.largeTitleOpacity < 0.5)
    }
}
