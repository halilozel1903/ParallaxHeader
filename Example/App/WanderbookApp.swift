import SwiftUI

@main
struct WanderbookApp: App {
    private let scene = ScreenshotScene.current
    @State private var settings = HeaderSettings()

    var body: some Scene {
        WindowGroup {
            RootView(scene: scene)
                .environment(settings)
                .tint(Theme.accent)
        }
    }
}

/// Tabs on iPhone (compact width), a split view on iPad (regular width).
struct RootView: View {
    let scene: ScreenshotScene?
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Group {
            if sizeClass == .regular {
                SplitLayout(scene: scene)
            } else {
                PhoneLayout(scene: scene)
            }
        }
        .modifier(ScreenshotSceneModifier(scene: scene))
    }
}

enum PhoneTab: Hashable {
    case explore
    case listen
    case profile
}

/// iPhone: Explore and Listen are navigation stacks that push the header pages; Profile is a
/// header page on its own.
struct PhoneLayout: View {
    let scene: ScreenshotScene?
    @State private var tab: PhoneTab
    @State private var explorePath: [Destination]
    @State private var listenPath: [Album]

    init(scene: ScreenshotScene?) {
        self.scene = scene
        _tab = State(initialValue: scene?.phoneTab ?? .explore)
        _explorePath = State(initialValue: scene?.phoneDestination.map { [$0] } ?? [])
        _listenPath = State(initialValue: scene?.phoneAlbum.map { [$0] } ?? [])
    }

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack(path: $explorePath) {
                ExploreList()
                    .navigationTitle("Wanderbook")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbarBackground(.visible, for: .navigationBar)
                    .navigationDestination(for: Destination.self) { destination in
                        DestinationScreen(destination: destination, scrollTarget: scene?.scrollTarget)
                    }
            }
            .tabItem { Label("Explore", systemImage: "map.fill") }
            .tag(PhoneTab.explore)

            NavigationStack(path: $listenPath) {
                ListenList()
                    .navigationTitle("Road Trip Music")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbarBackground(.visible, for: .navigationBar)
                    .navigationDestination(for: Album.self) { album in
                        AlbumScreen(album: album)
                    }
            }
            .tabItem { Label("Listen", systemImage: "music.note") }
            .tag(PhoneTab.listen)

            ProfileScreen(placement: .standalone)
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(PhoneTab.profile)
        }
    }
}

enum SidebarItem: Hashable {
    case destination(String)
    case album(String)
    case profile
}

/// iPad: a sidebar of destinations, albums and the profile, with the header page in the wide
/// detail column.
struct SplitLayout: View {
    let scene: ScreenshotScene?
    @State private var selection: SidebarItem?
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    init(scene: ScreenshotScene?) {
        self.scene = scene
        _selection = State(initialValue: scene?.sidebarItem ?? .destination(Destination.aurelia.id))
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            List(selection: $selection) {
                Section("Destinations") {
                    ForEach(Destination.all) { destination in
                        Label {
                            Text(destination.name)
                        } icon: {
                            Image(destination.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 28, height: 28)
                                .clipShape(.rect(cornerRadius: 6))
                        }
                        .tag(SidebarItem.destination(destination.id))
                    }
                }
                Section("Listen") {
                    ForEach(Album.all) { album in
                        Label {
                            Text(album.title)
                        } icon: {
                            Image(album.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 28, height: 28)
                                .clipShape(.rect(cornerRadius: 6))
                        }
                        .tag(SidebarItem.album(album.id))
                    }
                }
                Section("You") {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                        .tag(SidebarItem.profile)
                }
            }
            .navigationTitle("Wanderbook")
        } detail: {
            NavigationStack {
                detail
                    // A fresh header (scrolled to the top) for every selection.
                    .id(selection)
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .destination(let id):
            if let destination = Destination.all.first(where: { $0.id == id }) {
                DestinationScreen(destination: destination, scrollTarget: scene?.scrollTarget)
            }
        case .album(let id):
            if let album = Album.all.first(where: { $0.id == id }) {
                AlbumScreen(album: album)
            }
        case .profile:
            ProfileScreen(placement: .navigationBar)
                .toolbarBackground(.hidden, for: .navigationBar)
        case nil:
            ContentUnavailableView("Pick a place", systemImage: "map", description: Text("Choose a destination, an album or your profile."))
        }
    }
}
