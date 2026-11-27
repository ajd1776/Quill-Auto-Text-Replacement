import SwiftUI

/// The panel shown from Quill's menu bar icon: status, search, filters, and every snippet
/// with a switch. Click a snippet to type it into the app you were using.
struct MenuBarPanel: View {
    @Environment(AppState.self) private var state
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var filter: Filter = .all
    @AppStorage("menuBarSort") private var sort: SnippetSortOrder = .recentlyUsed
    @FocusState private var isSearchFocused: Bool

    private var store: SnippetStore { state.store }

    enum Filter: Hashable {
        case all, on, off, group(SnippetGroup.ID)
    }

    private struct ListKey: Hashable {
        let query: String
        let filter: Filter
    }

    private var snippets: [Snippet] {
        let text = query.trimmingCharacters(in: .whitespaces)
        return store.snippets
            .filter { snippet in
                switch filter {
                case .all: true
                case .on: store.isActive(snippet)
                case .off: !store.isActive(snippet)
                case .group(let id): snippet.groupID == id
                }
            }
            .filter {
                text.isEmpty || $0.matches(text)
            }
            .sorted(by: sort.areInIncreasingOrder)
    }

    var body: some View {
        let snippets = snippets

        VStack(spacing: 0) {
            if state.status == .needsAccess {
                // Without access, the header itself becomes the orange notice, button on the right.
                accessHeader
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .padding(.bottom, 10)
            } else {
                header
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 10)
            }

            if let update = state.updates.availableUpdate {
                Button {
                    openLibrary()
                    state.updates.isShowingDetails = true
                } label: {
                    Label("Quill \(update.version) is available", systemImage: "arrow.down.circle.fill")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.borderless)
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
            }

            searchBar
                .padding(.horizontal, 12)

            chips
                .padding(.vertical, 8)

            if snippets.isEmpty {
                ContentUnavailableView {
                    Label(store.snippets.isEmpty ? "No Quills" : "No Matches", systemImage: "text.magnifyingglass")
                } description: {
                    Text(store.snippets.isEmpty ? "Make one in the library." : "Try another search or filter.")
                }
                .frame(height: 330)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(snippets) { snippet in
                            PanelRow(snippet: snippet, group: store.group(for: snippet)) {
                                insert(snippet)
                            }
                        }
                    }
                    .padding(6)
                }
                // A fresh list for each search or filter: no cross-fading rows, and it starts at the top.
                .id(ListKey(query: query, filter: filter))
                .transaction { $0.animation = nil }
                .frame(height: 330)
            }

            footer
                .padding(.horizontal, 10)
                .padding(.top, 10)
                .padding(.bottom, 10)
        }
        .frame(width: 384)
        .onAppear {
            state.setSearchPanelOpen(true)
            isSearchFocused = true
        }
        .onDisappear {
            state.setSearchPanelOpen(false)
            query = ""
        }
        #if DEBUG
        // The scripted demo types into the search field and taps the filters.
        .onReceive(NotificationCenter.default.publisher(for: .quillDemoPanel)) { note in
            withAnimation(.snappy) {
                if let text = note.userInfo?["query"] as? String { query = text }
                switch note.userInfo?["filter"] as? String {
                case "all": filter = .all
                case "on": filter = .on
                case "off": filter = .off
                case let name?:
                    if let group = store.groups.first(where: { $0.name == name }) { filter = .group(group.id) }
                case nil: break
                }
            }
        }
        #endif
    }

    // MARK: Header

    private var header: some View {
        @Bindable var state = state
        return HStack(spacing: 10) {
            Image(nsImage: state.menuBarIcon.image(isOn: state.isOn))
                .renderingMode(.template)
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(statusColor, in: RoundedRectangle(cornerRadius: 30 * 0.28, style: .continuous))

            VStack(alignment: .leading, spacing: 1) {
                Text("Quill").font(.headline)
                HStack(spacing: 5) {
                    Circle()
                        .fill(state.status == .on ? Color.green : state.status == .off ? Color.red : Color.orange)
                        .frame(width: 7, height: 7)
                        .accessibilityHidden(true)
                    Text(statusTitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if state.status != .needsAccess {
                Menu {
                    if state.isPaused {
                        Button("Resume Now", systemImage: "play.fill") { state.setOn(true) }
                        Divider()
                    }
                    Button("Pause for 15 Minutes") { state.pause(minutes: 15) }
                    Button("Pause for 1 Hour") { state.pause(minutes: 60) }
                    Button("Pause Until Tomorrow Morning") { state.pauseUntilTomorrowMorning() }
                    if let app = state.lastExternalApp, let bundleID = app.bundleIdentifier {
                        Divider()
                        Toggle("Pause in \(app.localizedName ?? "This App")", isOn: Binding(
                            get: { state.isExcluded(bundleID) },
                            set: { state.setExcluded(bundleID, $0) }
                        ))
                    }
                } label: {
                    Image(systemName: "pause.circle")
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("Pause")

                Toggle("Quill On", isOn: Binding(get: { state.isOn }, set: { state.setOn($0) }))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .help(state.isOn ? "Turn Quill Off" : "Turn Quill On")
            }
        }
    }

    /// The header without Accessibility access: an orange notice in the main window's style.
    private var accessHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Color.orange, in: RoundedRectangle(cornerRadius: 30 * 0.28, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("Quill Is Off").font(.headline)
                Text("Allow Accessibility access to expand quills.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Button {
                state.requestAccess()
                state.openAccessibilitySettings()
            } label: {
                Text("Allow Access…")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color.black.opacity(0.85))
                    .padding(.horizontal, 12)
                    .frame(height: 26)
                    .background(Color.orange, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .fixedSize()
        }
        .padding(12)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.35), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }

    private var statusColor: Color {
        switch state.status {
        case .on: .accentColor
        case .off: .gray
        case .pausedUntil, .pausedInApp: .orange
        case .needsAccess: .gray
        }
    }

    private var statusTitle: String {
        switch state.status {
        case .on:
            let count = store.activeSnippets.count
            return "On · \(count) \(count == 1 ? "quill" : "quills")"
        case .off:
            return "Off"
        case .pausedUntil(let date):
            return "Paused until \(date.formatted(date: .omitted, time: .shortened))"
        case .pausedInApp(let name):
            return "Paused in \(name)"
        case .needsAccess:
            return "Needs Accessibility access"
        }
    }

    // MARK: Search and filters

    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search quills", text: $query)
                .textFieldStyle(.plain)
                .focused($isSearchFocused)
                .onSubmit {
                    if let first = snippets.first { insert(first) }
                }
            if !query.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { query = "" }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
            Menu {
                Picker("Sort By", selection: $sort) {
                    ForEach(SnippetSortOrder.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.inline)
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("Sort")
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .background(Surface.card, in: Capsule())
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Chip(title: "All", symbol: "square.grid.2x2.fill", color: .accentColor, isSelected: filter == .all) { filter = .all }
                Chip(title: "On", symbol: "circle.fill", color: .green, isSelected: filter == .on) { filter = .on }
                Chip(title: "Off", symbol: "circle.fill", color: .red, isSelected: filter == .off) { filter = .off }
                ForEach(store.groups) { group in
                    Chip(title: group.name, symbol: group.symbol, color: group.tint, isSelected: filter == .group(group.id)) {
                        filter = .group(group.id)
                    }
                }
            }
            .padding(.horizontal, 12)
        }
    }

    // MARK: Footer

    /// The main window's tab bar in miniature, plus Quit: each page opens the window there.
    private var footer: some View {
        HStack(spacing: 0) {
            PanelTab(title: "Quills", symbol: "rectangle.stack.fill") { show(.snippets) }
            PanelTab(title: "Stats", symbol: "chart.bar.fill") { show(.stats) }
            PanelTab(title: "History", symbol: "clock.fill") { show(.history) }
            Button {
                show(.snippets)
                state.newSnippet()
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.accentColor, in: Circle())
                    Text("New")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .frame(width: 48, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .help("New Quill")
            .accessibilityLabel("New Quill")
            PanelTab(title: "Range", symbol: "scope", help: "Firing Range") { show(.firingRange) }
            PanelTab(title: "Settings", symbol: "gearshape.fill") { show(.settings) }
            Rectangle()
                .fill(.separator)
                .frame(width: 1, height: 28)
                .padding(.horizontal, 4)
            PanelTab(title: "Quit", symbol: "power", help: "Quit Quill") { NSApp.terminate(nil) }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .floatingBar()
    }

    private func show(_ page: AppPage) {
        openLibrary()
        state.page = page
    }

    /// Closes the panel, then pastes the quill where the cursor is in the app you were using.
    private func insert(_ snippet: Snippet) {
        closePanel()
        state.setSearchPanelOpen(false)
        state.paste(snippet)
    }

    private func closePanel() {
        dismiss()
        if let window = NSApp.keyWindow, window.className.contains("MenuBarExtra") { window.close() }
    }

    private func openLibrary() {
        closePanel()
        NSApp.activate()
        openWindow(id: WindowID.library)
    }
}

// MARK: - Pieces

private struct PanelRow: View {
    let snippet: Snippet
    let group: SnippetGroup?
    let insert: () -> Void
    @Environment(AppState.self) private var state
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 10) {
            Button(action: insert) {
                HStack(spacing: 10) {
                    SnippetIcon(symbol: snippet.symbol ?? group?.symbol, color: state.store.tint(for: snippet), size: 28)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(snippet.trigger.isEmpty ? "New Quill" : snippet.trigger)
                            .font(.callout.monospaced().weight(.semibold))
                            .lineLimit(1)
                        Text(snippet.preview)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .opacity(state.store.isActive(snippet) ? 1 : 0.5)
            .help("Paste \u{201C}\(snippet.trigger)\u{201D} where your cursor is")

            RowSwitch(title: "Turn \(snippet.trigger) on or off", isOn: state.store.enabledBinding(for: snippet.id))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(isHovering ? Color.primary.opacity(0.07) : .clear, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onHover { isHovering = $0 }
    }
}

/// A filter, in the same tinted pill as the quill page's options: the group's own colour on a
/// faint wash, stronger with an outline when chosen.
private struct Chip: View {
    let title: String
    let symbol: String?
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let symbol {
                    if IconKind.isEmoji(symbol) {
                        Text(symbol).font(.system(size: 11))
                    } else {
                        Image(systemName: symbol)
                            .font(.system(size: symbol == "circle.fill" ? 7 : 10, weight: .semibold))
                            .frame(width: 12, height: 12)
                    }
                }
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(.sRGB, white: 1, opacity: 1))
                    .lineLimit(1)
            }
            // The icon keeps the group's colour; the text is white so every colour stays readable.
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(color.opacity(isSelected ? 0.45 : 0.22), in: Capsule())
            .overlay { if isSelected { Capsule().strokeBorder(color.opacity(0.9), lineWidth: 1.5) } }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

/// One page in the panel's tab bar: a symbol over a short label, like the main window's.
private struct PanelTab: View {
    let title: String
    let symbol: String
    var help: String?
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .medium))
                    .frame(width: 24, height: 24)
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isHovering ? Color.accentColor : Color.secondary)
            .frame(width: 48, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .help(help ?? title)
        .accessibilityLabel(help ?? title)
        .onHover { isHovering = $0 }
    }
}
