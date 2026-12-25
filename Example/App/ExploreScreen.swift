import SwiftUI

/// The list of destinations, as cards that push the destination page.
struct ExploreList: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Destination.all) { destination in
                    NavigationLink(value: destination) {
                        DestinationCard(destination: destination)
                    }
                    .buttonStyle(.plain)
                }
                DemoNote(text: "Every place in this guide is fictional, illustrated by the app.")
            }
            .padding(16)
        }
        .background(Theme.background)
    }
}

struct DestinationCard: View {
    let destination: Destination

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(destination.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 170)
                .frame(maxWidth: .infinity)
                .clipped()
            VStack(alignment: .leading, spacing: 4) {
                Text(destination.region.uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Theme.accent)
                Text(destination.name).font(.title3.bold())
                Text(destination.tagline)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
        }
        .background(Theme.card)
        .clipShape(.rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
    }
}

/// The albums to listen to on the road.
struct ListenList: View {
    var body: some View {
        List {
            Section {
                ForEach(Album.all) { album in
                    NavigationLink(value: album) {
                        AlbumRow(album: album)
                    }
                }
            } footer: {
                Text("Demo albums by fictional artists; the covers are illustrations drawn by the app.")
            }
        }
    }
}

struct AlbumRow: View {
    let album: Album

    var body: some View {
        HStack(spacing: 12) {
            Image(album.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(.rect(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(album.title).font(.body.weight(.medium))
                Text(album.artist).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}
