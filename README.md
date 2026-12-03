<div align="center">

# GravityEdit

**Fast, Zero-Bloat Native Text & Code Editor (Notepad++ & BBEdit Style) — Built Natively for macOS and Googlebook OS & Android**

[![Latest Release](https://img.shields.io/github/v/release/petrosvassiliou/GravityEdit?style=for-the-badge&color=26469C&label=Latest%20Release)](https://github.com/petrosvassiliou/GravityEdit/releases/latest)
[![macOS CI](https://img.shields.io/github/actions/workflow/status/petrosvassiliou/GravityEdit/macos-ci.yml?branch=main&style=for-the-badge&logo=apple&label=macOS%20CI)](https://github.com/petrosvassiliou/GravityEdit/actions/workflows/macos-ci.yml)
[![Android CI](https://img.shields.io/github/actions/workflow/status/petrosvassiliou/GravityEdit/android-ci.yml?branch=main&style=for-the-badge&logo=android&label=Android%20CI)](https://github.com/petrosvassiliou/GravityEdit/actions/workflows/android-ci.yml)
[![Swift + AppKit](https://img.shields.io/badge/macOS-Liquid%20Glass%20(SwiftUI%2026)-007AFF?style=for-the-badge&logo=swift&logoColor=white)](#macos-edition-apple-liquid-glass--sparkle-2-auto-updates)
[![Compose M3](https://img.shields.io/badge/Android-Material%203%20Expressive-4285F4?style=for-the-badge&logo=jetpackcompose&logoColor=white)](#android--googlebook-os-edition-material-3-expressive)

<p align="center">
  <a href="https://github.com/petrosvassiliou/GravityEdit/releases/latest"><strong>⬇ Download macOS DMG &amp; Android APK (v1.8.1)</strong></a>
  &nbsp;•&nbsp;
  <a href="#macos-edition-apple-liquid-glass--sparkle-2-auto-updates">macOS Liquid Glass</a>
  &nbsp;•&nbsp;
  <a href="#screenshots">Screenshots</a>
  &nbsp;•&nbsp;
  <a href="#key-features">Key Features</a>
  &nbsp;•&nbsp;
  <a href="#keyboard-shortcuts">Shortcuts</a>
  &nbsp;•&nbsp;
  <a href="#building-from-source">Build from Source</a>
</p>

</div>

---

## Overview

**GravityEdit** combines the everyday speed and ergonomics of **Notepad++** and **BBEdit** (*instant `Untitled.txt` tabs, hot-exit unsaved tab persistence, industrial PCRE regex, bookmark-line log filtering, column block editing, and deterministic text pipelines*) with multi-language syntax highlighting (`Plain Text`, `Log Files`, `Markdown`, `INI/TOML/Conf`, `JSON`, `YAML`, `XML`, `SQL`, `JavaScript/TypeScript`, `Python`, `C/C++/C#`, `Swift`, `Kotlin`, `Shell`) and context-aware **PowerShell** tooling:

1. **GravityEdit for macOS (`com.gravityedit.mac`)** — 100% native **Swift, SwiftUI, and AppKit (`NSTextView` + `NSRulerView`)** engineered for **macOS 26 Tahoe Liquid Glass** (with graceful vibrancy fallback on macOS 15 Sequoia), full Apple Human Interface Guidelines compliance, native Menu Bar commands, and **in-app automatic updates** powered by **Sparkle 2 + CryptoKit SHA-256**.
2. **GravityEdit for Googlebook OS & Android (`com.gravityedit.app`)** — 100% native **Kotlin & Jetpack Compose (Material 3 Expressive)** with adaptive freeform desktop/tablet/mobile layouts and **Google Play Protect–compliant (`0` sensitive permissions)** update verification.

---

## macOS Edition (Apple Liquid Glass & Sparkle 2 Auto-Updates)

### Apple Liquid Glass & Human Interface Guidelines Architecture
- **Navigation-Only Liquid Glass Layer:** Uses SwiftUI 26 `GlassEffectContainer`, `.glassEffect(.regular, in:)`, `.glassEffectID(_:in:)`, `.buttonStyle(.glass)`, and `.buttonStyle(.glassProminent)` on the floating `NavigationSplitView` sidebar, unified window toolbar, morphing document tab capsules, bottom status pills, Command Palette (`⇧⌘P`), and inline PowerShell completion card — while keeping the **AppKit `NSTextView` code canvas strictly opaque and high-contrast** (`Daylight Crisp`, `Tahoe Midnight`, `Pitch-Black Pro`) per Apple HIG (*"Never use Liquid Glass in the content layer"*).
- **Full Accessibility Compliance:** Automatically adapts to macOS `Reduce Transparency`, `Reduce Motion`, and `Increase Contrast` system settings.
- **Native macOS Menu Bar & Keyboard Equivalents:** Complete macOS Menu Bar (`GravityEdit` → `About`, `Settings…` `⌘,`, `Check for Updates…` `⌥⌘U`; `File`; `Edit`; `Search`; **`Text` exposing all 14 BBEdit transformations directly in the menu bar**; `View`; `Tools`; `Help`), native `NSOpenPanel` / `NSSavePanel`, Dock drag-and-drop file/folder opening, and unsaved-document close/quit confirmation (`NSAlert`).
- **In-App Automatic Updates:** Integrates **Sparkle 2 (`SPUStandardUpdaterController` + `appcast.xml`)** alongside a built-in **Liquid Glass Software Update sheet** (accessible from the menu bar or by clicking the bottom-left **`v1.4.0`** pill) that checks `petrosvassiliou/GravityEdit` releases in the background, verifies `.app.zip` archives against published **SHA-256** manifests via Apple `CryptoKit`, atomically swaps `GravityEdit.app`, and relaunches automatically.

---

## What's New in v1.5.0

- **Git Workbench & Live Gutter Diff Bars:**
  - Real-time green (`added`), orange (`modified`), and red (`deleted`) vertical bars rendered in the line-number gutter comparing against Git `HEAD` or the last-saved baseline.
  - Interactive **Git Branch & Dirty Status Pill** in the bottom status bar supporting 1-click **Compare with `HEAD`**, **Stage Active File (`git add`)**, and **Revert to `HEAD`**.
- **PowerShell `Show-Command` Builder (`⇧⌘I`), `F1` Quick Help & Pester Runner (`⌃⇧T`):**
  - **Parameter Form Builder (`⇧⌘I` / `Ctrl+Shift+I`):** Parses script and function `param(...)` attributes (`[Parameter(Mandatory)]`, `[ValidateSet(...)]`, `[switch]`, types, defaults, and `.SYNOPSIS` help) into a visual form that synthesizes and runs or inserts clean PowerShell invocations.
  - **`F1` Cmdlet & Comment-Based Quick Help:** Instant offline & AST help inspector for 40+ PowerShell cmdlets, aliases, and `<# .SYNOPSIS #>` script functions, plus live `pwsh Get-Help` lookup on macOS.
  - **Pester Unit Test Runner (`⌃⇧T` / `Ctrl+Alt+T`):** Discovers `Describe` / `Context` / `It` test blocks and executes `Should` assertions with pass/fail badges and 1-click line jumps.
- **Structured CSV / JSON Data Grid (`⌃⇧G`) & Live Markdown / HTML Split Preview (`⌃⌘P`):**
  - **Two-Way Data Grid (`⌃⇧G` / `Ctrl+Shift+G`):** Inspect, sort, filter, edit cells, and add/delete rows in RFC-4180 `,` / `;` / `\t` / `|` tables and JSON object arrays (`[...]`) with live sync back to text.
  - **Offline Split Preview (`⌃⌘P` / `Ctrl+Alt+P`):** Side-by-side GitHub-Flavored Markdown (headings, tables, fenced code, task lists, blockquotes) and HTML5 preview hardened with a strict zero-network Content-Security-Policy.
- **BBEdit-Style Remote SFTP / SSH Open & Save (`⌥⌘K` / `Ctrl+Shift+K`):**
  - Browse remote SSH servers using system SSH Agent / `~/.ssh/config` / identity keys on macOS and pure-JVM SSH2 (`mwiede/jsch`, zero extra Android permissions) on Googlebook OS & Android — and press `⌘S` / `Ctrl+S` to save directly back over SFTP.
- **Homebrew Cask & Apple Notarization Pipeline:**
  - Install `GravityEdit.app` + the `gravity` CLI in one step via `brew tap` + `brew install --cask gravityedit`, backed by `Casks/gravityedit.rb` and conditional Apple `notarytool` / `stapler` CI hooks (see [RELEASE_SIGNING_AND_HOMEBREW.md](docs/RELEASE_SIGNING_AND_HOMEBREW.md)).

### Previous Highlights (`v1.4.0`)

- **Integrated PowerShell Runner & BBEdit-Style Shell Worksheet (`⌘R` • `F8` • `⌃Return`):**
  - Execute active `.ps1` / `.sh` / `.py` scripts (`⌘R` / `Ctrl+R`) or selected lines (`F8`) directly into a collapsible **Output Drawer** with `Output`, `Warning`, `Verbose`, and `Error` stream filtering and **clickable `Ln:Col` stack-trace jumps** back into the editor (backed by local `pwsh` on macOS plus a built-in zero-dependency PowerShell Worksheet evaluator across macOS & Android/Googlebook OS).
  - **BBEdit Worksheet Mode (`⌃Return` / `Ctrl+Enter`):** Evaluate any PowerShell expression or pipeline inline and insert formatted output directly beneath the selection.
- **Signature BBEdit Power Features:**
  - **Multi-File Regex Replace Dry-Run Preview:** Preview line-by-line before/after diffs across directories and selectively check/uncheck files before committing batch replacements.
  - **Saved Text Factory Presets & Mounted-Folder Batch Scope:** Load built-in or user-saved multi-step presets, reorder pipeline steps, and execute Text Factory pipelines across an entire mounted folder.
  - **Column / Rectangular Block Editing & Gutter Line Bookmarks:** Hold `Option` (`⌥`)-drag on macOS for multi-line rectangular typing/deletion or open **Column / Block Edit** (`⌃⇧B` / `Ctrl+Shift+B`) to insert, replace, delete, or sequentially number columns — plus 1-click gutter **Line Bookmarks** (`⌘F2` / `F2` / `⇧F2`).
- **Huge-File Fast Viewport Highlighting (`256 KB – 50 MB+`) & Live Disk Watcher:**
  - **Viewport-Windowed Syntax Coloring:** Automatically switches large `.log`, `.json`, `.csv`, and `.ps1` files to non-contiguous layout + visible-scroll-window syntax highlighting (`⚡ Fast Viewport`) so scrolling stays locked at 120 Hz.
  - **External Disk Change Watcher & Live Log Tail (`⌃⌘L`):** Auto-reloads clean files modified on disk, surfaces a non-destructive conflict banner (`Reload from Disk` / `Keep My Edits`) when dirty, and supports real-time **Live Tail** log following.
- **Full Workspace Session Restore, Recent Files & `gravity` CLI Pipe Helper:**
  - Restores open tabs, unsaved buffers, cursor/selection offsets, bookmarks, split-view layout, security-scoped mounted folders, and **File → Open Recent** across launches.
  - Bundles the native **`gravity` CLI executable** (`GravityEdit.app/Contents/MacOS/gravity`) supporting `gravity script.ps1:42`, `gravity --diff left.ps1 right.ps1`, and stdin piping (`pwsh -c "Get-Process" | gravity`).

### Previous Highlights (`v1.3.4` – `v1.3.2`)
- **Sub-Millisecond (`0 ms`) Instant Tab & Document Switching (`v1.3.4`):**
  - Eliminated the `~500 ms` `NSEvent.doubleClickInterval` (macOS) and `300 ms` `doubleTapTimeoutMillis` (Android) single-click disambiguation wait on Document Tab capsules by firing tab selection immediately (`0.0 ms`) on click while preserving double-click inline rename.
  - Added a warm per-document AppKit `GravityEditorDeckView` pool on macOS so switching between open documents swaps visibility in `< 0.1 ms` with zero re-tokenization, zero `NSLayoutManager` re-layout, preserved scroll positions, and preserved per-tab `⌘Z` / `⇧⌘Z` Undo history — plus `O(1)` cached `lineCount`/`wordCount` and per-document AST/Fold/Linter caches across both platforms.
  - Refined active Liquid Glass tab capsule contrast so file-type icons remain sharp in both Light and Dark modes.
- **Cross-Platform End-to-End Smoke Audit & Polish (`v1.3.3`):**
  - **macOS Native Undo/Redo (`⌘Z` / `⇧⌘Z`) & Selection Continuity:** Registered all programmatic edits onto `NSTextView`'s `NSUndoManager` while preserving selection spans, scratchpad persistence, and unsaved-quit guards during in-app updates.
  - **Complete 14-Item BBEdit `Text` Menu, Sheet & Keyboard Navigation Polish:** Exposed all **14 of 14** BBEdit operations directly in the macOS `Text` menu bar, added `Scope` (`Selection` / `Active Document` / `All Open Documents`) to Text Factory, added `Swap` + character-level diff highlights to Side-by-Side Diff, and added `↑` / `↓` / `Return` / `Escape` navigation to Command Palette (`⇧⌘P`).
  - **PowerShell Alias Boundary & Formatter Hardening:** Enforced pipeline/command boundary matching on `%` and `?` in Canonize so `"100%"`, `"$?"`, and URLs are never corrupted, and prioritized `.powershell` language over `[`...`]` JSON heuristics in `Format / Prettify`.
  - **Android & Googlebook OS Hardening:** Filtered multi-platform GitHub release assets strictly for `.apk`, synchronized file extensions when switching syntax language, added `Swap (⇄)` + horizontal scrolling to Side-by-Side Diff, added custom clipping deletion, and accelerated Myers Diff on 1,000+ line files via common prefix/suffix trimming.
- **macOS Liquid Glass UI & TextKit 1 Code Canvas (`v1.3.2`):** Finite `1.0e7` TextKit 1 canvas geometry, right-aligned detail-column titlebar with `40pt` Liquid Glass tab bar, and unclipped split-view toolbar capsules.
- **Enhanced PowerShell Function & Procedural Script Navigator (`Funktionsnavigator`):** Extracts multi-line `param(...)` parameter signatures on advanced functions, Unicode/German umlaut names, `$Var = { ... }` scriptblocks (`$sb`), `prm`, `pipe`, `# === ... ===` / box / `# Step N:` section headers (`#sec`), and automatic procedural landmarks (`var`, `tbl`, `blk`) for linear admin scripts without `function` blocks.

---

## Screenshots

### 1. Googlebook OS / Tablet Desktop Workbench (Material 3 Expressive)
Full desktop layout featuring the Expressive `NavigationRail`, drag-resizable **Open Documents & SAF Disk Browser** sidebar, tonal action clusters, **Connected Split-Mode Button Group** (`Single | Vertical | Horizontal`), **Morphing Pill Tab Bar**, **80-column page guide**, **PowerShell Inline Completion (`Tab`)**, and full-width **Expressive Status Bar**.

![GravityEdit Desktop PowerShell Workbench](docs/screenshots/01-desktop-powershell-workbench.png)

---

### 2. Adaptive Mobile AMOLED (`#000000`) & `28dp` Expressive File Type Selector

<table>
  <tr>
    <td width="34%" valign="top">
      <h4 align="center">Android Mobile AMOLED Mode</h4>
      <p align="center">
        <img src="docs/screenshots/02-android-mobile-amoled.png" alt="GravityEdit Android Mobile AMOLED Mode" width="100%" />
      </p>
      <p>
        True <code>#000000</code> Pitch-Black OLED theme, Expressive morphing pill tabs with trailing <code>+</code> button, <code>⋮</code> overflow menu, <strong>Sticky PowerShell Auxiliary Symbol Row</strong>, and bottom-left version pill.
      </p>
    </td>
    <td width="66%" valign="top">
      <h4 align="center">New File Dialog &amp; Stem-Only Rename</h4>
      <p align="center">
        <img src="docs/screenshots/03-new-document-filetype-selector.png" alt="GravityEdit New Document File Type Selector" width="100%" />
      </p>
      <p>
        Create Plain Text (<code>.txt</code>), PowerShell (<code>.ps1</code> / <code>.psm1</code> / <code>.psd1</code>), Swift (<code>.swift</code>), Markdown, JSON, YAML, XML, Kotlin, Python, Shell, or HTML/CSS documents with explicit encoding, line endings, and starter templates.
      </p>
    </td>
  </tr>
</table>

---

### 3. Split-View Workspace, Side-by-Side Myers Diff & 14-Step BBEdit Text Factory

![Material 3 Expressive Split View and Overflow Menu](docs/screenshots/07-expressive-split-and-overflow-menu.png)

![Side-by-Side Myers Diff and BBEdit Text Factory](docs/screenshots/04-bbedit-text-factory-and-diff.png)

---

### 4. Live `PSScriptAnalyzer` Diagnostics & Auto-Update Center

<table>
  <tr>
    <td width="50%" valign="top">
      <h4 align="center">Live PSScriptAnalyzer Linter &amp; Quick Fixes</h4>
      <p align="center">
        <img src="docs/screenshots/05-psscriptanalyzer-diagnostics.png" alt="PSScriptAnalyzer Live Diagnostics" width="100%" />
      </p>
      <p>
        Real-time PowerShell static analysis catching unapproved verbs, interactive shell aliases across pipelines and subexpressions (<code>gci | where</code>), plaintext credentials, and empty <code>catch {}</code> blocks — with one-click <strong>Quick Fixes</strong> and <strong>Fix All</strong>.
      </p>
    </td>
    <td width="50%" valign="top">
      <h4 align="center">Cryptographically Verified Software Updates</h4>
      <p align="center">
        <img src="docs/screenshots/06-play-protect-auto-update.png" alt="GravityEdit Auto-Update Center" width="100%" />
      </p>
      <p>
        Accessible anytime by clicking the bottom-left <code>v1.4.0</code> pill. Uses Sparkle 2 + CryptoKit SHA-256 in-app bundle updates on macOS, and Play Protect–clean trusted browser/Play Store routing on Android.
      </p>
    </td>
  </tr>
</table>

---

## Key Features (1:1 Parity Across macOS & Android / Googlebook OS)

1. **First-Class PowerShell Engine (`PowerShellEngine.swift` / `PowerShellEngine.kt`):**
   - Full PowerShell syntax tokenizer (`ApprovedVerbs`, aliases, `$env:`/`$script:`/`$_` variables, `-Parameters`, `-Operators`, `"$(...)"` interpolation, `@"..."@` here-strings, `<# .SYNOPSIS #>` help tags).
   - Code Folding (`function`, `filter`, `workflow`, `class`, `$Var = { ... }`, `@(`/`@{`, control blocks, `#region`, `<#...#>`).
   - AST & Procedural Function Navigator (`fn`, `flt`, `wf`, `cls`, `cfg`, `$sb`, `prm`, `pipe`, `#sec`, `#reg`, `var`, `tbl`, `blk`) + Swift, Python, Kotlin, Shell/Zsh, and Markdown outlines.
   - Inline Auto-Completion (`Tab` / `⌥Space`) and live `PSScriptAnalyzer` linter with 1-click Quick Fixes & Fix All.
2. **All 14 BBEdit Text Factory Transformations (`TextTransformEngine`):**
   - Zap Gremlins • Process Duplicate Lines • Sort Lines (Ascending/Descending/Numeric/Regex) • Prefix/Suffix Lines • Change Case (`UPPER`, `lower`, `Title Case`, `Sentence case`, `camelCase`, `snake_case`, `iNVERT`) • Strip Trailing Whitespace • Entab/Detab • Hard Wrap & Unwrap • Add/Remove Line Numbers • Educate/Straighten Quotes • Canonize Batch Replace Table • Process Lines Containing • Convert Line Endings (`LF`/`CRLF`/`CR`) • Format/Prettify PowerShell, JSON & XML (+ Base64 & URL Encode/Decode).
3. **Industrial PCRE Find & Replace, Multi-File Search, Regex Playground & Extract Matches.**
4. **Side-by-Side Myers Diff with Intra-Line Highlights & Directional (`←` / `→`) Hunk Merging.**
5. **Clippings Library (`#SELECTION#`, `#INSERTION#`, `#SELSTART#`..`#SELEND#`, `#DATE#`, `#TIME#`, `#FILENAME#`, `#USERNAME#`), Persistent Scratchpad & Full 6-Language Runtime Localization:**
   - **English (`EN` / `en`)**, **Deutsch (`DE` / `de`)**, **Español (`ES` / `es`)**, **Italiano (`IT` / `it`)**, **Français (`FR` / `fr`)**, and **Ελληνικά (`GR` / `el`)** + System Default auto-detection across macOS (`.lproj` bundles, Menu Bar, Status Bar globe pill, Settings `⌘,`, Command Palette `⇧⌘P`) and Android / Googlebook OS (`AppCompatDelegate.setApplicationLocales`, `locales_config.xml`).

---

## Keyboard Shortcuts

| Action | macOS Shortcut | Googlebook OS / Android Shortcut |
| :--- | :--- | :--- |
| Command Palette | `⇧⌘P` | `Ctrl + P` / `Ctrl + Shift + P` |
| New Document | `⌘N` (`⇧⌘N` Quick `.ps1`) | `Ctrl + N` |
| Open File / Mount Folder | `⌘O` / `⇧⌘O` | `Ctrl + O` |
| Save / Save As | `⌘S` / `⇧⌘S` | `Ctrl + S` / `Ctrl + Shift + S` |
| Close Active Tab | `⌘W` | `Ctrl + W` |
| Find & Replace / Multi-File Search | `⌘F` / `⇧⌘F` | `Ctrl + F` / `Ctrl + Shift + F` |
| Open BBEdit Text Factory | `⇧⌘T` | `Ctrl + Shift + T` |
| Format / Prettify Document | `⌃⌥F` | `Alt + Shift + F` |
| Compare Documents (Myers Diff) | `⌃⌘D` | `Ctrl + Alt + D` |
| Go to Line / Jump to Function | `⌃L` / `⌘J` | `Ctrl + G` / `Ctrl + J` |
| Duplicate Line / Select Line | `⌘D` / `⌘L` | `Ctrl + D` / `Ctrl + L` |
| Toggle Comment / Indent / Outdent | `⌘/` • `⌘]` • `⌘[` | `Ctrl + /` • `Tab` • `Shift + Tab` |
| Split View (Single / Vertical / Horizontal) | `⌥⌘1` • `⌥⌘2` • `⌥⌘3` | Connected Split Toolbar |
| Run Script / Run Selection | `⌘R` / `F8` | `Ctrl + R` / `F8` |
| Evaluate Inline (BBEdit Worksheet) | `⌃Return` | `Ctrl + Enter` |
| PowerShell Show-Command Builder | `⇧⌘I` | `Ctrl + Shift + I` |
| PowerShell Cmdlet Quick Help | `F1` | `F1` |
| Run Pester Unit Tests | `⌃⇧T` | `Ctrl + Alt + T` |
| Toggle CSV / JSON Data Grid | `⌃⇧G` | `Ctrl + Shift + G` |
| Toggle Live Markdown / HTML Preview | `⌃⌘P` | `Ctrl + Alt + P` |
| Open Remote via SFTP / SSH | `⌥⌘K` | `Ctrl + Shift + K` |
| Column / Rectangular Block Edit | `⌃⇧B` (or `⌥`-drag) | `Ctrl + Shift + B` |
| Toggle / Next / Prev Bookmark | `⌘F2` • `F2` • `⇧F2` | `Ctrl + F2` • `F2` • `Shift + F2` |
| Live Log Tail Mode | `⌃⌘L` | Overflow → Live Log Tail |
| Check for Software Updates | `⌥⌘U` (or `v1.8.1` button) | Tap `v1.8.1` button |
| Settings | `⌘,` | Sidebar / Overflow Settings |

---

## Repository Structure

```text
GravityEdit/
├── macos/                                     # Native macOS Edition (SwiftUI Liquid Glass + AppKit + Sparkle 2)
│   ├── Package.swift                          # SwiftPM manifest (GravityEditCore, GravityEditMac, Tests)
│   ├── Sources/
│   │   ├── GravityEditCore/                   # Cross-module engines (PowerShell, Regex, TextFactory, Diff, Clippings, AutoUpdate, L10n)
│   │   └── GravityEditMac/                    # LiquidGlassDesignSystem, SparkleUpdateManager, NSTextView editor, Views & Menu Commands
│   ├── Tests/GravityEditCoreTests/            # XCTest suite
│   └── scripts/                               # generate_icon.swift & package_app.sh (.app, .dmg, .app.zip, appcast.xml)
├── app/                                       # Native Android & Googlebook OS Edition (Kotlin + Compose Material 3 Expressive)
└── .github/workflows/
    ├── macos-ci.yml                           # Xcode 26 (macos-26) XCTest + Universal .dmg/.app.zip/appcast release pipeline
    └── android-ci.yml                         # JDK 17 JUnit + Signed v1/v2/v3 APK release pipeline
```

---

## Installation

### macOS (macOS 26 Tahoe Liquid Glass & macOS 15 Sequoia+)

**Option A — Homebrew Cask (installs `GravityEdit.app` + `gravity` CLI automatically):**
```bash
brew tap petrosvassiliou/gravityedit https://github.com/petrosvassiliou/GravityEdit
brew install --cask gravityedit
```

**Option B — Direct DMG Download:**
1. Download **`GravityEdit-macOS-v1.8.1.dmg`** from [**GitHub Releases**](https://github.com/petrosvassiliou/GravityEdit/releases/latest).
2. Open the disk image and drag **`GravityEdit.app`** to **`/Applications`**.
3. *(Optional CLI Helper)* Symlink the bundled `gravity` tool (`sudo ln -sf "/Applications/GravityEdit.app/Contents/MacOS/gravity" /usr/local/bin/gravity`) to open `gravity script.ps1:42`, `--diff`, or pipe stdin (`pwsh -c ... | gravity`).
4. *(First launch without Apple Notarization)* If macOS Gatekeeper prompts on an unsigned/ad-hoc GitHub build, Control-click **`GravityEdit.app`** → **Open** (or run `xattr -dr com.apple.quarantine /Applications/GravityEdit.app`). Subsequent updates can be installed directly inside the app via **GravityEdit → Check for Updates…** (`⌥⌘U`)!

### Android & Googlebook OS (Android 8.0+ / API 26+)
1. Download **`GravityEdit-v1.8.1.apk`** from [**GitHub Releases**](https://github.com/petrosvassiliou/GravityEdit/releases/latest) and open to install or upgrade in-place.

---

## Building from Source

### macOS (Xcode 26+ / Swift 6+)
```bash
cd macos

# Run the XCTest unit test suite
swift test

# Build & package GravityEdit.app (+ gravity CLI), .dmg, .app.zip, .sha256 & Sparkle appcast.xml
./scripts/package_app.sh 1.4.0
```

### Android & Googlebook OS (JDK 17 + Android SDK 35)
```bash
./gradlew testDebugUnitTest assembleRelease
```
