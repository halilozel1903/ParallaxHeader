import ParallaxHeader
import SwiftUI

/// A destination's page: an illustrated hero header that stretches, moves at half speed, blurs
/// and pins under the navigation bar, where the destination's name takes over from the large
/// title.
struct DestinationScreen: View {
    let destination: Destination
    /// A section to scroll to once the page is on screen (the collapsed screenshot scene).
    var scrollTarget: String?

    @Environment(HeaderSettings.self) private var settings
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var isReadyToScroll = false

    var body: some View {
        ScrollViewReader { reader in
            ParallaxScrollView(
                destination.name,
                configuration: settings.configuration(height: sizeClass == .regular ? 420 : 360)
            ) { _ in
                DestinationHero(destination: destination)
            } content: {
                DestinationDetails(destination: destination)
            }
            .task {
                guard scrollTarget != nil else { return }
                // Wait for the first layout, then jump (no animation, so nothing is mid-flight).
                try? await Task.sleep(for: .milliseconds(600))
                isReadyToScroll = true
            }
            .onChange(of: isReadyToScroll) { _, ready in
                if ready, let scrollTarget {
                    reader.scrollTo(scrollTarget, anchor: .top)
                }
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HeaderSettingsMenu()
            }
        }
    }
}

/// The header: the illustration, a gradient for contrast and the large title.
struct DestinationHero: View {
    let destination: Destination

    var body: some View {
        Image(destination.imageName)
            .resizable()
            .scaledToFill()
            .parallaxFill()
            .overlay {
                LinearGradient(
                    colors: [.clear, .clear, .black.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(destination.region.uppercased())
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .opacity(0.85)
                    Text(destination.name)
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(destination.tagline)
                        .font(.subheadline)
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.bottom, 22)
                .parallaxLargeTitle()
            }
            .accessibilityElement(children: .combine)
    }
}

struct DestinationDetails: View {
    let destination: Destination

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            StretchHint()

            HStack(spacing: 12) {
                ForEach(destination.facts, id: \.self) { fact in
                    VStack(spacing: 6) {
                        Image(systemName: fact.systemImage)
                            .font(.title3)
                            .foregroundStyle(Theme.accent)
                        Text(fact.value)
                            .font(.subheadline.weight(.semibold))
                        Text(fact.label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.card, in: .rect(cornerRadius: 16))
                }
            }
            .id("facts")

            DetailSection("About") {
                Text(destination.about)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            DetailSection("Highlights") {
                VStack(spacing: 10) {
                    ForEach(destination.highlights, id: \.self) { highlight in
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: highlight.systemImage)
                                .font(.title3)
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(Theme.accent.gradient, in: .rect(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(highlight.title).font(.headline)
                                Text(highlight.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .background(Theme.card, in: .rect(cornerRadius: 16))
                    }
                }
            }
            .id("highlights")

            DetailSection("A suggested itinerary") {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(destination.itinerary.enumerated()), id: \.offset) { index, day in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("Day \(index + 1)")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 52, alignment: .leading)
                            Text(day)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .id("itinerary")

            DetailSection("Good to know") {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(destination.tips, id: \.self) { tip in
                        Label(tip, systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            DemoNote(text: "Demo content: a fictional place with illustrated artwork.")
        }
        .padding(20)
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
    }
}

/// Reads the header state from the environment: the hint fades out as soon as the page scrolls,
/// and says how far the header is stretched while it is pulled down.
struct StretchHint: View {
    @Environment(\.parallaxHeaderState) private var header

    var body: some View {
        Label(
            header.isStretched ? "Stretched \(Int(header.stretch.rounded())) pt" : "Pull down to stretch the header",
            systemImage: header.isStretched ? "arrow.up.and.down" : "hand.draw"
        )
        .font(.footnote.weight(.medium))
        .foregroundStyle(.secondary)
        .opacity(1 - min(header.progress * 4, 1))
    }
}

struct DetailSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}
