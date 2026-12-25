import SwiftUI

/// Effects applied to the header as it collapses, each scaled by the collapse progress.
public struct ParallaxCollapseEffects: OptionSet, Sendable, Hashable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Fades the header content out.
    public static let fade = ParallaxCollapseEffects(rawValue: 1 << 0)
    /// Blurs the header content, up to `maxBlurRadius`.
    public static let blur = ParallaxCollapseEffects(rawValue: 1 << 1)
    /// Darkens the header content, up to `maxDimOpacity`.
    public static let dim = ParallaxCollapseEffects(rawValue: 1 << 2)

    /// Fade, blur and dim.
    public static let all: ParallaxCollapseEffects = [.fade, .blur, .dim]
}

/// Where the sticky mini bar sits.
public enum ParallaxBarPlacement: Sendable, Hashable {
    /// The bar is drawn by the header itself, `barHeight` points tall, below the top safe area
    /// (the status bar). Use it when there is no navigation bar.
    case standalone
    /// The bar shares the space of a navigation bar whose background is hidden: the top safe area
    /// already includes the navigation bar, and the title is centered in its last `barHeight`
    /// points, between the system's back button and toolbar items.
    case navigationBar
}

/// What the mini bar shows behind its title once the header is collapsed.
public enum ParallaxBarBackground: Sendable, Hashable {
    /// Nothing: the pinned header itself (dimmed or blurred) is the background.
    case none
    /// The system bar material, faded in as the header collapses.
    case material
    /// A solid color, faded in as the header collapses.
    case color(Color)
}

/// Everything that shapes a ``ParallaxScrollView``'s header.
public struct ParallaxHeaderConfiguration: Sendable, Equatable {
    /// The header's height at rest, in points.
    public var height: CGFloat
    /// The height of the mini bar's title row.
    public var barHeight: CGFloat
    /// Where the mini bar sits.
    public var barPlacement: ParallaxBarPlacement
    /// What the mini bar shows behind its title once collapsed.
    public var barBackground: ParallaxBarBackground
    /// Whether pulling down past the top grows the header.
    public var stretches: Bool
    /// How much slower the header content moves than the scroll: 0 moves with the content,
    /// 0.5 at half speed, 1 stays put.
    public var parallaxFactor: CGFloat
    /// Whether the header stops at the mini bar's height instead of scrolling away.
    public var pinsHeader: Bool
    /// Effects applied as the header collapses.
    public var collapseEffects: ParallaxCollapseEffects
    /// The blur radius once collapsed, with `.blur`.
    public var maxBlurRadius: CGFloat
    /// The black overlay's opacity once collapsed, with `.dim`.
    public var maxDimOpacity: CGFloat
    /// The header content's opacity once collapsed, with `.fade`.
    public var minimumFadeOpacity: CGFloat
    /// The part of the collapse progress over which the large title hands off to the mini bar
    /// title: the large title fades out over the first half and the mini title fades in over
    /// the second half.
    public var titleHandoff: ClosedRange<CGFloat>
    /// Whether Reduce Motion turns parallax, blur and the title slide off.
    public var respectsReduceMotion: Bool

    public init(
        height: CGFloat = 320,
        barHeight: CGFloat = 44,
        barPlacement: ParallaxBarPlacement = .standalone,
        barBackground: ParallaxBarBackground = .material,
        stretches: Bool = true,
        parallaxFactor: CGFloat = 0.5,
        pinsHeader: Bool = true,
        collapseEffects: ParallaxCollapseEffects = [.blur, .dim],
        maxBlurRadius: CGFloat = 12,
        maxDimOpacity: CGFloat = 0.35,
        minimumFadeOpacity: CGFloat = 0,
        titleHandoff: ClosedRange<CGFloat> = 0.7...1,
        respectsReduceMotion: Bool = true
    ) {
        self.height = height
        self.barHeight = barHeight
        self.barPlacement = barPlacement
        self.barBackground = barBackground
        self.stretches = stretches
        self.parallaxFactor = parallaxFactor
        self.pinsHeader = pinsHeader
        self.collapseEffects = collapseEffects
        self.maxBlurRadius = maxBlurRadius
        self.maxDimOpacity = maxDimOpacity
        self.minimumFadeOpacity = minimumFadeOpacity
        self.titleHandoff = titleHandoff
        self.respectsReduceMotion = respectsReduceMotion
    }

    /// 320 points tall, stretch, half-speed parallax, blur and dim, material mini bar.
    public static let standard = ParallaxHeaderConfiguration()

    /// For a screen inside a `NavigationStack` (or a split view's detail column) whose
    /// navigation bar background is hidden.
    public static func navigation(height: CGFloat = 320) -> ParallaxHeaderConfiguration {
        ParallaxHeaderConfiguration(height: height, barPlacement: .navigationBar)
    }

    /// The height the header collapses to for a given top safe area inset.
    public func collapsedHeight(safeAreaTop: CGFloat) -> CGFloat {
        let top = max(safeAreaTop, 0)
        switch barPlacement {
        case .standalone:
            return top + barHeight
        case .navigationBar:
            return max(top, barHeight)
        }
    }

    /// The geometry for a given top safe area inset. With Reduce Motion (and
    /// `respectsReduceMotion`), the parallax factor is 0: the header content moves with the scroll.
    public func geometry(safeAreaTop: CGFloat, reduceMotion: Bool = false) -> ParallaxGeometry {
        ParallaxGeometry(
            height: height,
            collapsedHeight: collapsedHeight(safeAreaTop: safeAreaTop),
            parallaxFactor: (reduceMotion && respectsReduceMotion) ? 0 : parallaxFactor,
            stretches: stretches,
            pinsHeader: pinsHeader
        )
    }

    /// Everything the header, the mini bar and the content need for one scroll offset.
    public func state(offset: CGFloat, safeAreaTop: CGFloat, reduceMotion: Bool = false) -> ParallaxHeaderState {
        let reduced = reduceMotion && respectsReduceMotion
        let geometry = self.geometry(safeAreaTop: safeAreaTop, reduceMotion: reduceMotion)
        let progress = geometry.progress(forOffset: offset)
        let stretch = geometry.stretch(forOffset: offset)

        let lower = titleHandoff.lowerBound
        let upper = titleHandoff.upperBound
        let middle = (lower + upper) / 2
        let miniTitleOpacity = ParallaxGeometry.ramp(progress, from: middle, to: upper)
        let minimumOpacity = min(max(minimumFadeOpacity, 0), 1)

        return ParallaxHeaderState(
            offset: offset,
            height: geometry.height,
            collapsedHeight: geometry.collapsedHeight,
            visibleHeight: geometry.visibleHeight(forOffset: offset),
            progress: progress,
            stretch: stretch,
            stretchProgress: stretch / geometry.height,
            blurRadius: (collapseEffects.contains(.blur) && !reduced) ? progress * max(maxBlurRadius, 0) : 0,
            dimOpacity: collapseEffects.contains(.dim) ? progress * min(max(maxDimOpacity, 0), 1) : 0,
            contentOpacity: collapseEffects.contains(.fade) ? 1 - progress * (1 - minimumOpacity) : 1,
            largeTitleOpacity: 1 - ParallaxGeometry.ramp(progress, from: lower, to: middle),
            miniTitleOpacity: miniTitleOpacity,
            miniTitleOffset: reduced ? 0 : (1 - miniTitleOpacity) * 8,
            barBackgroundOpacity: ParallaxGeometry.ramp(progress, from: lower, to: upper),
            isReduceMotionActive: reduced
        )
    }
}
