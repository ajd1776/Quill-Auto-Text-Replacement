import SwiftUI
import UniformTypeIdentifiers

/// Edits one snippet, Notes-style: the shortcut as a title, the text below it with tokens as
/// chips, and the snippet's settings at the bottom. Changes save as you type.
struct SnippetDetailView: View {
    @Binding var snippet: Snippet
    /// The new-quill page: nothing is saved until Create Quill.
    var isDraft = false
    /// Deletes the quill, or on the new-quill page clears it.
    let onDelete: () -> Void

    @Environment(AppState.self) private var state
    @FocusState private var isTriggerFocused: Bool
    @State private var editor = TokenEditorController()

    private let inset: CGFloat = 28
    private let editorFontSize: CGFloat = 15

    private var group: SnippetGroup? { state.store.group(for: snippet) }
    private var tint: Color { state.store.tint(for: snippet) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            // The text and the options each sit in a rounded card, like Feishin's sections.
            VStack(spacing: 0) {
                editorArea
                if TokenRenderer.containsTokens(snippet.expansion) {
                    tokenPreview
                        .padding(.horizontal, 12)
                        .padding(.bottom, 12)
                }
            }
            .background(Surface.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            footer
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
        .background(Surface.page)
        .navigationTitle(isDraft || snippet.trigger.isEmpty ? "New Quill" : snippet.trigger)
        .toolbar {
            if !isDraft {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button("Delete Quill", systemImage: "trash", action: onDelete)
                        .help("Delete Quill")
                }
            }
        }
        .onAppear {
            if snippet.trigger.isEmpty { isTriggerFocused = true }
        }
    }

    // MARK: Header

    /// A Feishin-style header: big icon, a small caps line, the shortcut as a large title, a stats
    /// line, then white pill buttons.
    private var header: some View {
        let problem = isDraft ? state.store.problem(withNew: snippet) : state.store.problem(with: snippet)

        return HStack(alignment: .center, spacing: 22) {
            Button {
                if !isDraft { state.appearanceTarget = .snippet(snippet.id) }
            } label: {
                SnippetIcon(symbol: snippet.symbol ?? group?.symbol ?? (isDraft ? "plus" : nil), color: tint, size: 112)
            }
            .buttonStyle(.plain)
            .disabled(isDraft)
            .help(isDraft ? "Choose an icon and colour after creating the quill" : "Change Icon and Colour")
            .accessibilityLabel("Change icon and colour")

            VStack(alignment: .leading, spacing: 8) {
                Text(eyebrow)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)

                TextField("Shortcut", text: $snippet.trigger, prompt: Text(isDraft ? "New shortcut" : "Shortcut"))
                    .textFieldStyle(.plain)
                    .font(.system(size: 40, weight: .heavy))
                    .focused($isTriggerFocused)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Shortcut")
                    .onSubmit { if isDraft { state.createDraft() } }

                statsLine(problem: problem)

                notesField

                actionPills(problem: problem)
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.top, 22)
        .padding(.bottom, 6)
    }

    /// "QUILL · SHOP", or "NEW QUILL".
    private var eyebrow: String {
        if isDraft { return "NEW QUILL" }
        if let group { return "QUILL · \(group.name.uppercased())" }
        return "QUILL"
    }

    /// Bold numbers with quiet labels, then a status badge (or what's still needed).
    @ViewBuilder
    private func statsLine(problem: String?) -> some View {
        HStack(spacing: 14) {
            if !isDraft {
                stat(snippet.useCount.formatted(), snippet.useCount == 1 ? "use" : "uses")
                stat(snippet.keysSaved.formatted(), "keys saved")
            }
            stat(snippet.expansion.count.formatted(), snippet.expansion.count == 1 ? "character" : "characters")

            if let problem {
                let isStep = isDraft && (snippet.trigger.isEmpty || snippet.expansion.isEmpty)
                Label(problem, systemImage: isStep ? "info.circle" : "exclamationmark.triangle.fill")
                    .font(.callout.weight(isStep ? .regular : .semibold))
                    .foregroundStyle(isStep ? AnyShapeStyle(.secondary) : AnyShapeStyle(.orange))
                    .lineLimit(1)
                    .accessibilityIdentifier("quill-problem")
            } else if !isDraft {
                let isOn = state.store.isActive(snippet)
                Label(isOn ? "On" : "Off", systemImage: "circle.fill")
                    .labelStyle(StatusBadgeStyle())
                    .foregroundStyle(isOn ? Color.green : Color.red)
                    .help(statusHelp)
                    .accessibilityIdentifier("quill-status")
            }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        (Text(value).fontWeight(.bold).foregroundStyle(.primary) + Text(" \(label)").foregroundStyle(.secondary))
            .font(.callout)
            .monospacedDigit()
            .lineLimit(1)
    }

    /// White pill buttons with SF Symbols, like Feishin's Play / Next / Last.
    @ViewBuilder
    private func actionPills(problem: String?) -> some View {
        HStack(spacing: 10) {
            if isDraft {
                Button { state.createDraft() } label: {
                    WhitePill(title: "Create Quill", symbol: "plus")
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(problem != nil)
                .opacity(problem == nil ? 1 : 0.45)
                .help(problem ?? "Create this quill (⌘Return)")
                .accessibilityIdentifier("create-quill")

                if !snippet.trigger.isEmpty || !snippet.expansion.isEmpty || !snippet.notes.isEmpty {
                    Button(action: onDelete) { WhitePill(title: "Clear", symbol: "xmark", isQuiet: true) }
                        .buttonStyle(.plain)
                        .help("Start again")
                }
            } else {
                Button { state.copyExpansion(snippet.id) } label: {
                    WhitePill(title: "Copy", symbol: "doc.on.doc")
                }
                .buttonStyle(.plain)
                .disabled(snippet.expansion.isEmpty)
                .help("Copy the text")

                Button { state.appearanceTarget = .snippet(snippet.id) } label: {
                    WhitePill(title: "Edit", symbol: "pencil")
                }
                .buttonStyle(.plain)
                .help("Edit shortcut, text, notes, group, colour and icon")

                Button { snippet.isEnabled.toggle() } label: {
                    WhitePill(title: snippet.isEnabled ? "Turn Off" : "Turn On", symbol: "power")
                }
                .buttonStyle(.plain)
                .help(snippet.isEnabled ? "Turn Off" : "Turn On")
                .accessibilityLabel("Quill on")
                .accessibilityValue(snippet.isEnabled ? "On" : "Off")

                Button { state.showFiringRange() } label: {
                    WhitePill(title: "Try It", symbol: "scope", isQuiet: true)
                }
                .buttonStyle(.plain)
                .help("Try it in the Firing Range")
            }
        }
        .focusEffectDisabled()
    }

    private var statusHelp: String {
        if state.store.isActive(snippet) { return "On: this quill expands" }
        if snippet.isEnabled { return "Off: group \u{201C}\(group?.name ?? "")\u{201D} is off" }
        return "Off"
    }

    // MARK: Editor

    private var editorArea: some View {
        ZStack(alignment: .topLeading) {
            TokenTextEditor(text: $snippet.expansion, controller: editor, fontSize: editorFontSize,
                            inset: NSSize(width: inset - 5, height: 14))

            if snippet.expansion.isEmpty {
                Text("Type the text this shortcut expands to…")
                    .font(.system(size: editorFontSize))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, inset)
                    .padding(.vertical, 14)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomLeading) {
            HStack(spacing: 14) {
                Menu {
                    ForEach(SnippetToken.allCases) { token in
                        Button {
                            editor.insert(token.placeholder)
                        } label: {
                            Label("\(token.title)  \(token.placeholder)", systemImage: token.symbol)
                        }
                    }
                    Divider()
                    Button {
                        editor.insert(FillInToken.placeholder("Name"), selecting: "Name")
                    } label: {
                        Label("\(FillInToken.title)  {input:…}", systemImage: FillInToken.symbol)
                    }
                } label: {
                    Label("Insert Token", systemImage: "curlybraces")
                }
                .menuStyle(.button)
                .buttonStyle(.borderless)
                .fixedSize()
                .help("Insert a date, time, clipboard, cursor or fill-in placeholder")

                Spacer()

                Text(countText)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .help(lastUsedText)
            }
            .padding(.horizontal, inset)
            .padding(.bottom, 8)
        }
    }

    private var countText: String {
        let characters = snippet.expansion.count
        let lines = snippet.expansion.split(separator: "\n", omittingEmptySubsequences: false).count
        return "\(characters) \(characters == 1 ? "character" : "characters") · \(lines) \(lines == 1 ? "line" : "lines")"
    }

    private var tokenPreview: some View {
        let fields = TokenRenderer.inputFields(in: snippet.expansion)
        let rendered = TokenRenderer.render(snippet.expansion, clipboard: NSPasteboard.general.string(forType: .string) ?? "")
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Label("Preview", systemImage: "eye")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(previewString(rendered))
                .font(.callout)
                .lineLimit(2)
                .textSelection(.enabled)
            Spacer(minLength: 0)
            if !fields.isEmpty {
                Text(fields.count == 1 ? "Asks for 1 value" : "Asks for \(fields.count) values")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(tint.opacity(0.09), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    /// Shows where {cursor} will leave the cursor with a bar.
    private func previewString(_ rendered: RenderedText) -> String {
        guard let back = rendered.cursorBack, back <= rendered.text.count else { return rendered.text }
        var text = rendered.text
        text.insert("|", at: text.index(text.endIndex, offsetBy: -back))
        return text
    }

    // MARK: Footer

    private var footer: some View {
        ViewThatFits(in: .horizontal) {
            optionPills
            ScrollView(.horizontal, showsIndicators: false) { optionPills }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Surface.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    /// The quill's options as one row of coloured pills, each a menu.
    private var optionPills: some View {
        HStack(alignment: .bottom, spacing: 6) {
            GroupPillPicker(groupID: $snippet.groupID)
            .pillCaption("Group")

            OptionPill(title: snippet.mode.title, symbol: "keyboard.fill", color: .blue, help: "When the shortcut expands as you type") {
                Picker("Expands", selection: $snippet.mode) {
                    ForEach(ExpansionMode.allCases) { Text($0.title).tag($0) }
                }
            }
            .pillCaption("Expands")

            EffectPillPicker(animation: Binding(get: { snippet.animation }, set: { snippet.animation = $0 }),
                             trigger: snippet.trigger, expansion: snippet.expansion)
            .pillCaption("Effect")

            appsMenu
                .pillCaption("Works in")

            Button {
                snippet.matchesAnyCase.toggle()
            } label: {
                PillLabel(title: capitalsTitle,
                          symbol: snippet.matchesAnyCase ? "checkmark.circle.fill" : "circle",
                          color: snippet.matchesAnyCase ? .green : .gray, showsChevron: false)
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .help(snippet.matchesAnyCase
                  ? "On: the shortcut expands however you capitalise it, and the text follows your capitals. Click to only expand when typed exactly."
                  : "Off: the shortcut only expands when typed exactly as written. Click to expand in any capitals.")
            .accessibilityLabel("Match any capitals")
            .accessibilityValue(snippet.matchesAnyCase ? "On" : "Off")
            .accessibilityAddTraits(snippet.matchesAnyCase ? [.isSelected, .isButton] : .isButton)
            .pillCaption("Match capitals")
        }
        .fixedSize()
    }

    /// Explains the capitals setting with this quill's own shortcut, such as "Any: ead, EAD".
    private var capitalsTitle: String {
        let trigger = snippet.trigger
        let lower = trigger.lowercased(), upper = trigger.uppercased()
        guard !trigger.isEmpty, trigger.count <= 10, lower != upper else {
            return snippet.matchesAnyCase ? "Any capitals" : "Exactly as typed"
        }
        if snippet.matchesAnyCase {
            let other = trigger == lower ? upper : lower
            return "Any: \(trigger), \(other)…"
        }
        return "Only \(trigger) exactly"
    }

    // MARK: Notes

    /// Your own notes about the quill, under its title. Never typed; searches match them.
    private var notesField: some View {
        TextField("Notes", text: $snippet.notes, prompt: Text("Add notes: what it's for, where you use it"), axis: .vertical)
            .textFieldStyle(.plain)
            .lineLimit(1...4)
            .font(.callout)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Notes")
            .accessibilityIdentifier("quill-notes")
            .help("Notes are just for you. They're never typed, and searches match them.")
    }

    // MARK: Apps

    private var appsTitle: String {
        switch snippet.appBundleIDs.count {
        case 0: "All Apps"
        case 1: AppInfo.name(for: snippet.appBundleIDs[0])
        default: "\(snippet.appBundleIDs.count) Apps"
        }
    }

    private var appsMenu: some View {
        let running = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
            .compactMap(\.bundleIdentifier)
        let candidates = (snippet.appBundleIDs + running)
            .reduce(into: [String]()) { list, id in if !list.contains(id) { list.append(id) } }
            .sorted { AppInfo.name(for: $0).localizedStandardCompare(AppInfo.name(for: $1)) == .orderedAscending }

        return Menu {
            Toggle("All Apps", isOn: Binding(
                get: { snippet.appBundleIDs.isEmpty },
                set: { if $0 { snippet.appBundleIDs = [] } }
            ))
            Divider()
            Section("Only In") {
                ForEach(candidates, id: \.self) { bundleID in
                    Toggle(AppInfo.name(for: bundleID), isOn: Binding(
                        get: { snippet.appBundleIDs.contains(bundleID) },
                        set: { isOn in
                            if isOn {
                                snippet.appBundleIDs.append(bundleID)
                            } else {
                                snippet.appBundleIDs.removeAll { $0 == bundleID }
                            }
                        }
                    ))
                }
            }
            Divider()
            Button("Choose App…", action: chooseApp)
        } label: {
            PillLabel(title: appsTitle, symbol: snippet.appBundleIDs.isEmpty ? "macwindow.on.rectangle" : "app.badge.checkmark",
                      color: .yellow)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .focusEffectDisabled()
        .fixedSize()
        .help("Limit this quill to certain apps")
        .accessibilityLabel("Apps")
    }

    private func chooseApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        panel.prompt = "Use in These Apps"
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            if let id = Bundle(url: url)?.bundleIdentifier, !snippet.appBundleIDs.contains(id) {
                snippet.appBundleIDs.append(id)
            }
        }
    }

    // MARK: Usage

    private var usageText: String {
        switch snippet.useCount {
        case 0: "Not used yet"
        case 1: "Used once · \(snippet.keysSaved.formatted()) keys saved"
        default: "Used \(snippet.useCount.formatted()) times · \(snippet.keysSaved.formatted()) keys saved"
        }
    }

    private var lastUsedText: String {
        guard let lastUsed = snippet.lastUsed else { return "Never used" }
        return "Last used " + lastUsed.formatted(.relative(presentation: .named))
    }
}

/// Feishin's white capsule button: dark text and an SF Symbol on white, or a quiet grey one.
private struct WhitePill: View {
    let title: String
    let symbol: String
    var isQuiet = false

    var body: some View {
        Label(title, systemImage: symbol)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(isQuiet ? Color.primary : Color.black)
            .padding(.horizontal, 16)
            .frame(height: 32)
            .background(isQuiet ? AnyShapeStyle(Color.primary.opacity(0.1)) : AnyShapeStyle(Color.white), in: Capsule())
            .contentShape(Capsule())
    }
}

/// A small tinted capsule with a dot, like Feishin's genre badge.
private struct StatusBadgeStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) {
            configuration.icon.font(.system(size: 6))
            configuration.title.font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 8)
        .frame(height: 20)
        .background(.foreground.opacity(0.15), in: Capsule())
    }
}

/// Green when the quill expands, red when it's off.
private struct StatusDot: View {
    let isOn: Bool
    let help: String

    var body: some View {
        Circle()
            .fill(isOn ? Color.green : Color.red)
            .frame(width: 10, height: 10)
            .help(help)
            .accessibilityElement()
            .accessibilityLabel(isOn ? "On" : "Off")
            .accessibilityIdentifier("quill-status")
    }
}

/// A tinted capsule: coloured symbol and text on a faint wash of the same colour.
struct PillLabel: View {
    let title: String
    let symbol: String
    let color: Color
    var showsChevron = true
    var isSelected = false

    var body: some View {
        HStack(spacing: 5) {
            PillSymbol(symbol: symbol)
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                // White text so every colour stays readable; the symbol carries the colour.
                .foregroundStyle(Color(.sRGB, white: 1, opacity: 1))
                .lineLimit(1)
            if showsChevron {
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color(.sRGB, white: 1, opacity: 0.7))
            }
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .frame(height: 26)
        .background(color.opacity(isSelected ? 0.45 : 0.24), in: Capsule())
        .overlay { if isSelected { Capsule().strokeBorder(color.opacity(0.9), lineWidth: 1.5) } }
        .contentShape(Capsule())
    }
}

/// The Effect option: opens a gallery where every effect plays a small live preview, instead of
/// a menu of names. Tiles play one after another when it opens and replay on hover.
private struct EffectPillPicker: View {
    @Binding var animation: ReplacementAnimation?
    let trigger: String
    let expansion: String
    @Environment(AppState.self) private var state
    @State private var isOpen = false

    private var defaultTitle: String { "Default (\(state.defaultAnimationsTitle))" }
    /// Every effect but None, which sits beside Default on the top row: 12, so the rows are full.
    private var effects: [ReplacementAnimation] { ReplacementAnimation.allCases.filter { $0 != .instant } }

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            PillLabel(title: animation?.title ?? defaultTitle, symbol: animation?.symbol ?? "sparkles", color: .orange)
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .fixedSize()
        .help("The effect that plays when it expands")
        .accessibilityLabel("Effect")
        .accessibilityValue(animation?.title ?? defaultTitle)
        .popover(isPresented: $isOpen, arrowEdge: .top) { gallery }
        #if DEBUG
        .onAppear {
            if CommandLine.arguments.contains("-QuillDemoEffectPicker") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { isOpen = true }
            }
        }
        #endif
    }

    private var gallery: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Effect")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Hover to replay")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 2)

            HStack(spacing: 10) {
                tile(nil, title: defaultTitle, symbol: "sparkles", styles: state.defaultAnimations, delay: 0)
                tile(.instant, title: ReplacementAnimation.instant.title, symbol: ReplacementAnimation.instant.symbol,
                     styles: [.instant], delay: 0.1)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                ForEach(Array(effects.enumerated()), id: \.element) { index, effect in
                    tile(effect, title: effect.title, symbol: effect.symbol, styles: [effect], delay: 0.2 + Double(index) * 0.12)
                }
            }
        }
        .padding(14)
        .frame(width: 640)
    }

    private func tile(_ value: ReplacementAnimation?, title: String, symbol: String,
                      styles: [ReplacementAnimation], delay: Double) -> some View {
        EffectTile(title: title, symbol: symbol, styles: styles, isCurrent: animation == value, delay: delay,
                   trigger: sampleTrigger, expansion: sampleText, speed: state.typewriterSpeed) {
            animation = value
            isOpen = false
        }
    }

    /// The quill's own shortcut and text, short enough for a small tile.
    private var sampleTrigger: String { trigger.isEmpty ? "thx" : String(trigger.prefix(8)) }
    private var sampleText: String {
        let firstLine = expansion.split(separator: "\n").first.map(String.init) ?? ""
        let text = TokenRenderer.render(firstLine, clipboard: "").text
        return text.isEmpty ? "Thanks!" : String(text.prefix(14))
    }
}

private struct EffectTile: View {
    let title: String
    let symbol: String
    let styles: [ReplacementAnimation]
    let isCurrent: Bool
    let delay: Double
    let trigger: String
    let expansion: String
    let speed: Double
    let choose: () -> Void
    @State private var replay = 0
    @State private var isHovering = false

    var body: some View {
        Button(action: choose) {
            VStack(alignment: .leading, spacing: 6) {
                AnimationPreview(styles: styles, speed: speed, trigger: trigger, expansion: expansion,
                                 reduceMotion: false, height: 74, prefix: "", compact: true,
                                 startDelay: delay, replayToken: replay)
                HStack(spacing: 5) {
                    Image(systemName: symbol)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.orange)
                        .frame(width: 14, height: 14)
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    if isCurrent {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
            .padding(10)
            .background(isHovering ? Color.primary.opacity(0.1) : Color.primary.opacity(0.05),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isCurrent ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isCurrent ? 2 : 0.5)
            }
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .onHover { hovering in
            isHovering = hovering
            if hovering { replay += 1 }
        }
        .accessibilityLabel(title)
        .accessibilityAddTraits(isCurrent ? [.isSelected, .isButton] : .isButton)
    }
}

/// An SF Symbol or an emoji at pill size.
private struct PillSymbol: View {
    let symbol: String

    var body: some View {
        if IconKind.isEmoji(symbol) {
            Text(symbol).font(.system(size: 11))
        } else {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 14, height: 14)
        }
    }
}

/// The Group option: a pill in the group's own colour and icon that opens a list of every
/// group as the same coloured pills, instead of a plain menu.
private struct GroupPillPicker: View {
    @Binding var groupID: SnippetGroup.ID?
    @Environment(AppState.self) private var state
    @State private var isOpen = false

    private static let noGroupColor = Color.gray
    private static let noGroupSymbol = "tray"

    private var group: SnippetGroup? { groupID.flatMap(state.store.group) }

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            PillLabel(title: group?.name ?? "No Group", symbol: group?.symbol ?? Self.noGroupSymbol,
                      color: group?.tint ?? Self.noGroupColor)
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .fixedSize()
        .help("The group this quill belongs to")
        .accessibilityLabel("Group")
        .accessibilityValue(group?.name ?? "No Group")
        .popover(isPresented: $isOpen, arrowEdge: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Group")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 4)
                    .padding(.bottom, 2)
                choice(nil, title: "No Group", symbol: Self.noGroupSymbol, color: Self.noGroupColor)
                if !state.store.groups.isEmpty { Divider().padding(.vertical, 2) }
                ForEach(state.store.groups) { group in
                    choice(group.id, title: group.name, symbol: group.symbol, color: group.tint)
                }
            }
            .padding(12)
            .frame(minWidth: 220, alignment: .leading)
        }
        #if DEBUG
        .onAppear {
            // Screenshots of the open list: -QuillDemoGroupPicker.
            if CommandLine.arguments.contains("-QuillDemoGroupPicker") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { isOpen = true }
            }
        }
        #endif
    }

    private func choice(_ id: SnippetGroup.ID?, title: String, symbol: String, color: Color) -> some View {
        let isCurrent = groupID == id
        return Button {
            groupID = id
            isOpen = false
        } label: {
            HStack(spacing: 8) {
                PillLabel(title: title, symbol: symbol, color: color, showsChevron: false, isSelected: isCurrent)
                Spacer(minLength: 12)
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.secondary)
                    .opacity(isCurrent ? 1 : 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .accessibilityLabel(title)
        .accessibilityAddTraits(isCurrent ? [.isSelected, .isButton] : .isButton)
    }
}

extension View {
    /// A small label above an option pill, saying what the pill sets.
    fileprivate func pillCaption(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.leading, 10)
                .accessibilityHidden(true)
            self
        }
    }
}

/// A coloured pill that opens a menu of choices.
private struct OptionPill<Content: View>: View {
    let title: String
    let symbol: String
    let color: Color
    let help: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        Menu {
            content()
                .pickerStyle(.inline)
        } label: {
            PillLabel(title: title, symbol: symbol, color: color)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .focusEffectDisabled()
        .fixedSize()
        .help(help)
        .accessibilityLabel(help)
        .accessibilityValue(title)
    }
}

/// App names from bundle identifiers.
enum AppInfo {
    static func name(for bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
    }
}
