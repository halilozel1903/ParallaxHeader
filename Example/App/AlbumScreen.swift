import ParallaxHeader
import SwiftUI

/// A music album page: the cover over a blurred backdrop of itself, a custom mini bar with a
/// thumbnail, and a Play button that moves into the toolbar once the header has collapsed. The
/// toolbar reads the header state through a binding.
struct AlbumScreen: View {
    let album: Album

    @Environment(HeaderSettings.self) private var settings
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var header = ParallaxHeaderState.rest
    @State private var isPlaying = false

    var body: some View {
        ParallaxScrollView(
            configuration: settings.configuration(height: sizeClass == .regular ? 480 : 440),
            state: $header
        ) { _ in
            AlbumHero(album: album, coverSize: sizeClass == .regular ? 250 : 200)
        } miniBar: { state in
            HStack(spacing: 10) {
                Image(album.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 28, height: 28)
                    .clipShape(.rect(cornerRadius: 6))
                Text(album.title)
                    .font(.headline)
                    .lineLimit(1)
            }
            .padding(.horizontal, 64)
            .opacity(state.miniTitleOpacity)
            .offset(y: state.miniTitleOffset)
            .accessibilityHidden(state.miniTitleOpacity < 0.5)
        } content: {
            AlbumDetails(album: album, isPlaying: $isPlaying)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            if header.isCollapsed {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") {
                        isPlaying.toggle()
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                HeaderSettingsMenu()
            }
        }
    }
}

struct AlbumHero: View {
    let album: Album
    let coverSize: CGFloat

    var body: some View {
        Image(album.imageName)
            .resizable()
            .scaledToFill()
            .blur(radius: 40, opaque: true)
            .parallaxFill()
            .overlay {
                LinearGradient(
                    colors: [.black.opacity(0.15), .black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 14) {
                    Image(album.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: coverSize, height: coverSize)
                        .clipShape(.rect(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
                        .accessibilityLabel("Cover of \(album.title), an illustration")
                    VStack(spacing: 4) {
                        Text(album.title)
                            .font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text(album.artist)
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .parallaxLargeTitle()
                }
                .foregroundStyle(.white)
                .padding(.bottom, 24)
            }
    }
}

struct AlbumDetails: View {
    let album: Album
    @Binding var isPlaying: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 12) {
                Button {
                    isPlaying.toggle()
                } label: {
                    Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(album.accent)

                Button {} label: {
                    Label("Shuffle", systemImage: "shuffle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(album.accent)
            }
            .controlSize(.large)

            Text(album.blurb)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 0) {
                ForEach(album.tracks) { track in
                    HStack(spacing: 14) {
                        Text("\(track.id)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 22, alignment: .trailing)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(track.title).font(.body)
                            Text(album.artist).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(track.duration)
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 11)
                    .padding(.horizontal, 14)
                    if track.id != album.tracks.last?.id {
                        Divider().padding(.leading, 50)
                    }
                }
            }
            .background(Theme.card, in: .rect(cornerRadius: 16))

            Text("\(album.tracks.count) tracks · \(album.year)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            DemoNote(text: "Demo content: a fictional artist and album; the tracks have no audio.")
        }
        .padding(20)
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
    }
}
