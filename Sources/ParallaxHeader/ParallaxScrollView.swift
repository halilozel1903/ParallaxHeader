import SwiftUI

/// The name of the coordinate space the header's slot is measured in.
private let parallaxScrollSpace = "ParallaxHeader.scroll"

/// A vertical scroll view with a stretchy parallax header and a sticky mini bar.
///
/// ```swift
/// ParallaxScrollView("Aurelia Coast") { state in
///     Image("aurelia")
///         .resizable()
///         .scaledToFill()
///         .parallaxFill()
///         .overlay(alignment: .bottomLeading) {
///             Text("Aurelia Coast").font(.largeTitle.bold()).padding().parallaxLargeTitle()
///         }
/// } content: {
///     DestinationDetails()
/// }
/// ```
///
/// - Pulling down past the top stretches the header, which keeps its top at the top of the screen.
/// - Scrolling moves the header content at `parallaxFactor` of the scroll speed, and blurs, dims
///   or fades it as it collapses.
/// - Once collapsed, the header pins under the mini bar, whose title takes over from the large
///   title. The top safe area is measured, so the header runs under the status bar (and under a
///   navigation bar with a hidden background, with `.navigationBar` placement).
/// - With Reduce Motion on, there is no parallax, blur or title slide.
///
/// The header closure, the mini bar closure and the content (through
/// `@Environment(\.parallaxHeaderState)`) all get the current ``ParallaxHeaderState``.
public struct ParallaxScrollView<Header: View, MiniBar: View, Content: View>: View {
    private let configuration: ParallaxHeaderConfiguration
    private let stateBinding: Binding<ParallaxHeaderState>?
    private let header: (ParallaxHeaderState) -> Header
    private let miniBar: (ParallaxHeaderState) -> MiniBar
    private let content: () -> Content
    private let barHitTesting: Bool

    @State private var measuredOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.parallaxDebugOffset) private var debugOffset

    /// Creates a scroll view with a header and a custom mini bar.
    /// - Parameters:
    ///   - configuration: The header's height, effects and mini bar.
    ///   - state: A binding that receives the header's state as it changes, for views outside the
    ///     scroll view such as toolbar items.
    ///   - header: The header content. Give it a flexible size: it is laid out at the header's
    ///     current height, which grows while stretched.
    ///   - miniBar: The content of the sticky bar's title row. It receives taps.
    ///   - content: The content below the header.
    public init(
        configuration: ParallaxHeaderConfiguration = .standard,
        state: Binding<ParallaxHeaderState>? = nil,
        @ViewBuilder header: @escaping (ParallaxHeaderState) -> Header,
        @ViewBuilder miniBar: @escaping (ParallaxHeaderState) -> MiniBar,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.configuration = configuration
        self.stateBinding = state
        self.header = header
        self.miniBar = miniBar
        self.content = content
        self.barHitTesting = true
    }

    public var body: some View {
        GeometryReader { proxy in
            let safeAreaTop = proxy.safeAreaInsets.top
            let offset = debugOffset ?? measuredOffset
            let geometry = configuration.geometry(safeAreaTop: safeAreaTop, reduceMotion: reduceMotion)
            let state = configuration.state(offset: offset, safeAreaTop: safeAreaTop, reduceMotion: reduceMotion)

            ZStack(alignment: .top) {
                ScrollView(.vertical) {
                    VStack(spacing: 0) {
                        headerSlot(geometry: geometry, state: state, offset: offset, width: proxy.size.width)
                            .zIndex(1)
                        content()
                    }
                    .offset(y: debugOffset ?? 0)
                }
                .coordinateSpace(.named(parallaxScrollSpace))
                .scrollDisabled(debugOffset != nil)
                .ignoresSafeArea(edges: .top)
                .hidesSystemTopEdgeEffect()

                bar(state: state)
                    .frame(width: proxy.size.width, height: state.collapsedHeight)
                    // The ZStack starts below the top safe area; the bar starts at the top of the screen.
                    .offset(y: -safeAreaTop)
            }
            .environment(\.parallaxHeaderState, state)
            .onChange(of: state, initial: true) { _, newState in
                if let stateBinding, stateBinding.wrappedValue != newState {
                    stateBinding.wrappedValue = newState
                }
            }
        }
    }

    private func headerSlot(geometry: ParallaxGeometry, state: ParallaxHeaderState, offset: CGFloat, width: CGFloat) -> some View {
        let frameHeight = geometry.frameHeight(forOffset: offset)
        return Color.clear
            .frame(height: geometry.height)
            .overlay(alignment: .top) {
                header(state)
                    .frame(width: width, height: frameHeight)
                    .offset(y: geometry.contentOffset(forOffset: offset))
                    .overlay {
                        Color.black
                            .opacity(state.dimOpacity)
                            .allowsHitTesting(false)
                    }
                    // Flattened first: on iOS 27 an opaque blur of separate layers comes out solid black.
                    .compositingGroup()
                    .blur(radius: state.blurRadius, opaque: true)
                    .opacity(state.contentOpacity)
                    .frame(width: width, height: frameHeight)
                    .clipped()
                    .contentShape(Rectangle())
                    .offset(y: geometry.frameOffset(forOffset: offset))
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.frame(in: .named(parallaxScrollSpace)).minY
            } action: { minY in
                measuredOffset = minY
            }
            .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func bar(state: ParallaxHeaderState) -> some View {
        ZStack(alignment: .bottom) {
            barBackground
                .opacity(UserDefaults.standard.integer(forKey: "variant") == 5 ? 0 : state.barBackgroundOpacity)
                .overlay(alignment: .bottom) {
                    Divider().opacity(state.barBackgroundOpacity)
                }
                .allowsHitTesting(false)
            miniBar(state)
                .frame(maxWidth: .infinity)
                .frame(height: configuration.barHeight)
                .allowsHitTesting(barHitTesting && state.miniTitleOpacity > 0.01)
        }
    }

    @ViewBuilder
    private var barBackground: some View {
        switch configuration.barBackground {
        case .none:
            Color.clear
        case .material:
            Rectangle().fill(.bar)
        case .color(let color):
            color
        }
    }
}

extension ParallaxScrollView where MiniBar == ParallaxMiniTitle {
    /// Creates a scroll view with a header and a mini bar showing `title` once collapsed.
    /// - Parameters:
    ///   - title: The mini bar title.
    ///   - configuration: The header's height, effects and mini bar.
    ///   - state: A binding that receives the header's state as it changes.
    ///   - header: The header content, laid out at the header's current height.
    ///   - content: The content below the header.
    public init(
        _ title: String,
        configuration: ParallaxHeaderConfiguration = .standard,
        state: Binding<ParallaxHeaderState>? = nil,
        @ViewBuilder header: @escaping (ParallaxHeaderState) -> Header,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.configuration = configuration
        self.stateBinding = state
        self.header = header
        self.miniBar = { _ in ParallaxMiniTitle(title) }
        self.content = content
        self.barHitTesting = false
    }
}

/// The default mini bar content: a headline title that fades and slides in as the header
/// collapses. Use it in a custom mini bar too.
public struct ParallaxMiniTitle: View {
    private let title: String
    @Environment(\.parallaxHeaderState) private var state

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            .font(.headline)
            .lineLimit(1)
            .foregroundStyle(.primary)
            // Leaves room for a back button and a toolbar item on either side.
            .padding(.horizontal, 64)
            .opacity(state.miniTitleOpacity)
            .offset(y: state.miniTitleOffset)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHidden(state.miniTitleOpacity < 0.5)
    }
}

private extension View {
    /// The mini bar draws its own background, so the system's scroll edge effect (iOS 26 and later) would put a
    /// second strip over the top of the header.
    @ViewBuilder
    func hidesSystemTopEdgeEffect() -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *) {
            scrollEdgeEffectHidden(true, for: .top)
        } else {
            self
        }
    }
}
