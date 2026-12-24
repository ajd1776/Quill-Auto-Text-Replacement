import SwiftUI

/// Quill's Settings window (⌘,), in the Suite Settings template shared with Ultra Media and
/// Ultra Music: tabs along the top (SF Symbol above a label) in the suite order — General,
/// Appearance, the app's own tabs, Shortcuts, About — each a page of grouped cards.
/// The panes are Quill's own, so every setting here is a real one.
struct QuillSettingsWindow: View {
    @Environment(AppState.self) private var state
    @AppStorage("settingsPane") private var stored: SettingsPane = .general

    var body: some View {
        TabView(selection: $stored) {
            QuillSettingsPage { GeneralSettingsPane() }
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(SettingsPane.general)
            QuillSettingsPage { EffectsSettingsPane() }
                .tabItem { Label("Appearance", systemImage: "paintbrush") }
                .tag(SettingsPane.effects)
            QuillSettingsPage { SuggestionSettingsPane() }
                .tabItem { Label("Suggestions", systemImage: "text.bubble") }
                .tag(SettingsPane.suggestions)
            QuillSettingsPage { BackupSettingsPane() }
                .tabItem { Label("Backup", systemImage: "externaldrive") }
                .tag(SettingsPane.backup)
            QuillSettingsPage { ShortcutSettingsPane() }
                .tabItem { Label("Shortcuts", systemImage: "keyboard") }
                .tag(SettingsPane.shortcuts)
            QuillSettingsPage { AboutSettingsPane() }
                .tabItem { Label("About", systemImage: "info.circle") }
                .tag(SettingsPane.about)
        }
        .tint(Brand.ink)
        .environment(state)
    }
}

/// One tab's page: the suite's 720 × 520 window with its translucent background.
private struct QuillSettingsPage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: .infinity, alignment: .top)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
        }
        .scrollIndicators(.never)
        .frame(width: 720, height: 520)
        .background(SuiteWindowBackground())
    }
}
