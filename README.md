<p align="center">
  <img src="docs/banner.svg" alt="ParallaxHeader: stretchy parallax headers for SwiftUI, with two phones showing an illustrated landscape header, one pulled down and stretched, one collapsed into a sticky title bar" width="100%">
</p>

<p align="center">
  <a href="https://github.com/halilozel1903/ParallaxHeader/actions/workflows/ci.yml"><img src="https://github.com/halilozel1903/ParallaxHeader/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white" alt="Swift 6.2">
  <img src="https://img.shields.io/badge/iOS-17%2B-000000?logo=apple" alt="iOS 17+">
  <img src="https://img.shields.io/badge/iPhone%20%26%20iPad-supported-5856D6" alt="iPhone and iPad">
  <img src="https://img.shields.io/badge/SPM-compatible-brightgreen" alt="Swift Package Manager">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

**ParallaxHeader** gives a SwiftUI scroll view a stretchy parallax header: pull down and it stretches with its top glued to the screen, scroll and it moves at a slower speed than the content, blurs, dims or fades, and finally pins under a sticky mini bar whose title takes over from the large title. It measures the safe area, works inside `NavigationStack` and split views, falls back gracefully with Reduce Motion, and hands a progress value to your header, your content and your toolbar. No dependencies.

```swift
import SwiftUI
import ParallaxHeader

struct DestinationView: View {
    let destination: Destination

    var body: some View {
        ParallaxScrollView(destination.name, configuration: .navigation(height: 360)) { state in
            Image(destination.imageName)
                .resizable()
                .scaledToFill()
                .parallaxFill()
                .overlay(alignment: .bottomLeading) {
                    Text(destination.name)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .parallaxLargeTitle()
                }
        } content: {
            DestinationDetails(destination: destination)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
```

## Screenshots

Captured by CI from the example app, **Wanderbook**, a travel guide for iPhone and iPad. Its content is a **bundled demo dataset**: the destinations, albums, artists and traveler are fictional, and every image is an illustration drawn by [`Example/Tools/draw_art.py`](Example/Tools/draw_art.py) from gradients and random ridge lines, not a photo of a real place. The stretched scene freezes the header with `parallaxDebugOffset(_:)` (an overscroll can't be made without a finger), and the collapsed scene jumps to a section with `ScrollViewReader` without animation, so nothing is captured mid-animation.

| At rest | Stretched | Collapsed |
| :---: | :---: | :---: |
| <img src="docs/screenshots/iphone-header.png" alt="iPhone: the Aurelia Coast page with an illustrated coastline header under the status bar and navigation bar, the large title at its bottom and the details below" width="240"> | <img src="docs/screenshots/iphone-stretched.png" alt="iPhone: the same page pulled down 150 points, the header taller and the illustration zoomed in, with its top still at the top of the screen" width="240"> | <img src="docs/screenshots/iphone-collapsed.png" alt="iPhone: the same page scrolled up, with the header pinned and blurred under a material bar showing the title Aurelia Coast, and the About and Highlights sections below" width="240"> |

<p align="center">
  <img src="docs/screenshots/ipad-album.png" alt="iPad: a split view with destinations and albums in the sidebar and the Coastline Tapes album page in the wide detail column, its cover over a blurred backdrop of itself" width="640">
</p>

## Features

- **Pull to stretch**: past the top, the header grows by the overscroll and keeps its top at the top of the screen, so a `scaledToFill()` image zooms in.
- **Parallax**: the header content moves at `parallaxFactor` of the scroll speed (0 moves with the content, 0.5 at half speed, 1 stays put) inside its clipped frame, without ever opening a gap.
- **Collapse effects**: blur, dim and fade, each scaled by the collapse progress.
- **Sticky mini bar**: the header pins at the top safe area plus the bar, and the mini title fades and slides in as the large title fades out. Use the default title or draw your own bar.
- **Safe-area aware**: the header runs under the status bar (and under a navigation bar with a hidden background), and the collapsed height follows the safe area on every device.
- **`NavigationStack` and split views**: `.navigationBar` placement puts the mini title in the navigation bar's row, between the back button and toolbar items.
- **Progress for everyone**: the header and bar closures get a `ParallaxHeaderState`, the content reads `@Environment(\.parallaxHeaderState)`, and a binding hands it to views outside, such as toolbar items.
- **Reduce Motion**: no parallax, no blur and no title slide; dim and fade stay.
- **Debug offset**: freeze the header stretched or collapsed for previews, screenshots and UI tests.
- **Tested**: the stretch, parallax, pinning, progress and handoff math is pure and covered by Swift Testing.

## API

| API | What it does |
| --- | --- |
| `ParallaxScrollView(_:configuration:state:header:content:)` | A vertical scroll view with a header and a mini bar showing a title once collapsed. |
| `ParallaxScrollView(configuration:state:header:miniBar:content:)` | The same with a mini bar you draw. |
| `ParallaxHeaderConfiguration` | Height, bar height and placement, bar background, stretch, parallax factor, pinning, collapse effects and their strength, title handoff range, Reduce Motion. `.standard` and `.navigation(height:)` presets. |
| `ParallaxHeaderState` | `progress`, `stretch`, `stretchProgress`, `offset`, `visibleHeight`, `collapsedHeight`, `blurRadius`, `dimOpacity`, `contentOpacity`, `largeTitleOpacity`, `miniTitleOpacity`, `miniTitleOffset`, `barBackgroundOpacity`, `isCollapsed`, `isStretched`, `isReduceMotionActive`. |
| `ParallaxBarPlacement` | `.standalone` (the bar sits under the status bar) or `.navigationBar` (it shares a transparent navigation bar). |
| `ParallaxBarBackground` | `.none`, `.material` or `.color(_:)`, faded in as the header collapses. |
| `ParallaxCollapseEffects` | `.fade`, `.blur`, `.dim`, `.all`. |
| `ParallaxMiniTitle` | The default mini bar title; use it inside a custom bar. |
| `.parallaxLargeTitle()` | Fades the large title out as the mini title takes over. |
| `.parallaxFill(alignment:)` | Lays a `scaledToFill()` image out at the header's size so overlays stay inside it. |
| `.parallaxDebugOffset(_:)` | Freezes the header at an offset: positive is stretched, negative is scrolled. |
| `EnvironmentValues.parallaxHeaderState` | The header state, for the content. |
| `ParallaxGeometry` | The pure layout math, if you build your own header. |

## Installation

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies…** and enter:

```
https://github.com/halilozel1903/ParallaxHeader
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/halilozel1903/ParallaxHeader", from: "1.0.0"),
],
targets: [
    .target(name: "YourApp", dependencies: ["ParallaxHeader"]),
]
```

## Usage

### The header

The header closure is laid out at the header's current height, which grows while stretched. Give it a flexible size; for an image, `resizable().scaledToFill().parallaxFill()` fills the header and keeps overlays such as the large title inside it.

```swift
ParallaxScrollView("Mount Velan") { state in
    Image("mount-velan")
        .resizable()
        .scaledToFill()
        .parallaxFill()
} content: {
    Details()
}
```

### Configuration

```swift
var configuration = ParallaxHeaderConfiguration(height: 360)
configuration.parallaxFactor = 0.3          // 0 moves with the content, 1 stays put
configuration.stretches = true              // pull to stretch
configuration.collapseEffects = [.blur, .dim, .fade]
configuration.maxBlurRadius = 16
configuration.maxDimOpacity = 0.4
configuration.barBackground = .material     // .none, .material or .color(.indigo)
configuration.titleHandoff = 0.7...1        // when the large title hands off to the mini title
configuration.pinsHeader = true             // stop at the mini bar instead of scrolling away

ParallaxScrollView("Lake Sorrel", configuration: configuration) { _ in … } content: { … }
```

### In a `NavigationStack` or split view

Hide the navigation bar's background and use `.navigationBar` placement (or the `.navigation(height:)` preset). The top safe area then includes the navigation bar, the header runs under it, and the mini title sits in its row between the back button and your toolbar items.

```swift
ParallaxScrollView(album.title, configuration: .navigation(height: 440)) { _ in
    AlbumHero(album: album)
} content: {
    TrackList(album: album)
}
.navigationBarTitleDisplayMode(.inline)
.toolbarBackground(.hidden, for: .navigationBar)
```

Without a navigation bar, keep the default `.standalone` placement: the bar is `barHeight` points tall below the status bar.

### A custom mini bar

```swift
ParallaxScrollView { state in
    AlbumHero(album: album)
} miniBar: { state in
    HStack {
        Image(album.imageName).resizable().frame(width: 28, height: 28)
        Text(album.title).font(.headline)
    }
    .opacity(state.miniTitleOpacity)
    .offset(y: state.miniTitleOffset)
} content: {
    TrackList(album: album)
}
```

The bar row is `barHeight` points tall at the bottom of the collapsed header. A custom bar receives taps once its title is showing; the default title never does.

### Reading the progress

In the header and bar closures, use the `state` argument. In the content, read the environment:

```swift
struct StretchHint: View {
    @Environment(\.parallaxHeaderState) private var header

    var body: some View {
        Text(header.isStretched ? "Stretched \(Int(header.stretch)) pt" : "Pull down to stretch")
            .opacity(1 - min(header.progress * 4, 1))
    }
}
```

Outside the scroll view, for example in a toolbar, pass a binding:

```swift
@State private var header = ParallaxHeaderState.rest

ParallaxScrollView(configuration: .navigation(), state: $header) { … } miniBar: { … } content: { … }
    .toolbar {
        if header.isCollapsed {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Play", systemImage: "play.fill") { play() }
            }
        }
    }
```

### Reduce Motion

With Reduce Motion on, the parallax factor is 0 (the header moves with the content), there is no blur and the mini title fades in place instead of sliding. Dim and fade stay, and the header still stretches under your finger. Set `respectsReduceMotion` to `false` to keep every effect.

### Previews, screenshots and UI tests

```swift
#Preview("Stretched") {
    DestinationView(destination: .preview)
        .parallaxDebugOffset(150)    // pulled down 150 pt
}

#Preview("Collapsed") {
    DestinationView(destination: .preview)
        .parallaxDebugOffset(-600)   // scrolled up 600 pt
}
```

The scroll view is frozen at that offset and scrolling is disabled; pass `nil` to measure the real offset again.

## Example app

```bash
cd Example
xcodegen generate
open WanderbookDemo.xcodeproj
```

Run `WanderbookDemo` on an iPhone or iPad simulator. On iPhone, **Explore** lists the destinations and pushes a destination page with a hero header, **Listen** pushes an album page with a custom mini bar and a Play button that moves into the toolbar once collapsed, and **Profile** has an avatar header without a navigation bar. On iPad, a split view shows the same pages in the wide detail column. The slider button in the toolbar switches stretch, parallax, pinning, blur, dim and fade. Launch with `-screenshot header|stretched|collapsed|album` to open a fixed scene, as CI does for the screenshots above.

The artwork is generated, not photographed. To redraw it (Pillow required):

```bash
python3 Example/Tools/draw_art.py Example/App/Assets.xcassets
```

## Requirements

- Xcode 26 or later (Swift 6.2 or newer); built and tested with Xcode 27
- iOS 17+ (macOS 14+ for running the tests)

## Contributing

Issues and pull requests are welcome. Please run the tests before opening a PR:

```bash
swift test
bash scripts/test.sh iOS
```

## License

ParallaxHeader is available under the MIT license. See [LICENSE](LICENSE).
