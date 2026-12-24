<div align="center">
  <img src="Quill/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="200" height="200" alt="Quill app icon: a white feather quill on blue">
  <h1>Quill</h1>
  <p><b>Type a short shortcut anywhere on your Mac and get the full text.</b></p>

[![Download](https://img.shields.io/github/v/release/ajd1776/Quill-Auto-Text-Replacement?style=flat-square&label=download)](https://github.com/ajd1776/Quill-Auto-Text-Replacement/releases/latest)
![Platform](https://img.shields.io/badge/platform-macOS-blue?style=flat-square)
![Requires](https://img.shields.io/badge/requires-macOS_15%2B-orange?style=flat-square)
[![Licence](https://img.shields.io/github/license/ajd1776/Quill-Auto-Text-Replacement?style=flat-square)](LICENSE)

</div>

<p align="center">
  <img src="docs/media/hero.gif" width="820" alt="Typing in a draft: omw expands to on my way with no trailing space, and si opens the suggestion bubble to pick a signature">
</p>

<p align="center"><a href="docs/media/demo.mp4"><b>▶ Watch the 30-second demo</b></a> · <a href="docs/Quill-Manual.pdf"><b>Read the manual (PDF)</b></a></p>

Quill is a system-wide text expander that lives in the menu bar. Each shortcut is a *quill*: you type `eml` and get `name@example.com`, in any app. It does what macOS Text Replacements does, but in every app, with suggestions as you type, tokens and fill-in fields. Native SwiftUI, no dependencies, no account.

## Download

**[Download the latest version](https://github.com/ajd1776/Quill-Auto-Text-Replacement/releases/latest)**, open the `.dmg` and drag Quill into Applications.

Requires macOS 15 or later (Liquid Glass on macOS 26). Universal build for Apple Silicon and Intel.

> [!NOTE]
> Quill isn't notarised, so macOS blocks the first launch. Open System Settings › Privacy & Security, click **Open Anyway**, then allow Accessibility access when Quill asks. It needs that to see what you type and to type the replacement.

## Features

- **Works in every app.** Type a shortcut in a native, browser or Electron app and it becomes the full text, after a space, punctuation or Return, or as soon as you finish typing it.
- **Suggestion bubble.** Matching quills appear above your text. Space accepts an exact match, Tab the highlighted one, ↑ ↓ choose, Esc dismisses.
- **Tokens and fill-in fields.** `{date}`, `{date:FORMAT}`, `{time}`, `{clipboard}` and `{cursor}`, plus `{input:Name}`, which asks for a value first.
- **Menu bar panel.** Search, filter and switch quills, click one to paste it at your cursor, or pause Quill.
- **Groups.** Each has an icon, colour and on/off switch. Drag quills and groups to reorder them.
- **Options per quill.** Limit it to certain apps, match capitals (`EML` → ALL CAPS), choose when it expands and add notes.
- **Undo.** Press Delete straight after an expansion to get your shortcut back.
- **Import and starter packs.** Bring in your macOS Text Replacements, or add emoji shortcodes (`:fire:` → 🔥), typo fixes (`teh` → `the`) and date formats (`;dmy` → `18/11/2026`).
- **Firing Range.** A practice page where your quills expand for real but nothing is saved or counted.
- **Stats and History.** Keys and time saved, your streak, top apps and quills, and a searchable log of recent expansions.
- **12 effects.** Pop Badge, Typewriter, Confetti, Cyber and more. Set one per quill or combine several, with Reduce Motion respected.
- **Keyboard and automation.** <kbd>⌘</kbd> <kbd>K</kbd> command palette, global hotkeys, `quill://` links and Shortcuts app actions.
- **Private and local.** One JSON file on your Mac, with daily backups. Quill never sees password fields, and its only network request is a daily update check against GitHub Releases.

The [user manual](docs/Quill-Manual.pdf) covers every feature and setting.

### See it in action

| Suggestion bubble | Fill-in form |
| --- | --- |
| <img src="docs/media/bubble.gif" alt="Typing si shows sig and sigw in a bubble above the text; the arrow key picks sigw and Tab inserts the signature"> | <img src="docs/media/fillin.gif" alt="Typing thx opens a form for Name and Order, then inserts the finished message with confetti"> |

<p align="center"><img src="docs/media/tour.gif" width="820" alt="The Quill window: selecting eml with its note under the title, switching a quill off and on in its row, collapsing the Shop group, the Edit sheet for thx with its text and notes, then Stats and the Firing Range from the tab bar"></p>

| Menu bar panel | Effects, combined |
| --- | --- |
| <img src="docs/media/panel.gif" width="320" alt="The menu bar panel: searching for sig, then filtering by the Shop group, with the tab bar and Quit along the bottom"> | <img src="docs/media/effects.gif" alt="Three expansions: Cyber, then Confetti, then Pop Badge and Sparkle combined"> |

## Screenshots

| Quills and editor | Edit sheet |
| --- | --- |
| ![The sidebar with collapsible groups and on/off switches, and the editor open for thx with its coloured option pills](docs/screenshots/snippets.png) | ![The Edit sheet: shortcut, group, text, notes, colours and a searchable icon browser](docs/screenshots/appearance.png) |

| Stats | Firing Range |
| --- | --- |
| ![Stats: keys saved, expansions, streak, a 14-day chart, busiest hours and top apps](docs/screenshots/stats.png) | ![The Firing Range: a practice area, hit counter and a cheat sheet of quills](docs/screenshots/range.png) |

| Settings | History |
| --- | --- |
| ![Settings with the General tab: launch at login, menu bar icon, the space after a quill and updates](docs/screenshots/settings.png) | ![History listing recent expansions by day with app and time](docs/screenshots/history.png) |

| Command palette | Starter packs |
| --- | --- |
| ![Command palette searching actions and quills](docs/screenshots/palette.png) | ![Starter pack gallery with emoji, typo and date packs](docs/screenshots/packs.png) |

## How to use it

1. Open Quill and allow Accessibility access.
2. Click **New** in the tab bar, type a shortcut such as `eml` and the text it should become, then pick a colour and icon.
3. Type `eml` followed by a space in any app.

| Shortcut | Action |
| --- | --- |
| <kbd>⌘</kbd> <kbd>N</kbd> | New quill |
| <kbd>⇧</kbd> <kbd>⌘</kbd> <kbd>N</kbd> | New group |
| <kbd>⌘</kbd> <kbd>K</kbd> | Command palette |
| <kbd>⌘</kbd> <kbd>0</kbd> | Stats |
| <kbd>⌘</kbd> <kbd>Y</kbd> | History |
| <kbd>⌘</kbd> <kbd>R</kbd> | Firing Range |
| <kbd>⇧</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Turn expansion on or off |
| <kbd>⌘</kbd> <kbd>,</kbd> | Settings window |

Set global hotkeys for on/off and the search panel in Settings › Shortcuts. The [manual](docs/Quill-Manual.pdf) lists every shortcut and link.

## FAQ

<details>
<summary><b>Why does it need Accessibility access?</b></summary>

To see the shortcut you type (a keyboard event tap), to type the replacement, and to find the cursor so the bubble and effects sit above your text. What you type never leaves your Mac, and macOS never sends password fields to Quill.

</details>

<details>
<summary><b>Where are my quills stored?</b></summary>

In `~/Library/Application Support/Quill/snippets.json`, with daily backups next to it. Settings › Backup can export and import it, and show the backups in Finder.

</details>

<details>
<summary><b>The bubble or effect appears in the wrong place in one app.</b></summary>

Quill asks the app where the cursor is. Some apps don't say; there the bubble is skipped rather than drawn in the wrong place. Expansion itself still works.

</details>

<details>
<summary><b>I rebuilt from source and expansion stopped working.</b></summary>

An ad-hoc signed build counts as a new app to macOS, so allow Accessibility access again. Signing with your own team (below) keeps the permission across rebuilds.

</details>

## Building from source

```bash
git clone https://github.com/ajd1776/Quill-Auto-Text-Replacement.git
```

```bash
cd Quill-Auto-Text-Replacement && Tools/install.sh
```

Builds a Release, copies it to `/Applications` and opens it. Needs Xcode 26. No Apple account is needed; without a Team ID the build is signed ad hoc. To keep the Accessibility grant across rebuilds, sign with your free Apple Development team:

```bash
echo 'DEVELOPMENT_TEAM = YOUR_TEAM_ID' > Config/Signing.xcconfig
```

<details>
<summary><b>Development notes</b></summary>

```bash
xcodebuild -project Quill.xcodeproj -scheme Quill -configuration Debug \
  -derivedDataPath build.noindex CODE_SIGN_IDENTITY=- build
```

```bash
xcodebuild test -project Quill.xcodeproj -scheme Quill -destination 'platform=macOS' -derivedDataPath build.noindex
```

Runs the unit tests (`QuillTests`: tokens, case matching, store, moves and ordering, colours, stats, history filters, pages and links, the engine self-test) and the UI tests (`QuillUITests`: the tab bar, switches, collapsing, drag to reorder, the Edit sheet, the editor, search, Settings, the Firing Range and the welcome tour). The UI tests drive the mouse and keyboard for about three minutes. Both use the in-memory demo library, never your real quills, and Debug builds use their own bundle ID (`dev.quill.Quill.debug`), so testing doesn't touch the installed app's settings.

Debug-only launch arguments:

- `-QuillSelfTest`: engine and model self-test.
- `-QuillDemoData`: in-memory sample library, never saved.
- `-QuillDemo <view>`: opens `library`, `stats`, `history`, `range`, `editor`, `editquill`, `appearance`, `newsnippet`, `panel`, `palette`, `welcome` (with `-QuillWelcomeStep 0`–`4`), `settings`, a settings pane by name, `bubble`, `fillin`, or plays an effect by name.
- `-QuillDemo stage:<scene>`: plays a scripted scene for the README recordings: `hero`, `bubble`, `fillin`, `effects`, `panel` or `tour`. It prints the screen area to record.
- `-QuillUpdateCheck`: one live update check, then quits. `-QuillFakeUpdate` simulates an available update.

How it works:

- A session `CGEventTap` watches key-downs, keeps a short buffer and matches shortcuts at word boundaries.
- Replacement sends synthetic backspaces, then Unicode key events (paste with clipboard restore above 160 characters). Quill tags its own events and ignores them.
- The cursor position comes from the Accessibility API (`AXBoundsForRange`, or `AXBoundsForTextMarkerRange` for Chromium and Electron), queried off the main thread.

| Path | Contents |
| --- | --- |
| `Quill/App` | Entry point, app state, commands, menu bar icons, App Intents |
| `Quill/Engine` | Event tap, matching, key emitter |
| `Quill/Suggestions` | Suggestion bubble, fill-in form |
| `Quill/Overlays` | Cursor locator, effect overlays |
| `Quill/Model` | Quills (`Snippet` in code), groups, store, token renderer, stats |
| `Quill/Views` | Pages, tab bar, editor, Firing Range, menu bar panel, settings |
| `Quill/Search` | Floating search panel |
| `Quill/Hotkeys` | Global hotkeys and recorder |
| `Quill/Import` | macOS Text Replacements reader |
| `Quill/Debug` | Self-test, demo data, scripted demo scenes |
| `QuillTests` | Unit tests |
| `QuillUITests` | UI tests |
| `Config` | `Base.xcconfig`, Info.plist additions |
| `Tools` | Install script, manual builder, icon generators (`app-icon.swift` draws the app icon) |
| `docs/manual` | Source for the PDF manual. `Tools/build-manual.sh` rebuilds it (needs Google Chrome) |

</details>

## Contributing

Bug reports and pull requests are welcome.

## Licence

MIT, see [LICENSE](LICENSE).
