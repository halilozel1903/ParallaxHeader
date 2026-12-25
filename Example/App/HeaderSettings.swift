import Observation
import ParallaxHeader
import SwiftUI

enum Theme {
    static let accent = Color(red: 0.86, green: 0.38, blue: 0.33)
    static let card = Color(.secondarySystemGroupedBackground)
    static let background = Color(.systemGroupedBackground)
}

/// The header options the demo lets you switch from the toolbar menu.
@MainActor
@Observable
final class HeaderSettings {
    var stretches = true
    var parallax = true
    var blur = true
    var dim = true
    var fade = false
    var pins = true

    /// A configuration with this demo's switches applied.
    func configuration(
        height: CGFloat,
        placement: ParallaxBarPlacement = .navigationBar,
        background: ParallaxBarBackground = .material
    ) -> ParallaxHeaderConfiguration {
        var effects: ParallaxCollapseEffects = []
        if blur { effects.insert(.blur) }
        if dim { effects.insert(.dim) }
        if fade { effects.insert(.fade) }
        return ParallaxHeaderConfiguration(
            height: height,
            barPlacement: placement,
            barBackground: background,
            stretches: stretches,
            parallaxFactor: parallax ? 0.5 : 0,
            pinsHeader: pins,
            collapseEffects: effects
        )
    }
}

/// A toolbar menu that switches the header options.
struct HeaderSettingsMenu: View {
    @Environment(HeaderSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Menu {
            Toggle("Stretch on pull", isOn: $settings.stretches)
            Toggle("Parallax", isOn: $settings.parallax)
            Toggle("Pin under the bar", isOn: $settings.pins)
            Section("As it collapses") {
                Toggle("Blur", isOn: $settings.blur)
                Toggle("Dim", isOn: $settings.dim)
                Toggle("Fade", isOn: $settings.fade)
            }
        } label: {
            Label("Header options", systemImage: "slider.horizontal.3")
        }
    }
}

/// A small label telling the reader the content is made up.
struct DemoNote: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "info.circle")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
