import Foundation
import ParallaxHeader
import SwiftUI

/// Scenes used by CI to capture the README screenshots. Launch with `-screenshot <scene>`;
/// normal launches are unaffected.
///
/// Every scene is static when it is captured: the stretched scene freezes the header with
/// `parallaxDebugOffset(_:)` (an overscroll can't be produced without a finger), and the
/// collapsed scene jumps to a section with `ScrollViewReader.scrollTo` without animation.
enum ScreenshotScene: String {
    /// iPhone: the Aurelia Coast page at rest, pushed in the Explore navigation stack.
    case header
    /// iPhone: the same page pulled down by `stretchOffset` points.
    case stretched
    /// iPhone: the same page scrolled so the facts row is at the top, under the pinned header and
    /// the mini bar title.
    case collapsed
    /// iPad: the split view with the Coastline Tapes album in the detail column, at rest.
    case album

    static var current: ScreenshotScene? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screenshot"), arguments.indices.contains(index + 1) else {
            return nil
        }
        return ScreenshotScene(rawValue: arguments[index + 1])
    }

    /// How far the stretched scene pulls the header down.
    static let stretchOffset: CGFloat = 150

    var phoneTab: PhoneTab {
        self == .album ? .listen : .explore
    }

    var phoneDestination: Destination? {
        self == .album ? nil : .aurelia
    }

    var phoneAlbum: Album? {
        self == .album ? .coastline : nil
    }

    var sidebarItem: SidebarItem {
        self == .album ? .album(Album.coastline.id) : .destination(Destination.aurelia.id)
    }

    var scrollTarget: String? {
        self == .collapsed ? "facts" : nil
    }

    var debugOffset: CGFloat? {
        self == .stretched ? Self.stretchOffset : nil
    }
}

/// Applies the scene's frozen offset and tells scripts/screenshots.sh that the scene is on
/// screen by writing `tmp/screenshot-ready` into the app container once it has settled.
struct ScreenshotSceneModifier: ViewModifier {
    let scene: ScreenshotScene?

    func body(content: Content) -> some View {
        content
            .parallaxDebugOffset(scene?.debugOffset)
            .task {
                guard let scene else { return }
                // The collapsed scene scrolls after 0.6 s; give it and the images time to settle.
                try? await Task.sleep(for: .seconds(2.5))
                guard !Task.isCancelled else { return }
                let marker = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("screenshot-ready")
                try? scene.rawValue.write(to: marker, atomically: true, encoding: .utf8)
            }
    }
}
