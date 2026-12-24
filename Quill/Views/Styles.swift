import AppKit
import SwiftUI

extension View {
    /// The prominent style for a window's one primary action: Liquid Glass on macOS 26, bordered before.
    @ViewBuilder
    func primaryActionStyle() -> some View {
        if #available(macOS 26.0, *) {
            buttonStyle(.glassProminent).tint(Brand.blue)
        } else {
            buttonStyle(.borderedProminent).tint(Brand.blue)
        }
    }

    /// A floating surface for overlays and panels: Liquid Glass on macOS 26,
    /// a behind-window blur material before. Only used on the floating layer, never on content.
    func glassSurface<S: Shape>(_ shape: S) -> some View {
        modifier(GlassSurface(shape: shape))
    }

    /// The floating capsule bars (tab bars, the sidebar footer): Liquid Glass on macOS 26 and
    /// later, a solid bar with a hairline before.
    func floatingBar() -> some View {
        modifier(FloatingBar())
    }

    /// A section card: Liquid Glass in a rounded rectangle on macOS 26 and later, the solid card
    /// colour before. Used for every card and section, to match the glass tab bar and search field.
    func glassCard(cornerRadius: CGFloat = Radius.card) -> some View {
        modifier(GlassCard(shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)))
    }

    /// The same glass in any shape, such as a capsule or one slice of a sidebar card.
    func glassCard<S: InsettableShape>(in shape: S) -> some View {
        modifier(GlassCard(shape: shape))
    }

    /// Tells AppState when a window opens and closes, so Quill can show or hide its Dock icon.
    func tracksWindow(_ id: String) -> some View {
        modifier(WindowTracker(id: id))
    }
}

/// Every card and section uses this one look: a frosted fill with a fine edge highlight.
/// Real Liquid Glass changes shade with whatever is behind it, so cards drifted between black
/// and grey; this stays identical everywhere. Real glass is kept for the floating bars.
private struct GlassCard<S: InsettableShape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        content
            .background(shape.fill(Surface.cardFill))
            .overlay(shape.strokeBorder(Surface.cardEdge, lineWidth: 0.75).allowsHitTesting(false))
    }
}

private struct FloatingBar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content
                .background(Surface.bar, in: Capsule())
                .overlay(Capsule().strokeBorder(.separator, lineWidth: 0.5))
        }
    }
}

private struct GlassSurface<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background {
                    VisualEffectBackground(material: .popover)
                        .clipShape(shape)
                }
                .overlay {
                    shape.stroke(Color.primary.opacity(0.08), lineWidth: 0.5)
                }
        }
    }
}

/// A behind-window blur, which respects Reduce Transparency on its own.
struct VisualEffectBackground: NSViewRepresentable {
    var material: NSVisualEffectView.Material

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
    }
}

private struct WindowTracker: ViewModifier {
    let id: String
    @Environment(AppState.self) private var state
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content
            .onAppear {
                state.openLibraryAction = { openWindow(id: WindowID.library) }
                state.windowAppeared(id)
            }
            .onDisappear {
                state.windowDisappeared(id)
            }
    }
}

/// Nested corners, the AJD Glass rule: a rounded shape inside a rounded container takes its radius
/// from the container. Share the centre (minus the padding), count the border, and never go below
/// half the outer radius. Capsules, circles and app-icon tiles are exempt.
enum Radius {
    /// Every content card, unless it says otherwise.
    static let card: CGFloat = 18

    static func nested(in outer: CGFloat, padding: CGFloat, border: CGFloat = 0) -> CGFloat {
        max(outer - border - padding, outer / 2)
    }
}

/// The Thrave palette: white, light gray, black and #0000FF blue.
/// Quill uses these instead of the Mac's accent colour, so the blue is the same on every Mac.
enum Brand {
    /// The blue behind white text or symbols: main buttons, selected rows, icon tiles.
    static let blue = Color(nsColor: rgb(0x0000FF))
    /// Blue text, icons and outlines. #0000FF is too dark to read on black (2.4:1), so dark mode
    /// uses the brand's lighter tint.
    static let ink = Color(nsColor: nsInk)
    static let nsInk = dynamic(light: rgb(0x0000FF), dark: rgb(0x8E96FF))
    /// Neutral icon tiles behind a white symbol.
    static let graphite = Color(nsColor: dynamic(light: rgb(0x1C1C1E), dark: rgb(0x48484A)))
    /// Neutral symbols on a pill.
    static let neutral = Color(nsColor: dynamic(light: rgb(0x5C5C63), dark: rgb(0xA4A4AB)))
    /// The strongest neutral button, black in light mode and white in dark, and the text on it.
    static let strong = Color(nsColor: dynamic(light: .black, dark: .white))
    static let onStrong = Color(nsColor: dynamic(light: .white, dark: .black))

    static func rgb(_ hex: Int) -> NSColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    static func dynamic(light: NSColor, dark: NSColor) -> NSColor {
        NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light }
    }
}

/// Quill's surfaces: white cards on light gray in light mode, near-black cards on black in dark.
enum Surface {
    /// Page backgrounds: Stats, History, Settings, the Firing Range, the empty editor.
    static let page = color(light: Brand.rgb(0xF2F2F7), dark: .black)
    /// Where text is typed: the editor and the practice area.
    static let editor = color(light: .white, dark: .black)
    /// The quills sidebar.
    static let sidebar = page
    /// The fill and edge of every card and section.
    static let cardFill = color(light: .white, dark: Brand.rgb(0x1C1C1E))
    static let cardEdge = color(light: NSColor(white: 0, alpha: 0.1), dark: NSColor(white: 1, alpha: 0.14))
    /// The floating tab bars.
    static let bar = color(light: .white, dark: Brand.rgb(0x1C1C1E))

    private static func color(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: Brand.dynamic(light: light, dark: dark))
    }
}

// MARK: - Glass settings sections

/// Settings sections as glass cards: each section's rows in one rounded glass card, with its
/// header above and footer below, instead of macOS's grey grouped boxes.
struct GlassFormStyle: FormStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(sections: configuration.content) { section in
                VStack(alignment: .leading, spacing: 8) {
                    if !section.header.isEmpty {
                        VStack(alignment: .leading, spacing: 0) { section.header }
                            .font(.headline)
                            .padding(.horizontal, 6)
                    }
                    let rows = section.content
                    if !rows.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(rows) { row in
                                if row.id != rows.first?.id {
                                    Divider().padding(.leading, 14)
                                }
                                row
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            }
                        }
                        .glassCard(cornerRadius: 16)
                    }
                    if !section.footer.isEmpty {
                        VStack(alignment: .leading, spacing: 0) { section.footer }
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                    }
                }
            }
        }
        .toggleStyle(SpreadSwitchStyle())
        .labeledContentStyle(SpreadLabeledContentStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

/// A settings switch: label on the left, switch on the right, as in a grouped form.
struct SpreadSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer(minLength: 12)
            Toggle("", isOn: configuration.$isOn)
                .toggleStyle(.switch).tint(Brand.blue)
                .labelsHidden()
        }
    }
}

/// Label on the left, value or control on the right.
struct SpreadLabeledContentStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer(minLength: 12)
            configuration.content
        }
    }
}
