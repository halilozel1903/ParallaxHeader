import CoreGraphics

/// The pure layout math behind ``ParallaxScrollView``.
///
/// Every value is a function of the scroll offset of the header's slot, measured in the scroll
/// view's coordinate space:
///
/// - `offset > 0`: the person pulls down past the top (overscroll). The header grows by `offset`
///   and its top stays glued to the top of the screen.
/// - `offset == 0`: the header is at rest.
/// - `offset < 0`: the content is scrolled up by `-offset`. The header image moves at
///   `parallaxFactor` of the scroll speed inside its clipped frame, and once `collapseDistance`
///   is scrolled the frame pins at `collapsedHeight`.
///
/// The view applies `frameHeight` and `frameOffset` to the header's clipped frame and
/// `contentOffset` to the header content inside it.
public struct ParallaxGeometry: Sendable, Equatable {
    /// The header's height at rest.
    public var height: CGFloat
    /// The height the header pins at once collapsed: the top safe area plus the mini bar.
    public var collapsedHeight: CGFloat
    /// How much slower the header content moves than the scroll, from 0 (moves with the content)
    /// to 1 (stays put until the frame pins).
    public var parallaxFactor: CGFloat
    /// Whether pulling down past the top grows the header.
    public var stretches: Bool
    /// Whether the header stops at `collapsedHeight` instead of scrolling away.
    public var pinsHeader: Bool

    /// Creates the geometry. `height` is at least 1, `collapsedHeight` is clamped to
    /// `0...height` and `parallaxFactor` to `0...1`.
    public init(
        height: CGFloat,
        collapsedHeight: CGFloat,
        parallaxFactor: CGFloat = 0.5,
        stretches: Bool = true,
        pinsHeader: Bool = true
    ) {
        let height = max(height, 1)
        self.height = height
        self.collapsedHeight = min(max(collapsedHeight, 0), height)
        self.parallaxFactor = min(max(parallaxFactor, 0), 1)
        self.stretches = stretches
        self.pinsHeader = pinsHeader
    }

    /// How far the content scrolls before the header is fully collapsed. Without pinning, the
    /// header is collapsed once it has scrolled out under the mini bar too.
    public var collapseDistance: CGFloat {
        height - collapsedHeight
    }

    /// How far the content is scrolled up, 0 while at rest or stretched.
    public func scrollDistance(forOffset offset: CGFloat) -> CGFloat {
        max(-offset, 0)
    }

    /// How far the header is pulled down past its rest height, 0 when stretching is off.
    public func stretch(forOffset offset: CGFloat) -> CGFloat {
        stretches ? max(offset, 0) : 0
    }

    /// The collapse progress: 0 at rest or stretched, 1 once the header is collapsed.
    public func progress(forOffset offset: CGFloat) -> CGFloat {
        let distance = scrollDistance(forOffset: offset)
        guard collapseDistance > 0 else { return distance > 0 ? 1 : 0 }
        return min(distance / collapseDistance, 1)
    }

    /// The height of the header's clipped frame: the rest height plus the stretch.
    public func frameHeight(forOffset offset: CGFloat) -> CGFloat {
        height + stretch(forOffset: offset)
    }

    /// The vertical translation of the header's frame inside its slot. Negative while stretched
    /// (the top stays at the top of the screen), positive once pinned (the frame stays put while
    /// the slot scrolls on).
    public func frameOffset(forOffset offset: CGFloat) -> CGFloat {
        if offset > 0 {
            return -stretch(forOffset: offset)
        }
        let distance = scrollDistance(forOffset: offset)
        if pinsHeader, distance > collapseDistance {
            return distance - collapseDistance
        }
        return 0
    }

    /// The vertical translation of the header content inside its frame: the parallax. It stops
    /// growing once the header pins (or once it has scrolled out of sight without pinning).
    public func contentOffset(forOffset offset: CGFloat) -> CGFloat {
        let distance = scrollDistance(forOffset: offset)
        let limit = pinsHeader ? collapseDistance : height
        return min(distance, limit) * parallaxFactor
    }

    /// The top of the header's frame on screen, relative to the top of the scroll view.
    public func frameMinY(forOffset offset: CGFloat) -> CGFloat {
        offset + frameOffset(forOffset: offset)
    }

    /// How much of the header is on screen: the stretched height, the rest height minus the
    /// scroll, and never less than `collapsedHeight` when pinned.
    public func visibleHeight(forOffset offset: CGFloat) -> CGFloat {
        let bottom = frameMinY(forOffset: offset) + frameHeight(forOffset: offset)
        return max(bottom - max(frameMinY(forOffset: offset), 0), 0)
    }

    /// A linear ramp from 0 at `lower` to 1 at `upper`, clamped. With an empty range it is a step
    /// at `upper`.
    public static func ramp(_ value: CGFloat, from lower: CGFloat, to upper: CGFloat) -> CGFloat {
        guard upper > lower else { return value >= upper ? 1 : 0 }
        return min(max((value - lower) / (upper - lower), 0), 1)
    }
}
