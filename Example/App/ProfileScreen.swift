import ParallaxHeader
import SwiftUI

/// A traveler's profile: an illustrated banner with an avatar drawn in code. On iPhone it is a
/// tab without a navigation bar, so the mini bar is standalone (drawn under the status bar); in
/// the iPad detail column it shares the navigation bar.
struct ProfileScreen: View {
    var placement: ParallaxBarPlacement = .standalone

    @Environment(HeaderSettings.self) private var settings
    @Environment(\.horizontalSizeClass) private var sizeClass
    private let traveler = Traveler.demo

    var body: some View {
        ParallaxScrollView(
            traveler.name,
            configuration: settings.configuration(height: sizeClass == .regular ? 400 : 340, placement: placement)
        ) { state in
            Image("profile-banner")
                .resizable()
                .scaledToFill()
                .parallaxFill()
                .overlay(alignment: .bottom) {
                    VStack(spacing: 10) {
                        Avatar(initials: traveler.initials)
                            // The avatar grows a little while the header is stretched.
                            .scaleEffect(1 + min(state.stretchProgress, 0.5) * 0.3, anchor: .bottom)
                        VStack(spacing: 2) {
                            Text(traveler.name)
                                .font(.title2.bold())
                                .accessibilityAddTraits(.isHeader)
                            Text(traveler.handle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .parallaxLargeTitle()
                    }
                    .padding(.bottom, 20)
                }
        } content: {
            ProfileDetails(traveler: traveler)
        }
        .background(Theme.background)
    }
}

/// The avatar: initials on a gradient circle, no photo.
struct Avatar: View {
    let initials: String

    var body: some View {
        Text(initials)
            .font(.system(size: 38, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 104, height: 104)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.49, green: 0.42, blue: 0.85), Theme.accent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: .circle
            )
            .overlay(Circle().stroke(.white, lineWidth: 4))
            .shadow(color: .black.opacity(0.2), radius: 10, y: 6)
            .accessibilityLabel("Avatar")
    }
}

struct ProfileDetails: View {
    let traveler: Traveler

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 12) {
                ForEach(traveler.stats, id: \.label) { stat in
                    VStack(spacing: 4) {
                        Text(stat.value).font(.title2.bold())
                        Text(stat.label).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.card, in: .rect(cornerRadius: 16))
                }
            }

            Text(traveler.bio)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            DetailSection("Saved places") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Destination.all) { destination in
                            VStack(alignment: .leading, spacing: 8) {
                                Image(destination.imageName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 180, height: 120)
                                    .clipShape(.rect(cornerRadius: 14))
                                Text(destination.name).font(.subheadline.weight(.semibold))
                                Text(destination.region).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            DetailSection("Recent trips") {
                VStack(spacing: 0) {
                    ForEach(Destination.all.prefix(3)) { destination in
                        HStack(spacing: 12) {
                            Image(destination.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 48, height: 48)
                                .clipShape(.rect(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(destination.name).font(.body.weight(.medium))
                                Text("\(destination.itinerary.count) days · \(destination.facts.first?.value ?? "")")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(12)
                    }
                }
                .background(Theme.card, in: .rect(cornerRadius: 16))
            }

            DemoNote(text: "Demo content: a fictional traveler; the avatar is drawn in code.")
        }
        .padding(20)
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
    }
}
