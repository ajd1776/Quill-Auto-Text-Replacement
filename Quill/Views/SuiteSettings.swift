import AppKit
import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// Suite Settings template: the one Settings look shared by Ultra Media, Ultra Music and Quill.
// A macOS Settings window with a row of tabs (SF Symbol above a label), each tab a grouped form:
// a 13pt semibold section header, the rows in one flat card (16pt corners, 1px line), every row
// 44pt high with its label on the left and the control on the right, and a footer note in
// secondary text. The window itself is translucent with a soft blur.
// Copy this file as-is between the Swift apps so they stay identical.
// ─────────────────────────────────────────────────────────────────────────────

/// One page of the Settings window, with the window's translucent background.
struct SuitePage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) { content }
                .padding(.horizontal, 28)
                .padding(.vertical, 22)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
        .frame(width: 720, height: 520)
        .background(SuiteWindowBackground())
    }
}

/// A titled group of rows in one card.
struct SuiteSection<Content: View>: View {
    let title: String
    var footer: String? = nil
    @ViewBuilder var content: Content

    init(_ title: String, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .padding(.leading, 4)
            VStack(spacing: 0) {
                _VariadicView.Tree(SuiteRowDividers()) { content }
            }
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.primary.opacity(0.04)))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.primary.opacity(0.10), lineWidth: 1))
            if let footer {
                Text(footer)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Puts a thin divider between the rows of a section.
private struct SuiteRowDividers: _VariadicView_MultiViewRoot {
    func body(children: _VariadicView.Children) -> some View {
        let last = children.last?.id
        ForEach(children) { child in
            child
            if child.id != last { Divider().padding(.leading, 14) }
        }
    }
}

/// One row: label (and an optional hint) on the left, the control on the right, 44pt high.
struct SuiteRow<Control: View>: View {
    let label: String
    var hint: String? = nil
    @ViewBuilder var control: Control

    init(_ label: String, hint: String? = nil, @ViewBuilder control: () -> Control) {
        self.label = label
        self.hint = hint
        self.control = control()
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.system(size: 13))
                if let hint {
                    Text(hint).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(2)
                }
            }
            Spacer(minLength: 12)
            control
                .labelsHidden()
                .controlSize(.regular)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
    }
}

/// A toggle row.
struct SuiteToggle: View {
    let label: String
    var hint: String? = nil
    @Binding var isOn: Bool

    init(_ label: String, hint: String? = nil, isOn: Binding<Bool>) {
        self.label = label
        self.hint = hint
        _isOn = isOn
    }

    var body: some View {
        SuiteRow(label, hint: hint) { Toggle(label, isOn: $isOn).toggleStyle(.switch) }
    }
}

/// A slider row with its value shown on the right.
struct SuiteSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double = 1
    var format: (Double) -> String = { String(Int($0)) }

    var body: some View {
        SuiteRow(label) {
            HStack(spacing: 10) {
                Slider(value: $value, in: range, step: step) { Text(label) }
                    .frame(width: 200)
                Text(format(value))
                    .font(.system(size: 12).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 48, alignment: .trailing)
            }
        }
    }
}

/// A text button: a capsule, as everywhere in the suite.
struct SuiteButton: View {
    let title: String
    var role: ButtonRole? = nil
    let action: () -> Void

    init(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(title, role: role, action: action)
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
    }
}

/// A list of keyboard shortcuts, shown as key caps.
struct SuiteShortcutRow: View {
    let label: String
    let keys: String

    var body: some View {
        SuiteRow(label) {
            Text(keys)
                .font(.system(size: 12, weight: .medium).monospaced())
                .padding(.horizontal, 9)
                .frame(height: 22)
                .background(Capsule().fill(Color.primary.opacity(0.07)))
                .overlay(Capsule().strokeBorder(Color.primary.opacity(0.12), lineWidth: 1))
        }
    }
}

/// The About tab: icon, name, version and build, then links.
struct SuiteAbout: View {
    var links: [(String, URL)] = []
    var credits: String? = nil

    private var info: [String: Any] { Bundle.main.infoDictionary ?? [:] }
    private var name: String { info["CFBundleDisplayName"] as? String ?? info["CFBundleName"] as? String ?? ProcessInfo.processInfo.processName }
    private var version: String { info["CFBundleShortVersionString"] as? String ?? "1.0" }
    private var build: String { info["CFBundleVersion"] as? String ?? "1" }

    var body: some View {
        SuitePage {
            VStack(spacing: 8) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 96, height: 96)
                Text(name).font(.system(size: 22, weight: .bold))
                Text("Version \(version) (\(build))").font(.system(size: 12)).foregroundStyle(.secondary)
                if let credits { Text(credits).font(.system(size: 12)).foregroundStyle(.secondary).multilineTextAlignment(.center) }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            if !links.isEmpty {
                SuiteSection("Links") {
                    ForEach(links, id: \.0) { link in
                        SuiteRow(link.0) {
                            Button { NSWorkspace.shared.open(link.1) } label: { Image(systemName: "arrow.up.right") }
                                .buttonStyle(.bordered)
                                .buttonBorderShape(.circle)
                        }
                    }
                }
            }
        }
    }
}

/// "Check for Updates…" for apps without an updater: says which version is running.
enum SuiteUpdates {
    @MainActor static func showUpToDate(note: String) {
        let info = Bundle.main.infoDictionary ?? [:]
        let name = info["CFBundleDisplayName"] as? String ?? info["CFBundleName"] as? String ?? "This app"
        let version = info["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info["CFBundleVersion"] as? String ?? "1"
        let alert = NSAlert()
        alert.messageText = "\(name) is up to date"
        alert.informativeText = "You have version \(version) (\(build)). \(note)"
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

/// The translucent, softly blurred window background used by every Settings page.
struct SuiteWindowBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .underWindowBackground
        v.blendingMode = .behindWindow
        v.state = .followsWindowActiveState
        return v
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
