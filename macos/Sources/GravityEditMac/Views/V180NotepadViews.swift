import AppKit
import GravityEditCore
import SwiftUI

// MARK: - Shared Color Helpers for Style Tokens & Tab Color Tags

public extension TokenHighlightStyle {
    var swiftUIColor: Color {
        switch self {
        case .style1: return .yellow
        case .style2: return .cyan
        case .style3: return .green
        case .style4: return .pink
        case .style5: return .orange
        }
    }
}

public extension TabColorTag {
    var swiftUIColor: Color? {
        switch self {
        case .none: return nil
        case .red: return .red
        case .orange: return .orange
        case .yellow: return .yellow
        case .green: return .green
        case .blue: return .blue
        case .purple: return .purple
        }
    }

    func localizedLabel(in language: AppLanguage) -> String {
        switch (self, language.resolvedCode) {
        case (.none, _): return LocalizationCatalog.tr(.tabColorNone, language: language)
        case (.red, "de"): return "Rot"
        case (.orange, "de"): return "Orange"
        case (.yellow, "de"): return "Gelb"
        case (.green, "de"): return "Grün"
        case (.blue, "de"): return "Blau"
        case (.purple, "de"): return "Violett"
        case (.red, "es"): return "Rojo"
        case (.orange, "es"): return "Naranja"
        case (.yellow, "es"): return "Amarillo"
        case (.green, "es"): return "Verde"
        case (.blue, "es"): return "Azul"
        case (.purple, "es"): return "Morado"
        case (.red, "it"): return "Rosso"
        case (.orange, "it"): return "Arancione"
        case (.yellow, "it"): return "Giallo"
        case (.green, "it"): return "Verde"
        case (.blue, "it"): return "Blu"
        case (.purple, "it"): return "Viola"
        case (.red, "fr"): return "Rouge"
        case (.orange, "fr"): return "Orange"
        case (.yellow, "fr"): return "Jaune"
        case (.green, "fr"): return "Vert"
        case (.blue, "fr"): return "Bleu"
        case (.purple, "fr"): return "Violet"
        case (.red, "el"): return "Κόκκινο"
        case (.orange, "el"): return "Πορτοκαλί"
        case (.yellow, "el"): return "Κίτρινο"
        case (.green, "el"): return "Πράσινο"
        case (.blue, "el"): return "Μπλε"
        case (.purple, "el"): return "Μοβ"
        case (.red, _): return "Red"
        case (.orange, _): return "Orange"
        case (.yellow, _): return "Yellow"
        case (.green, _): return "Green"
        case (.blue, _): return "Blue"
        case (.purple, _): return "Purple"
        }
    }
}

// MARK: - 1. Compact Inline Find & Replace Bar (⌘F)

public struct InlineFindReplaceBarView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @FocusState private var isFindFocused: Bool

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    public var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Button {
                    vm.showInlineReplaceRow.toggle()
                } label: {
                    Image(systemName: vm.showInlineReplaceRow ? "chevron.down" : "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .frame(width: 16, height: 18)
                }
                .buttonStyle(.borderless)
                .help(vm.tr(.replaceLabel))

                Image(systemName: "magnifyingglass")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                TextField(vm.tr(.findPlaceholder), text: $vm.searchOptions.query)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.small)
                    .font(.system(size: 12, design: .monospaced))
                    .frame(minWidth: 160, maxWidth: 280)
                    .focused($isFindFocused)
                    .onSubmit {
                        vm.findNextMatch(forward: true)
                    }
                    .onChange(of: vm.searchOptions.query) { _, _ in
                        vm.evaluateDocumentSearch()
                    }
                    .onExitCommand {
                        vm.closeInlineFindBar()
                    }

                let count = vm.documentMatches.count
                let badge = count == 0
                    ? "0"
                    : "\(min(vm.activeMatchIndex + 1, count))/\(count)"
                Text(badge)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(count == 0 && !vm.searchOptions.query.isEmpty ? Color.secondary : Color.primary)
                    .frame(minWidth: 42, alignment: .trailing)

                Toggle("Aa", isOn: $vm.searchOptions.caseSensitive)
                    .toggleStyle(.button)
                    .controlSize(.small)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .help(vm.tr(.optCaseSensitive))
                    .onChange(of: vm.searchOptions.caseSensitive) { _, _ in vm.evaluateDocumentSearch() }

                Toggle(".*", isOn: $vm.searchOptions.grepRegex)
                    .toggleStyle(.button)
                    .controlSize(.small)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .help(vm.tr(.optGrepRegex))
                    .onChange(of: vm.searchOptions.grepRegex) { _, _ in vm.evaluateDocumentSearch() }

                Button {
                    vm.findNextMatch(forward: false)
                } label: {
                    Image(systemName: "chevron.up")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("\(vm.tr(.findPrevious)) (⇧⌘G)")

                Button {
                    vm.findNextMatch(forward: true)
                } label: {
                    Image(systemName: "chevron.down")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .help("\(vm.tr(.findNext)) (⌘G)")

                Divider().frame(height: 14)

                Button {
                    vm.bookmarkMatchingLinesInDocument()
                } label: {
                    Image(systemName: "bookmark.fill")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help(vm.tr(.bookmarkMatchingLines))

                Menu {
                    ForEach(TokenHighlightStyle.allCases) { style in
                        Button {
                            vm.markSelectionOrWordWithStyle(style)
                        } label: {
                            Label(vm.trf(.markStyleFormat, style.styleNumber), systemImage: "circle.fill")
                        }
                    }
                    Divider()
                    Button(vm.tr(.clearAllStyles)) {
                        vm.clearStyleMarks(nil)
                    }
                } label: {
                    Image(systemName: "highlighter")
                }
                .menuStyle(.borderedButton)
                .controlSize(.small)
                .fixedSize()
                .help(vm.tr(.styleTokensMenu))

                Button {
                    vm.findSheetInitialTab = .document
                    vm.showFindReplaceSheet = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("\(vm.tr(.advancedFindSheetMenu)) (⌥⌘F)")

                Spacer()

                Button {
                    vm.closeInlineFindBar()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .semibold))
                }
                .buttonStyle(.borderless)
                .keyboardShortcut(.cancelAction)
                .help(vm.tr(.close))
            }

            if vm.showInlineReplaceRow {
                HStack(spacing: 6) {
                    Spacer().frame(width: 22)
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    TextField(vm.tr(.replacePlaceholder), text: $vm.searchOptions.replacement)
                        .textFieldStyle(.roundedBorder)
                        .controlSize(.small)
                        .font(.system(size: 12, design: .monospaced))
                        .frame(minWidth: 160, maxWidth: 280)
                        .onSubmit {
                            vm.replaceCurrentMatch()
                        }

                    Button(vm.tr(.replaceOne)) {
                        vm.replaceCurrentMatch()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(vm.tr(.replaceAll)) {
                        vm.replaceAllInDocument()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(vm.tr(.replaceOpenTabsBtn)) {
                        vm.runOpenTabsReplaceAll()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Spacer()
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.bar)
        .onAppear {
            isFindFocused = true
        }
        .onChange(of: vm.inlineFindFocusNonce) { _, _ in
            isFindFocused = true
        }
    }
}

// MARK: - 2. Right-Edge Document Map / Minimap

public struct DocumentMapMinimapView: View {
    public let document: EditorDocument
    public let matches: [SearchMatch]
    public let gutterChangesByLine: [Int: GutterLineChangeKind]
    public let scrollTopFraction: Double
    public let scrollViewportSpan: Double
    public let isDark: Bool
    public let onJumpToFraction: (Double) -> Void

    public init(
        document: EditorDocument,
        matches: [SearchMatch],
        gutterChangesByLine: [Int: GutterLineChangeKind],
        scrollTopFraction: Double,
        scrollViewportSpan: Double,
        isDark: Bool,
        onJumpToFraction: @escaping (Double) -> Void
    ) {
        self.document = document
        self.matches = matches
        self.gutterChangesByLine = gutterChangesByLine
        self.scrollTopFraction = scrollTopFraction
        self.scrollViewportSpan = scrollViewportSpan
        self.isDark = isDark
        self.onJumpToFraction = onJumpToFraction
    }

    public var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let lines = document.lines
            let totalLines = max(1, lines.count)
            let matchLines = Set(matches.map(\.lineNumber))

            Canvas { context, canvasSize in
                let maxSampleRows = min(totalLines, max(40, Int(canvasSize.height / 2.6)))
                let rowStep = Double(totalLines) / Double(max(1, maxSampleRows))
                let barAreaWidth = max(20, canvasSize.width - 16)
                let baseLineColor = isDark
                    ? Color.white.opacity(0.24)
                    : Color.black.opacity(0.22)

                for sampleIdx in 0..<maxSampleRows {
                    let lineIdx = min(totalLines - 1, Int(Double(sampleIdx) * rowStep))
                    let oneBased = lineIdx + 1
                    let line = lines[lineIdx]
                    let y = (Double(sampleIdx) / Double(max(1, maxSampleRows))) * canvasSize.height

                    let trimmed = line.drop(while: { $0 == " " || $0 == "\t" })
                    let indentCols = min(24, line.count - trimmed.count)
                    let textCols = min(72, trimmed.count)

                    if textCols > 0 {
                        let xStart = 6.0 + (Double(indentCols) / 80.0) * Double(barAreaWidth)
                        let width = max(3.0, (Double(textCols) / 80.0) * Double(barAreaWidth))
                        let rect = CGRect(
                            x: min(Double(canvasSize.width - 10), xStart),
                            y: y,
                            width: min(Double(canvasSize.width - 8) - xStart, width),
                            height: 1.6
                        )
                        context.fill(Path(rect), with: .color(baseLineColor))
                    }

                    // Style Token marker
                    if !document.styledTokens.isEmpty {
                        for style in TokenHighlightStyle.allCases {
                            if let tokens = document.styledTokens[style],
                               tokens.contains(where: { !$0.isEmpty && line.localizedCaseInsensitiveContains($0) }) {
                                let tick = CGRect(x: Double(canvasSize.width - 7), y: y, width: 5, height: 2.5)
                                context.fill(Path(tick), with: .color(style.swiftUIColor))
                                break
                            }
                        }
                    }

                    // Search Match marker
                    if matchLines.contains(oneBased) {
                        let tick = CGRect(x: Double(canvasSize.width - 12), y: y, width: 4, height: 2.5)
                        context.fill(Path(tick), with: .color(.yellow))
                    }

                    // Bookmark marker
                    if document.bookmarkedLines.contains(oneBased) {
                        let tick = CGRect(x: 1, y: y, width: 4, height: 2.8)
                        context.fill(Path(tick), with: .color(.accentColor))
                    } else if let change = gutterChangesByLine[oneBased] {
                        let changeColor: Color = (change == .added) ? .green : .orange
                        let tick = CGRect(x: 1, y: y, width: 3, height: 2.4)
                        context.fill(Path(tick), with: .color(changeColor))
                    }
                }

                // Viewport lens
                let clampedSpan = min(1.0, max(0.06, scrollViewportSpan))
                let clampedTop = min(max(0.0, scrollTopFraction), max(0.0, 1.0 - clampedSpan * 0.5))
                let lensHeight = max(18.0, clampedSpan * canvasSize.height)
                let lensY = min(max(0.0, clampedTop * canvasSize.height), max(0.0, canvasSize.height - lensHeight))
                let lensRect = CGRect(x: 1, y: lensY, width: canvasSize.width - 2, height: lensHeight)
                let rounded = Path(roundedRect: lensRect, cornerRadius: 3)
                context.fill(rounded, with: .color(Color.accentColor.opacity(isDark ? 0.16 : 0.13)))
                context.stroke(rounded, with: .color(Color.accentColor.opacity(0.45)), lineWidth: 1)
            }
            .background(isDark ? Color.black.opacity(0.18) : Color.secondary.opacity(0.06))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard size.height > 1 else { return }
                        let frac = min(1.0, max(0.0, Double(value.location.y / size.height)))
                        onJumpToFraction(frac)
                    }
            )
        }
        .frame(width: 82)
    }
}

// MARK: - 3. Notepad++ Macro Recorder & Multi-Run Sheet

public struct MacroManagerSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var macroSaveName: String = ""
    @State private var repeatCount: Int = 5
    @State private var runUntilEndOfFile: Bool = false
    @State private var selectedQuickOpToAppend: MacroQuickOperation = .trimTrailingWhitespace
    @State private var selectedSavedMacroId: String = ""

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    private var selectedSavedMacro: RecordedMacro? {
        vm.allMacros.first(where: { $0.id == selectedSavedMacroId }) ?? vm.allMacros.first
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(vm.tr(.macroSheetTitle), systemImage: vm.isRecordingMacro ? "record.circle.fill" : "play.square.stack")
                    .font(.headline)
                    .foregroundStyle(vm.isRecordingMacro ? Color.red : Color.primary)
                if vm.isRecordingMacro {
                    Text("● \(vm.tr(.macroRecordingBadge))")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.red)
                }
                Spacer()
                Button(vm.isRecordingMacro ? vm.tr(.stopRecordingMacro) : vm.tr(.startRecordingMacro)) {
                    vm.toggleMacroRecording()
                }
                .buttonStyle(.borderedProminent)
                .tint(vm.isRecordingMacro ? .red : .accentColor)
            }

            HSplitView {
                // Left Pane: Current Recorded Macro Steps & Composer
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Recorded Steps (\(vm.recordedMacroActions.count))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if !vm.recordedMacroActions.isEmpty {
                            Button(vm.tr(.clear)) {
                                vm.recordedMacroActions.removeAll()
                            }
                            .buttonStyle(.borderless)
                            .controlSize(.small)
                        }
                    }

                    List {
                        ForEach(Array(vm.recordedMacroActions.enumerated()), id: \.element.id) { index, step in
                            HStack(spacing: 8) {
                                Text("\(index + 1).")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                Text(step.summaryLabel)
                                    .font(.system(size: 12))
                                    .lineLimit(1)
                                Spacer()
                                Button {
                                    vm.recordedMacroActions.removeAll { $0.id == step.id }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                    .frame(minHeight: 160)

                    HStack(spacing: 6) {
                        Picker("", selection: $selectedQuickOpToAppend) {
                            ForEach(MacroQuickOperation.allCases) { op in
                                Text(op.displayTitle).tag(op)
                            }
                        }
                        .labelsHidden()
                        .controlSize(.small)

                        Button(vm.tr(.addOperation)) {
                            vm.recordedMacroActions.append(.operation(selectedQuickOpToAppend))
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    HStack(spacing: 6) {
                        TextField("Macro name…", text: $macroSaveName)
                            .textFieldStyle(.roundedBorder)
                            .controlSize(.small)
                        Button(vm.tr(.save)) {
                            vm.saveCurrentRecordedMacro(name: macroSaveName)
                            macroSaveName = ""
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(macroSaveName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || vm.recordedMacroActions.isEmpty)
                    }
                }
                .padding(.trailing, 10)
                .frame(minWidth: 290)

                // Right Pane: Saved & Built-in Macros + Multi-Run Controls
                VStack(alignment: .leading, spacing: 10) {
                    Text(vm.tr(.presets))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    List(selection: $selectedSavedMacroId) {
                        ForEach(vm.allMacros) { macro in
                            HStack(spacing: 8) {
                                Image(systemName: macro.isBuiltIn ? "sparkles" : "bolt.circle")
                                    .foregroundStyle(macro.isBuiltIn ? Color.accentColor : Color.orange)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(macro.name)
                                        .font(.system(size: 12, weight: .medium))
                                    Text("\(macro.actions.count) steps")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button(vm.tr(.playRecordedMacro)) {
                                    vm.runMacro(macro, repeatCount: runUntilEndOfFile ? 1 : repeatCount, untilEndOfFile: runUntilEndOfFile)
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)

                                if !macro.isBuiltIn {
                                    Button(role: .destructive) {
                                        vm.deleteCustomMacro(id: macro.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .tag(macro.id)
                        }
                    }
                    .frame(minHeight: 170)

                    GroupBox {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(vm.tr(.macroRepeatCountLabel))
                                    .font(.caption.weight(.semibold))
                                Stepper(value: $repeatCount, in: 1...2000) {
                                    Text("\(repeatCount)×")
                                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                }
                                .disabled(runUntilEndOfFile)
                            }
                            Toggle(vm.tr(.macroRunUntilEof), isOn: $runUntilEndOfFile)
                                .toggleStyle(.checkbox)
                                .controlSize(.small)

                            HStack(spacing: 8) {
                                Button(vm.tr(.playRecordedMacro)) {
                                    if !vm.recordedMacroActions.isEmpty {
                                        vm.playRecordedOrLastMacro(repeatCount: repeatCount, untilEndOfFile: runUntilEndOfFile)
                                    } else if let selected = selectedSavedMacro {
                                        vm.runMacro(selected, repeatCount: repeatCount, untilEndOfFile: runUntilEndOfFile)
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(vm.recordedMacroActions.isEmpty && vm.allMacros.isEmpty)
                            }
                        }
                        .padding(4)
                    }
                }
                .padding(.leading, 10)
                .frame(minWidth: 300)
            }

            HStack {
                Spacer()
                Button(vm.tr(.done)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 680, height: 500)
        .onAppear {
            if selectedSavedMacroId.isEmpty {
                selectedSavedMacroId = vm.allMacros.first?.id ?? ""
            }
        }
    }
}

// MARK: - 4. Built-in Converter, Hash & Hex Inspector Sheet

public struct ConverterHashHexSheetView: View {
    private enum InspectorTab: String, CaseIterable, Identifiable {
        case converters
        case hexDump
        var id: String { rawValue }
    }

    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: InspectorTab = .converters
    @State private var inputSample: String = ""
    @State private var convertedOutput: String = ""
    @State private var hexSelectionOnly: Bool = false

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    private var currentHashes: DocumentHashDigest {
        NotepadPlusPlusToolsEngine.computeHashes(of: inputSample)
    }

    private var hexDumpText: String {
        guard let doc = vm.focusedDocument else { return "" }
        let source: String
        if hexSelectionOnly && !doc.selectedText.isEmpty {
            source = doc.selectedText
        } else {
            source = LineEnding.applyLineEnding(doc.content, target: doc.lineEnding)
        }
        let encoded = doc.encoding.encode(source)
        return NotepadPlusPlusToolsEngine.formatHexDump(encoded)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(vm.tr(.converterSheetTitle), systemImage: "number.square")
                    .font(.headline)
                Spacer()
                Picker("", selection: $selectedTab) {
                    Text(vm.tr(.hashesAndConvertersTab)).tag(InspectorTab.converters)
                    Text(vm.tr(.hexInspectorTab)).tag(InspectorTab.hexDump)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 340)
            }

            switch selectedTab {
            case .converters:
                convertersTabContent
            case .hexDump:
                hexDumpTabContent
            }

            HStack {
                Spacer()
                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 780, height: 560)
        .onAppear {
            if let doc = vm.focusedDocument {
                let initial = doc.selectedText.isEmpty ? String(doc.content.prefix(32_768)) : doc.selectedText
                inputSample = initial
                convertedOutput = NotepadPlusPlusToolsEngine.convertTimestampOrDate(initial)
            }
        }
    }

    private var convertersTabContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            GroupBox("Input") {
                VStack(alignment: .leading, spacing: 6) {
                    TextEditor(text: $inputSample)
                        .font(.system(size: 12, design: .monospaced))
                        .frame(height: 82)
                    HStack(spacing: 8) {
                        Button(vm.tr(.scopeSelection)) {
                            if let sel = vm.focusedDocument?.selectedText, !sel.isEmpty {
                                inputSample = sel
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)

                        Button(vm.tr(.scopeActiveDocument)) {
                            if let doc = vm.focusedDocument {
                                inputSample = String(doc.content.prefix(65_536))
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)

                        Spacer()
                        Text("\(currentHashes.byteCount) UTF-8 bytes")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(4)
            }

            GroupBox("MD5 / SHA-1 / SHA-256 / SHA-512") {
                let digest = currentHashes
                VStack(spacing: 4) {
                    hashRow(label: "MD5", value: digest.md5)
                    hashRow(label: "SHA-1", value: digest.sha1)
                    hashRow(label: "SHA-256", value: digest.sha256)
                    hashRow(label: "SHA-512", value: digest.sha512)
                }
                .padding(4)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Button("Epoch ↔ ISO-8601") {
                        convertedOutput = NotepadPlusPlusToolsEngine.convertTimestampOrDate(inputSample)
                    }
                    Button("DEC / HEX / BIN") {
                        convertedOutput = NotepadPlusPlusToolsEngine.convertNumberBase(inputSample)
                    }
                    Button("ASCII → Hex") {
                        convertedOutput = NotepadPlusPlusToolsEngine.asciiToHex(inputSample)
                    }
                    Button("Hex → ASCII") {
                        convertedOutput = NotepadPlusPlusToolsEngine.hexToAscii(inputSample)
                    }
                    Button("JSON Minify") {
                        convertedOutput = NotepadPlusPlusToolsEngine.minifyJSON(inputSample)
                    }
                    Button("XML Minify") {
                        convertedOutput = NotepadPlusPlusToolsEngine.minifyXML(inputSample)
                    }
                    Button("JSON Escape") {
                        convertedOutput = NotepadPlusPlusToolsEngine.jsonEscape(inputSample)
                    }
                    Button("JSON Unescape") {
                        convertedOutput = NotepadPlusPlusToolsEngine.jsonUnescape(inputSample)
                    }
                    Button("HTML Encode") {
                        convertedOutput = NotepadPlusPlusToolsEngine.htmlEntitiesEncode(inputSample)
                    }
                    Button("HTML Decode") {
                        convertedOutput = NotepadPlusPlusToolsEngine.htmlEntitiesDecode(inputSample)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            GroupBox("Output") {
                VStack(alignment: .leading, spacing: 6) {
                    TextEditor(text: .constant(convertedOutput))
                        .font(.system(size: 12, design: .monospaced))
                        .frame(maxHeight: .infinity)
                    HStack {
                        Spacer()
                        Button(vm.tr(.copy)) {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(convertedOutput, forType: .string)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(convertedOutput.isEmpty)

                        Button(vm.tr(.insertHashIntoDoc)) {
                            vm.insertTextIntoFocusedDocument(convertedOutput)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .disabled(convertedOutput.isEmpty)
                    }
                }
                .padding(4)
            }
        }
    }

    private func hashRow(label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .frame(width: 62, alignment: .leading)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 11, design: .monospaced))
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)
            Spacer()
            Button(vm.tr(.copy)) {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(value, forType: .string)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            Button(vm.tr(.insertHashIntoDoc)) {
                vm.insertTextIntoFocusedDocument(value)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
        }
    }

    private var hexDumpTabContent: some View {
        let dump = hexDumpText
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let doc = vm.focusedDocument {
                    Text("\(doc.title) • \(doc.encoding.displayName) • \(doc.lineEnding.badge)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Toggle(vm.tr(.optSelectionOnly), isOn: $hexSelectionOnly)
                    .toggleStyle(.checkbox)
                    .controlSize(.small)
                Button(vm.tr(.copy)) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(dump, forType: .string)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            ScrollView([.vertical, .horizontal]) {
                Text(dump)
                    .font(.system(size: 11.5, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
