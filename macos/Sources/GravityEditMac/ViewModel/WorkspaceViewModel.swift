import AppKit
import Combine
import Foundation
import GravityEditCore
import SwiftUI
import UniformTypeIdentifiers

public enum FindSheetTab: String, CaseIterable, Identifiable {
    case document = "Document Find & Replace"
    case openTabs = "Open Tabs"
    case directory = "Multi-File Search"
    case playground = "Regex Playground"

    public var id: String { rawValue }

    public func localizedTitle(in language: AppLanguage) -> String {
        switch self {
        case .document: return LocalizationCatalog.tr(.tabDocumentSearch, language: language)
        case .openTabs: return LocalizationCatalog.tr(.tabOpenTabsSearch, language: language)
        case .directory: return LocalizationCatalog.tr(.tabMultiFileSearch, language: language)
        case .playground: return LocalizationCatalog.tr(.tabRegexPlayground, language: language)
        }
    }
}

public enum TextFactoryScope: String, CaseIterable, Identifiable {
    case selection = "Selection Only"
    case activeDocument = "Active Document"
    case allOpenDocuments = "All Open Documents"
    case mountedFolder = "Mounted Folder (Batch)"

    public var id: String { rawValue }

    public func localizedTitle(in language: AppLanguage) -> String {
        switch self {
        case .selection: return LocalizationCatalog.tr(.scopeSelection, language: language)
        case .activeDocument: return LocalizationCatalog.tr(.scopeActiveDocument, language: language)
        case .allOpenDocuments: return LocalizationCatalog.tr(.scopeAllOpenDocuments, language: language)
        case .mountedFolder: return LocalizationCatalog.tr(.scopeMountedFolder, language: language)
        }
    }
}

public struct ScrollJumpRequest: Equatable {
    public let id: UUID
    public let documentId: String
    public let utf16Range: NSRange

    public init(documentId: String, utf16Range: NSRange) {
        self.id = UUID()
        self.documentId = documentId
        self.utf16Range = utf16Range
    }
}

public struct CommandPaletteItem: Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let shortcutHint: String
    public let sfSymbol: String
    public let action: () -> Void
}

@MainActor
public final class WorkspaceViewModel: ObservableObject {

    // MARK: - Persistent Preferences

    @AppStorage("gravityedit.editor.fontSize") public var fontSize: Double = 13.5
    @AppStorage("gravityedit.editor.tabWidth") public var tabWidth: Int = 4
    @AppStorage("gravityedit.editor.softWrap") public var softWrap: Bool = false
    @AppStorage("gravityedit.editor.showLineNumbers") public var showLineNumbers: Bool = true
    @AppStorage("gravityedit.editor.showInvisibles") public var showInvisibles: Bool = false
    @AppStorage("gravityedit.editor.showPageGuides") public var showPageGuides: Bool = true
    @AppStorage("gravityedit.editor.highlightCurrentLine") public var highlightCurrentLine: Bool = true
    @AppStorage("gravityedit.editor.showDocumentMap") public var showDocumentMap: Bool = false
    @AppStorage("gravityedit.editor.liveAnalyzer") public var liveScriptAnalyzer: Bool = true {
        didSet { refreshActiveAnalysis() }
    }
    @AppStorage("gravityedit.workspace.restoreSession") public var restoreSessionOnLaunch: Bool = true
    @AppStorage("gravityedit.workspace.autoReloadClean") public var autoReloadCleanExternalFiles: Bool = true
    @AppStorage("gravityedit.appearance.theme") public var themeModeRaw: String = AppearanceThemeMode.system.rawValue
    @AppStorage("gravityedit.appearance.language") public var appLanguageRaw: String = AppLanguage.system.rawValue

    public var themeMode: AppearanceThemeMode {
        get { AppearanceThemeMode(rawValue: themeModeRaw) ?? .system }
        set { themeModeRaw = newValue.rawValue; objectWillChange.send() }
    }

    public var appLanguage: AppLanguage {
        get { AppLanguage.fromCode(appLanguageRaw) }
        set {
            appLanguageRaw = newValue.rawValue
            if newValue == .system {
                UserDefaults.standard.removeObject(forKey: "AppleLanguages")
            } else {
                UserDefaults.standard.set([newValue.resolvedCode], forKey: "AppleLanguages")
            }
            objectWillChange.send()
        }
    }

    public func tr(_ key: L10nKey) -> String {
        LocalizationCatalog.tr(key, language: appLanguage)
    }

    public func trf(_ key: L10nKey, _ args: CVarArg...) -> String {
        let format = LocalizationCatalog.tr(key, language: appLanguage)
        return String(format: format, locale: appLanguage.locale, arguments: args)
    }

    // MARK: - Workspace & Document State

    @Published public var documents: [EditorDocument] = []
    @Published public var activeDocumentId: String = ""
    @Published public var secondaryDocumentId: String = ""
    @Published public var splitMode: SplitViewMode = .none
    @Published public var isSecondaryPaneFocused: Bool = false
    @Published public var sidebarSection: SidebarSection = .openDocuments
    @Published public var sidebarVisibility: NavigationSplitViewVisibility = .all

    // Disk Browser
    @Published public var mountedFolderURL: URL? = nil
    @Published public var diskBrowserNodes: [DiskBrowserNode] = []

    // Live Parsed State (Primary & Secondary)
    @Published public var primarySymbols: [AstSymbol] = []
    @Published public var primaryFolds: [FoldRegion] = []
    @Published public var primaryDiagnostics: [PowerShellDiagnostic] = []

    @Published public var secondarySymbols: [AstSymbol] = []
    @Published public var secondaryFolds: [FoldRegion] = []
    @Published public var secondaryDiagnostics: [PowerShellDiagnostic] = []

    // Search, Text Factory, Diff & Clippings State
    @Published public var searchOptions: SearchOptions = SearchOptions()
    @Published public var documentMatches: [SearchMatch] = []
    @Published public var activeMatchIndex: Int = 0
    @Published public var multiFileMatches: [MultiFileSearchMatch] = []
    @Published public var searchErrorMessage: String? = nil

    @Published public var textFactorySteps: [TextFactoryStep] = [
        TextFactoryStep(operationType: .stripTrailingWhitespace, enabled: true),
        TextFactoryStep(operationType: .formatPrettify, enabled: true)
    ]
    @Published public var textFactoryScope: TextFactoryScope = .activeDocument

    @Published public var diffLeftDocumentId: String = ""
    @Published public var diffRightDocumentId: String = ""
    @Published public var currentDiffResult: DiffResult? = nil

    @Published public var customClippings: [Clipping] = []
    @Published public var customTextFactoryPresets: [SavedTextFactoryPreset] = []
    @Published public var multiFileReplacePreviews: [MultiFileReplacePreviewItem] = []
    @Published public var showMultiFileReplacePreview: Bool = false

    // PowerShell Runner & BBEdit Worksheet Output Drawer
    @Published public var showRunnerDrawer: Bool = false
    @Published public var isScriptRunning: Bool = false
    @Published public var lastExecutionResult: ScriptExecutionResult? = nil
    @Published public var runnerStreamFilter: ScriptOutputStreamKind? = nil

    // Column / Rectangular Block Edit & Bookmarks
    @Published public var showColumnEditSheet: Bool = false
    @Published public var columnBlockSpec: ColumnBlockSpec = ColumnBlockSpec()

    // External File Watcher, Live Tail & Recent Files
    @Published public var externallyModifiedDocumentIds: Set<String> = []
    @Published public var recentFilePaths: [String] = []

    // v1.5.0 Git Workbench & Gutter Change Bars
    @Published public var gitStatusSummary: GitRepoStatusSummary? = nil
    @Published public var primaryGutterChanges: [Int: GutterLineChangeKind] = [:]
    @Published public var secondaryGutterChanges: [Int: GutterLineChangeKind] = [:]

    // v1.5.0 PowerShell Show-Command, F1 Quick Help & Pester Test Runner
    @Published public var showParameterFormSheet: Bool = false
    @Published public var parameterFormSpecs: [ParameterFormSpec] = []
    @Published public var showQuickHelpSheet: Bool = false
    @Published public var quickHelpQuery: String = "Get-ChildItem"
    @Published public var activeHelpTopic: CmdletHelpTopic = PowerShellToolingEngine.lookupQuickHelp(queryOrCursorToken: "Get-ChildItem")
    @Published public var showPesterRunnerSheet: Bool = false
    @Published public var isRunningPester: Bool = false
    @Published public var lastPesterSuiteResult: PesterSuiteResult? = nil

    // v1.5.0 Structured CSV/JSON Data Grid & Live Markdown/HTML Split Preview
    @Published public var activeGridDocumentIds: Set<String> = []
    @Published public var showLiveMarkdownPreview: Bool = false

    // v1.5.0 Remote SFTP / SSH Browser & Bookmarks
    @Published public var showSftpBrowserSheet: Bool = false
    @Published public var sftpProfiles: [SFTPConnectionProfile] = []
    @Published public var isSftpBusy: Bool = false
    @Published public var sftpErrorMessage: String? = nil

    // Sheets, Popovers & Floating Overlays
    @Published public var showNewDocumentSheet: Bool = false
    @Published public var showFindReplaceSheet: Bool = false
    @Published public var findSheetInitialTab: FindSheetTab = .document
    @Published public var showInlineFindBar: Bool = false
    @Published public var showInlineReplaceRow: Bool = false
    @Published public var inlineFindFocusNonce: UUID = UUID()
    @Published public var openTabSearchGroups: [OpenDocumentSearchGroup] = []
    @Published public var isRecordingMacro: Bool = false
    @Published public var recordedMacroActions: [MacroAction] = []
    @Published public var customMacros: [RecordedMacro] = []
    @Published public var showMacroSheet: Bool = false
    @Published public var showConverterHexSheet: Bool = false
    @Published public var primaryScrollTopFraction: Double = 0
    @Published public var primaryScrollViewportSpan: Double = 0.25
    @Published public var secondaryScrollTopFraction: Double = 0
    @Published public var secondaryScrollViewportSpan: Double = 0.25
    @Published public var showTextFactorySheet: Bool = false
    @Published public var showDiffSheet: Bool = false
    @Published public var showDiagnosticsSheet: Bool = false
    @Published public var showClippingsSheet: Bool = false
    @Published public var showCommandPalette: Bool = false
    @Published public var showGoToLinePopover: Bool = false

    // Tab inline rename
    @Published public var renamingDocumentId: String? = nil
    @Published public var renameDraftStem: String = ""

    // Status Toast & Scroll Jump Token
    @Published public var statusBannerMessage: String? = nil
    @Published public var scrollJumpRequest: ScrollJumpRequest? = nil

    private struct DocumentAnalysisCacheEntry {
        let contentByteCount: Int
        let contentHash: Int
        let language: SyntaxLanguage
        let liveAnalyzerEnabled: Bool
        let symbols: [AstSymbol]
        let folds: [FoldRegion]
        let diagnostics: [PowerShellDiagnostic]
    }

    private var scratchpadSaveWorkItem: DispatchWorkItem?
    private var sessionSaveWorkItem: DispatchWorkItem?
    private var analysisWorkItem: DispatchWorkItem?
    private var analysisCache: [String: DocumentAnalysisCacheEntry] = [:]
    private var analysisGeneration: UInt64 = 0
    private var activeCancellationToken: ScriptRunCancellationToken? = nil
    private var fileWatchTimer: Timer? = nil
    private var cliNotificationObserver: NSObjectProtocol? = nil
    private var activeSecurityScopedFolderURL: URL? = nil
    private var gitHeadBaselineCache: [String: String] = [:]
    private var lastGitInspectedPath: String? = nil
    private var sessionSftpPasswords: [String: String] = [:]

    // MARK: - Computed Helpers

    public var focusedDocumentId: String {
        if splitMode != .none && isSecondaryPaneFocused && documents.contains(where: { $0.id == secondaryDocumentId }) {
            return secondaryDocumentId
        }
        return activeDocumentId
    }

    public var focusedDocument: EditorDocument? {
        documents.first(where: { $0.id == focusedDocumentId }) ?? documents.first
    }

    public var primaryDocument: EditorDocument? {
        documents.first(where: { $0.id == activeDocumentId }) ?? documents.first
    }

    public var secondaryDocument: EditorDocument? {
        documents.first(where: { $0.id == secondaryDocumentId }) ?? documents.last
    }

    public var focusedSymbols: [AstSymbol] {
        (splitMode != .none && isSecondaryPaneFocused) ? secondarySymbols : primarySymbols
    }

    public var focusedDiagnostics: [PowerShellDiagnostic] {
        (splitMode != .none && isSecondaryPaneFocused) ? secondaryDiagnostics : primaryDiagnostics
    }

    public var allClippings: [Clipping] {
        ClippingsManager.builtInClippings + customClippings
    }

    public var allTextFactoryPresets: [SavedTextFactoryPreset] {
        SavedTextFactoryPreset.builtInPresets + customTextFactoryPresets
    }

    public var allMacros: [RecordedMacro] {
        NotepadPlusPlusToolsEngine.builtInMacros + customMacros
    }

    // MARK: - Initialization & Persistence

    public init() {
        loadCustomClippings()
        loadCustomTextFactoryPresets()
        loadCustomMacros()
        loadSftpProfiles()
        let scratchpad = loadOrCreateScratchpadDocument()

        if restoreSessionOnLaunch, let restored = loadPersistedWorkspaceSession(scratchpad: scratchpad) {
            self.documents = restored.openDocuments
            self.activeDocumentId = restored.activeDocumentId
            self.secondaryDocumentId = restored.secondaryDocumentId
            self.splitMode = restored.splitMode
            self.recentFilePaths = restored.recentFilePaths
            if let bookmarkData = restored.mountedFolderBookmarkData {
                var isStale = false
                if let resolvedURL = try? URL(
                    resolvingBookmarkData: bookmarkData,
                    options: [.withSecurityScope],
                    relativeTo: nil,
                    bookmarkDataIsStale: &isStale
                ) {
                    if resolvedURL.startAccessingSecurityScopedResource() {
                        activeSecurityScopedFolderURL = resolvedURL
                    }
                    self.mountedFolderURL = resolvedURL
                    reloadDiskBrowserTree()
                }
            } else if let folderPath = restored.mountedFolderPath,
                      FileManager.default.fileExists(atPath: folderPath) {
                self.mountedFolderURL = URL(fileURLWithPath: folderPath)
                reloadDiskBrowserTree()
            }
        } else {
            let welcomeNote = Self.createWelcomeTextDocument()
            self.documents = [welcomeNote, scratchpad]
            self.activeDocumentId = welcomeNote.id
            self.secondaryDocumentId = scratchpad.id
        }

        refreshActiveAnalysisImmediate()
        startExternalFileWatchTimer()
        registerCLIHandoffListener()
        drainPendingCLIHandoffPayloads()
    }

    private var appSupportDirectory: URL {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let dir = base.appendingPathComponent("GravityEdit", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var scratchpadFileURL: URL {
        appSupportDirectory.appendingPathComponent("Scratchpad.txt")
    }

    private var legacyScratchpadFileURL: URL {
        appSupportDirectory.appendingPathComponent("Scratchpad.ps1")
    }

    private var customClippingsFileURL: URL {
        appSupportDirectory.appendingPathComponent("custom_clippings.json")
    }

    private var customPresetsFileURL: URL {
        appSupportDirectory.appendingPathComponent("text_factory_presets.json")
    }

    private var sftpProfilesFileURL: URL {
        appSupportDirectory.appendingPathComponent("sftp_profiles.json")
    }

    private var savedMacrosFileURL: URL {
        appSupportDirectory.appendingPathComponent("saved_macros.json")
    }

    private var sessionFileURL: URL {
        appSupportDirectory.appendingPathComponent("workspace_session.json")
    }

    private var cliHandoffDirectoryURL: URL {
        let dir = appSupportDirectory.appendingPathComponent(GravityCLICommandPayload.payloadQueueDirectoryName, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private func loadOrCreateScratchpadDocument() -> EditorDocument {
        if let data = try? Data(contentsOf: scratchpadFileURL),
           let str = String(data: data, encoding: .utf8) {
            return EditorDocument(
                id: "scratchpad-permanent",
                title: "Scratchpad.txt",
                fileURL: scratchpadFileURL,
                content: LineEnding.normalizeToLf(str),
                savedContent: LineEnding.normalizeToLf(str),
                isScratchpad: true,
                language: .plainText
            )
        }
        if let legacyData = try? Data(contentsOf: legacyScratchpadFileURL),
           let legacyStr = String(data: legacyData, encoding: .utf8) {
            let normalized = LineEnding.normalizeToLf(legacyStr)
            try? Data(normalized.utf8).write(to: scratchpadFileURL, options: .atomic)
            return EditorDocument(
                id: "scratchpad-permanent",
                title: "Scratchpad.txt",
                fileURL: scratchpadFileURL,
                content: normalized,
                savedContent: normalized,
                isScratchpad: true,
                language: .plainText
            )
        }
        let starter = """
        GravityEdit Persistent Scratchpad (Auto-Saved)
        ----------------------------------------------
        Jot down quick notes, checklists, log excerpts, or snippets here.
        Everything in Scratchpad.txt is saved automatically across launches.
        """
        return EditorDocument(
            id: "scratchpad-permanent",
            title: "Scratchpad.txt",
            fileURL: scratchpadFileURL,
            content: starter,
            savedContent: starter,
            isScratchpad: true,
            language: .plainText
        )
    }

    private static func createWelcomeTextDocument() -> EditorDocument {
        let note = """
        Welcome to GravityEdit — Fast Native Text & Code Editor
        =======================================================

        Quick Text-Editing Essentials (Notepad++ Style):
        • Instant Tabs (⌘N / +)      Open a clean Plain Text tab immediately — unsaved tabs auto-restore on launch.
        • Find, Regex & Bookmarks    Press ⌘F to search/replace with PCRE Regex, or bookmark matching lines in 1 click.
        • Bookmark Line Filtering    Copy, cut, delete, or keep ONLY bookmarked lines (Search → Bookmarks).
        • Line & Blank Operations    Move lines (⌥↑ / ⌥↓), duplicate (⌘D), join (⌘J), trim spaces, or strip blank lines.
        • Word Wrap & Symbols (¶)    Toggle Soft Wrap (⌥Z) and visible spaces/tabs/line endings right from the toolbar.
        • Column / Block Edit        Rectangular column selection & numbering (⌃⇧B) and Side-by-Side Diff (⌃⌘D).

        Multi-Language & Scripting Support:
        • Syntax highlighting for Plain Text, Log Files (.log), Markdown, INI/TOML/Conf, JSON, YAML, XML, SQL, JS/TS, Python, C/C++/C#, Swift, Shell, and PowerShell (.ps1 — with context-aware Run & Analyzer tools).
        """
        return EditorDocument(
            title: "Welcome.txt",
            content: note,
            savedContent: note,
            language: .plainText,
            encoding: .utf8,
            lineEnding: .lf
        )
    }

    private func scheduleScratchpadSave(_ content: String) {
        scratchpadSaveWorkItem?.cancel()
        let url = scratchpadFileURL
        let item = DispatchWorkItem {
            try? Data(content.utf8).write(to: url, options: .atomic)
        }
        scratchpadSaveWorkItem = item
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.4, execute: item)
    }

    private func loadCustomClippings() {
        guard let data = try? Data(contentsOf: customClippingsFileURL),
              let decoded = try? JSONDecoder().decode([Clipping].self, from: data) else {
            return
        }
        customClippings = decoded
    }

    private func saveCustomClippings() {
        guard let data = try? JSONEncoder().encode(customClippings) else { return }
        try? data.write(to: customClippingsFileURL, options: .atomic)
    }

    // MARK: - Live AST, Fold & Diagnostic Refresh

    public func refreshActiveAnalysis() {
        analysisWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            Task { @MainActor [weak self] in
                self?.refreshActiveAnalysisImmediate()
            }
        }
        analysisWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: item)
    }

    public func refreshActiveAnalysisImmediate() {
        analysisWorkItem?.cancel()
        analysisGeneration &+= 1
        let gen = analysisGeneration
        let liveAnalyzer = liveScriptAnalyzer

        func resolvePane(doc: EditorDocument?, isSecondary: Bool) {
            guard let doc else {
                if isSecondary {
                    secondarySymbols = []
                    secondaryFolds = []
                    secondaryDiagnostics = []
                } else {
                    primarySymbols = []
                    primaryFolds = []
                    primaryDiagnostics = []
                }
                return
            }

            let byteCount = doc.content.utf8.count
            let contentHash = doc.content.hashValue
            if let cached = analysisCache[doc.id],
               cached.contentByteCount == byteCount,
               cached.contentHash == contentHash,
               cached.language == doc.language,
               cached.liveAnalyzerEnabled == liveAnalyzer {
                if isSecondary {
                    if secondarySymbols != cached.symbols { secondarySymbols = cached.symbols }
                    if secondaryFolds != cached.folds { secondaryFolds = cached.folds }
                    if secondaryDiagnostics != cached.diagnostics { secondaryDiagnostics = cached.diagnostics }
                } else {
                    if primarySymbols != cached.symbols { primarySymbols = cached.symbols }
                    if primaryFolds != cached.folds { primaryFolds = cached.folds }
                    if primaryDiagnostics != cached.diagnostics { primaryDiagnostics = cached.diagnostics }
                }
                return
            }

            // Fast synchronous path for small/medium scripts or plainText/CSV (< 24 KB or non-parsed language)
            let isZeroParseLang: Bool = {
                switch doc.language {
                case .plainText, .logFile: return true
                default: return false
                }
            }()

            if isZeroParseLang || byteCount <= 24_000 {
                let symbols = PowerShellEngine.extractAstSymbols(doc.content, language: doc.language)
                let folds = PowerShellEngine.extractFoldRegions(doc.content, language: doc.language)
                let diags = (liveAnalyzer && doc.language == .powershell)
                    ? PowerShellEngine.analyzeScriptDiagnostics(doc.content)
                    : []
                let entry = DocumentAnalysisCacheEntry(
                    contentByteCount: byteCount,
                    contentHash: contentHash,
                    language: doc.language,
                    liveAnalyzerEnabled: liveAnalyzer,
                    symbols: symbols,
                    folds: folds,
                    diagnostics: diags
                )
                analysisCache[doc.id] = entry
                if isSecondary {
                    secondarySymbols = symbols
                    secondaryFolds = folds
                    secondaryDiagnostics = diags
                } else {
                    primarySymbols = symbols
                    primaryFolds = folds
                    primaryDiagnostics = diags
                }
            } else {
                // Large uncached code file: clear stale pane indicators immediately and parse off MainActor
                let docId = doc.id
                let contentSnapshot = doc.content
                let langSnapshot = doc.language
                if isSecondary {
                    secondarySymbols = []
                    secondaryFolds = []
                    secondaryDiagnostics = []
                } else {
                    primarySymbols = []
                    primaryFolds = []
                    primaryDiagnostics = []
                }
                Task.detached(priority: .userInitiated) { [weak self] in
                    let symbols = PowerShellEngine.extractAstSymbols(contentSnapshot, language: langSnapshot)
                    let folds = PowerShellEngine.extractFoldRegions(contentSnapshot, language: langSnapshot)
                    let diags = (liveAnalyzer && langSnapshot == .powershell)
                        ? PowerShellEngine.analyzeScriptDiagnostics(contentSnapshot)
                        : []
                    await MainActor.run {
                        guard let self else { return }
                        let entry = DocumentAnalysisCacheEntry(
                            contentByteCount: byteCount,
                            contentHash: contentHash,
                            language: langSnapshot,
                            liveAnalyzerEnabled: liveAnalyzer,
                            symbols: symbols,
                            folds: folds,
                            diagnostics: diags
                        )
                        self.analysisCache[docId] = entry
                        guard self.analysisGeneration == gen else { return }
                        if isSecondary {
                            if self.secondaryDocument?.id == docId {
                                self.secondarySymbols = symbols
                                self.secondaryFolds = folds
                                self.secondaryDiagnostics = diags
                            }
                        } else if self.primaryDocument?.id == docId {
                            self.primarySymbols = symbols
                            self.primaryFolds = folds
                            self.primaryDiagnostics = diags
                        }
                    }
                }
            }
        }

        resolvePane(doc: primaryDocument, isSecondary: false)
        if splitMode != .none {
            resolvePane(doc: secondaryDocument, isSecondary: true)
        } else {
            if !secondarySymbols.isEmpty { secondarySymbols = [] }
            if !secondaryFolds.isEmpty { secondaryFolds = [] }
            if !secondaryDiagnostics.isEmpty { secondaryDiagnostics = [] }
            if !secondaryGutterChanges.isEmpty { secondaryGutterChanges = [:] }
        }
        refreshGutterChangesForVisiblePanes()
        refreshGitContextIfNeeded(force: false)
    }

    // MARK: - Document Mutations

    public func updateDocumentContent(id: String, newContent: String, selectionRange: NSRange) {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return }
        let normalized = LineEnding.normalizeToLf(newContent)
        let contentChanged = documents[idx].content != normalized
        documents[idx].content = normalized
        documents[idx].selectionStart = selectionRange.location
        documents[idx].selectionEnd = selectionRange.location + selectionRange.length

        if documents[idx].isScratchpad && contentChanged {
            scheduleScratchpadSave(normalized)
        }
        if contentChanged {
            refreshActiveAnalysis()
            scheduleSessionSave()
        }
    }

    public func updateDocumentSelection(id: String, selectionRange: NSRange) {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return }
        if documents[idx].selectionStart != selectionRange.location ||
           documents[idx].selectionEnd != selectionRange.location + selectionRange.length {
            documents[idx].selectionStart = selectionRange.location
            documents[idx].selectionEnd = selectionRange.location + selectionRange.length
            scheduleSessionSave()
        }
    }

    public func toggleFold(documentId: String, startLine: Int) {
        guard let idx = documents.firstIndex(where: { $0.id == documentId }) else { return }
        if documents[idx].foldedStartLines.contains(startLine) {
            documents[idx].foldedStartLines.remove(startLine)
        } else {
            documents[idx].foldedStartLines.insert(startLine)
        }
    }

    public func foldAllInFocusedDocument() {
        let targetId = focusedDocumentId
        guard let idx = documents.firstIndex(where: { $0.id == targetId }) else { return }
        let folds = (targetId == secondaryDocumentId && splitMode != .none) ? secondaryFolds : primaryFolds
        documents[idx].foldedStartLines = Set(folds.map(\.startLine))
        postToast("Folded \(folds.count) region\(folds.count == 1 ? "" : "s")")
    }

    public func unfoldAllInFocusedDocument() {
        let targetId = focusedDocumentId
        guard let idx = documents.firstIndex(where: { $0.id == targetId }) else { return }
        documents[idx].foldedStartLines.removeAll()
        postToast("Unfolded all regions")
    }

    public func setFocusedLanguage(_ lang: SyntaxLanguage) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        documents[idx].language = lang
        let updatedTitle = EditorDocument.titleSynchronizedWithLanguage(
            currentTitle: documents[idx].title,
            language: lang
        )
        if documents[idx].title != updatedTitle {
            documents[idx].title = updatedTitle
        }
        refreshActiveAnalysisImmediate()
        postToast("File type set to \(lang.displayName) (.\(lang.primaryExtension))")
    }

    public func setFocusedEncoding(_ encoding: DocumentEncoding) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        documents[idx].encoding = encoding
        postToast("Encoding set to \(encoding.displayName)")
    }

    public func setFocusedLineEnding(_ le: LineEnding) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        documents[idx].lineEnding = le
        postToast("Line endings set to \(le.displayName)")
    }

    // MARK: - Create, Open, Save & Close Documents (Native AppKit Panels & Alerts)

    /// Opens an empty Plain Text tab (`Untitled-1.txt`, `Untitled-2.txt`, …) immediately with zero modal friction,
    /// matching Notepad++'s instant `new 1` tab workflow and persisting unsaved tabs across restarts.
    public func createInstantUntitledTab() {
        createNewDocument(
            baseName: "",
            language: .plainText,
            encoding: .utf8,
            lineEnding: .lf,
            includeStarterTemplate: false
        )
    }

    public func createNewDocument(
        baseName: String = "",
        language: SyntaxLanguage = .plainText,
        encoding: DocumentEncoding = .utf8,
        lineEnding: LineEnding = .lf,
        includeStarterTemplate: Bool = false
    ) {
        var nextNumber = documents.filter { !$0.isScratchpad }.count + 1
        let existingTitles = Set(documents.map { $0.title.lowercased() })
        let trimmedBase = baseName.trimmingCharacters(in: .whitespacesAndNewlines)
        let title: String
        if trimmedBase.isEmpty {
            while existingTitles.contains("untitled-\(nextNumber).\(language.primaryExtension)") {
                nextNumber += 1
            }
            title = "Untitled-\(nextNumber).\(language.primaryExtension)"
        } else {
            let stem = (trimmedBase as NSString).deletingPathExtension
            title = "\(stem.isEmpty ? trimmedBase : stem).\(language.primaryExtension)"
        }
        let body = includeStarterTemplate ? Self.starterTemplate(for: language, fileName: title) : ""

        let doc = EditorDocument(
            title: title,
            content: body,
            savedContent: body,
            language: language,
            encoding: encoding,
            lineEnding: lineEnding
        )
        let insertAt = max(0, documents.firstIndex(where: \.isScratchpad) ?? documents.count)
        documents.insert(doc, at: insertAt)
        selectTab(doc.id)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
    }

    public static func starterTemplate(for language: SyntaxLanguage, fileName: String) -> String {
        switch language {
        case .plainText:
            return ""
        case .logFile:
            return "2026-12-03 09:00:00 [INFO]  Service started (\(fileName))\n"
        case .iniConfig:
            return "; \(fileName)\n[general]\nenabled = true\ntimeout_sec = 30\n"
        case .sql:
            return "-- \(fileName)\nSELECT id, created_at\nFROM events\nORDER BY created_at DESC\nLIMIT 50;\n"
        case .javascript:
            return "// \(fileName)\nexport function main() {\n  console.log(\"Hello from \(fileName)\");\n}\n"
        case .cFamily:
            return "// \(fileName)\n#include <stdio.h>\n\nint main(void) {\n    printf(\"Hello from \(fileName)\\n\");\n    return 0;\n}\n"
        case .powershell:
            return """
            <#
            .SYNOPSIS
                \(fileName)
            #>
            [CmdletBinding()]
            param (
                [Parameter(Mandatory = $false)]
                [string]$Path = $PSScriptRoot
            )

            process {
                Write-Verbose "Executing \(fileName) in $Path"
            }
            """
        case .swift:
            return """
            import Foundation

            struct MainTask {
                func run() throws {
                    print("Hello from \(fileName)")
                }
            }
            """
        case .json:
            return "{\n  \"name\": \"\(fileName)\",\n  \"version\": \"1.0.0\"\n}\n"
        case .xml:
            return "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<configuration>\n  <app name=\"GravityEdit\" />\n</configuration>\n"
        case .yaml:
            return "# \(fileName)\nname: gravity-service\nenabled: true\n"
        case .markdown:
            return "# \(fileName)\n\n## Overview\n\n- Created with GravityEdit for macOS.\n"
        case .python:
            return "#!/usr/bin/env python3\n\"\"\"\(fileName)\"\"\"\n\n\ndef main() -> None:\n    print(\"Hello from \(fileName)\")\n\n\nif __name__ == \"__main__\":\n    main()\n"
        case .kotlin:
            return "fun main() {\n    println(\"Hello from \(fileName)\")\n}\n"
        case .htmlCss:
            return "<!doctype html>\n<html lang=\"en\">\n<head>\n  <meta charset=\"utf-8\" />\n  <title>\(fileName)</title>\n</head>\n<body>\n  <h1>\(fileName)</h1>\n</body>\n</html>\n"
        case .shellBash:
            return "#!/usr/bin/env zsh\nset -euo pipefail\n\necho \"Running \(fileName)\"\n"
        }
    }

    public func revealSidebar(section: SidebarSection) {
        sidebarSection = section
        sidebarVisibility = .all
    }

    public func selectTab(_ id: String) {
        if let renamingId = renamingDocumentId, renamingId != id {
            commitRenamingDocument()
        }
        if splitMode != .none && isSecondaryPaneFocused {
            secondaryDocumentId = id
        } else {
            activeDocumentId = id
        }
        refreshActiveAnalysisImmediate()
    }

    public func switchToScratchpad() {
        if let scratch = documents.first(where: \.isScratchpad) {
            selectTab(scratch.id)
        }
    }

    public func openDocumentWithPanel() {
        let panel = NSOpenPanel()
        panel.title = tr(.openFile)
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.treatsFilePackagesAsDirectories = true

        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            openFile(at: url)
        }
    }

    public func openFile(at url: URL) {
        if let existing = documents.first(where: { $0.fileURL?.standardizedFileURL == url.standardizedFileURL }) {
            selectTab(existing.id)
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let (rawText, encoding) = DocumentEncoding.decode(data)
            let lineEnding = LineEnding.detect(rawText)
            let normalized = LineEnding.normalizeToLf(rawText)
            let fileName = url.lastPathComponent
            let diskMod = ExternalFileWatcher.inspectDiskMetadata(at: url)?.modificationTime
            let doc = EditorDocument(
                title: fileName,
                fileURL: url,
                content: normalized,
                savedContent: normalized,
                isScratchpad: false,
                language: SyntaxLanguage.fromFileName(fileName),
                encoding: encoding,
                lineEnding: lineEnding,
                lastKnownDiskModDate: diskMod
            )
            let insertAt = max(0, documents.firstIndex(where: \.isScratchpad) ?? documents.count)
            documents.insert(doc, at: insertAt)
            selectTab(doc.id)
            recordRecentFile(url)
            NSDocumentController.shared.noteNewRecentDocumentURL(url)
            scheduleSessionSave()
            let fastBadge = doc.isLargeFileMode ? " (Huge-File Fast Viewport)" : ""
            postToast("Opened \(fileName)\(fastBadge)")
        } catch {
            postToast("Failed to open \(url.lastPathComponent): \(error.localizedDescription)")
        }
    }

    @discardableResult
    public func saveFocusedDocument() -> Bool {
        saveDocument(id: focusedDocumentId)
    }

    @discardableResult
    public func saveDocument(id: String) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return false }
        let doc = documents[idx]
        if let url = doc.fileURL, url.lastPathComponent == doc.title {
            return writeDocument(at: idx, to: url)
        } else if let remote = doc.remoteLocation {
            return writeRemoteDocument(at: idx, location: remote)
        } else {
            return saveDocumentAs(id: id)
        }
    }

    @discardableResult
    public func saveFocusedDocumentAs() -> Bool {
        saveDocumentAs(id: focusedDocumentId)
    }

    @discardableResult
    public func saveDocumentAs(id: String) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return false }
        let doc = documents[idx]

        let panel = NSSavePanel()
        panel.title = tr(.saveAs)
        panel.nameFieldStringValue = doc.title
        panel.canCreateDirectories = true
        if let dir = doc.fileURL?.deletingLastPathComponent() ?? mountedFolderURL {
            panel.directoryURL = dir
        }

        guard panel.runModal() == .OK, let targetURL = panel.url else { return false }
        return writeDocument(at: idx, to: targetURL)
    }

    private func writeDocument(at idx: Int, to url: URL) -> Bool {
        let doc = documents[idx]
        let serialized = LineEnding.applyLineEnding(doc.content, target: doc.lineEnding)
        let data = doc.encoding.encode(serialized)
        do {
            try data.write(to: url, options: .atomic)
            documents[idx].fileURL = url
            documents[idx].remoteLocation = nil
            documents[idx].title = url.lastPathComponent
            documents[idx].savedContent = doc.content
            documents[idx].savedEncoding = doc.encoding
            documents[idx].savedLineEnding = doc.lineEnding
            documents[idx].language = SyntaxLanguage.fromFileName(url.lastPathComponent)
            documents[idx].lastKnownDiskModDate = ExternalFileWatcher.inspectDiskMetadata(at: url)?.modificationTime
            externallyModifiedDocumentIds.remove(doc.id)
            recordRecentFile(url)
            NSDocumentController.shared.noteNewRecentDocumentURL(url)
            refreshActiveAnalysisImmediate()
            refreshGitContextIfNeeded(force: true)
            scheduleSessionSave()
            postToast("Saved \(url.lastPathComponent)")
            return true
        } catch {
            postToast("Save failed: \(error.localizedDescription)")
            return false
        }
    }

    public func closeDocument(id: String) {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return }
        let doc = documents[idx]
        guard !doc.isScratchpad else {
            postToast("Scratchpad is permanent and auto-saved")
            return
        }
        guard !doc.isPinned else {
            postToast("\(tr(.unpinTab)): \(doc.title)")
            return
        }

        if doc.isDirty {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = trf(.saveChangesPromptFormat, doc.title)
            alert.informativeText = tr(.saveChangesInformative)
            alert.addButton(withTitle: tr(.save))
            alert.addButton(withTitle: tr(.dontSave))
            alert.addButton(withTitle: tr(.cancel))

            let resp = alert.runModal()
            if resp == .alertThirdButtonReturn {
                return
            } else if resp == .alertFirstButtonReturn {
                if !saveDocument(id: id) { return }
            }
        }

        analysisCache.removeValue(forKey: id)
        documents.removeAll { $0.id == id }
        if documents.isEmpty {
            documents.append(loadOrCreateScratchpadDocument())
        }
        if activeDocumentId == id {
            activeDocumentId = documents.first?.id ?? ""
        }
        if secondaryDocumentId == id {
            secondaryDocumentId = documents.last?.id ?? activeDocumentId
        }
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
    }

    /// Invoked by `NSApplicationDelegate.applicationShouldTerminate`.
    /// When `restoreSessionOnLaunch` is enabled (default, Notepad++ hot-exit style), unsaved tabs and drafts
    /// are automatically persisted to `workspace_session.json` and restored on next launch without nagging.
    public func confirmQuitWithUnsavedDocuments() -> Bool {
        if restoreSessionOnLaunch {
            flushSessionSaveSynchronously()
            return true
        }
        let dirtyDocs = documents.filter(\.isDirty)
        guard !dirtyDocs.isEmpty else { return true }

        let names = dirtyDocs.map(\.title).joined(separator: ", ")
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = trf(.unsavedDocsQuitFormat, dirtyDocs.count)
        alert.informativeText = names
        alert.addButton(withTitle: tr(.saveAllAndQuit))
        alert.addButton(withTitle: tr(.quitWithoutSaving))
        alert.addButton(withTitle: tr(.cancel))

        let resp = alert.runModal()
        if resp == .alertThirdButtonReturn {
            return false
        }
        if resp == .alertFirstButtonReturn {
            for d in dirtyDocs {
                if !saveDocument(id: d.id) {
                    return false
                }
            }
        }
        return true
    }

    // MARK: - Inline Stem-Only Tab Rename

    public func beginRenamingDocument(id: String) {
        guard let doc = documents.first(where: { $0.id == id }), !doc.isScratchpad else { return }
        renamingDocumentId = id
        renameDraftStem = (doc.title as NSString).deletingPathExtension
    }

    public func cancelRenamingDocument() {
        renamingDocumentId = nil
        renameDraftStem = ""
    }

    public func commitRenamingDocument() {
        guard let id = renamingDocumentId,
               let idx = documents.firstIndex(where: { $0.id == id }) else {
            renamingDocumentId = nil
            return
        }
        let newTitle = EditorDocument.normalizedRenamedTitle(
            currentTitle: documents[idx].title,
            userInput: renameDraftStem
        )
        documents[idx].title = newTitle
        documents[idx].language = SyntaxLanguage.fromFileName(newTitle)
        renamingDocumentId = nil
        refreshActiveAnalysisImmediate()
    }

    // MARK: - Disk Browser Folder Mounting

    public func mountProjectFolderWithPanel() {
        let panel = NSOpenPanel()
        panel.title = tr(.mountFolder)
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        mountProjectFolder(url: url)
    }

    public func mountProjectFolder(url: URL) {
        if let prev = activeSecurityScopedFolderURL, prev != url {
            prev.stopAccessingSecurityScopedResource()
            activeSecurityScopedFolderURL = nil
        }
        mountedFolderURL = url
        revealSidebar(section: .diskBrowser)
        reloadDiskBrowserTree()
        scheduleSessionSave()
        postToast("Mounted \(url.lastPathComponent)")
    }

    public func reloadDiskBrowserTree() {
        guard let root = mountedFolderURL else {
            diskBrowserNodes = []
            return
        }
        diskBrowserNodes = Self.loadDirectoryChildren(at: root, depth: 0)
    }

    private static func loadDirectoryChildren(at dirURL: URL, depth: Int) -> [DiskBrowserNode] {
        guard depth <= 4 else { return [] }
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: dirURL,
            includingPropertiesForKeys: [.isDirectoryKey, .isHiddenKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        let sorted = urls.sorted { a, b in
            let aDir = (try? a.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            let bDir = (try? b.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if aDir != bDir { return aDir && !bDir }
            return a.lastPathComponent.localizedStandardCompare(b.lastPathComponent) == .orderedAscending
        }

        return sorted.prefix(250).map { url in
            let vals = try? url.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey])
            let isDir = vals?.isDirectory ?? false
            let size = Int64(vals?.fileSize ?? 0)
            let children: [DiskBrowserNode]? = isDir ? loadDirectoryChildren(at: url, depth: depth + 1) : nil
            return DiskBrowserNode(
                url: url,
                name: url.lastPathComponent,
                isDirectory: isDir,
                depth: depth,
                sizeBytes: size,
                children: children
            )
        }
    }

    // MARK: - Navigation & Code Editing Shortcuts

    public func jumpToLine(_ oneBasedLine: Int) {
        guard let doc = focusedDocument else { return }
        let clamped = min(max(1, oneBasedLine), doc.lineCount)
        let nsRange = doc.nsRangeForLineIndex(clamped - 1)
        if let idx = documents.firstIndex(where: { $0.id == doc.id }) {
            documents[idx].selectionStart = nsRange.location
            documents[idx].selectionEnd = nsRange.location
        }
        scrollJumpRequest = ScrollJumpRequest(documentId: doc.id, utf16Range: nsRange)
    }

    public func jumpToSymbol(_ symbol: AstSymbol) {
        jumpToLine(symbol.lineNumber)
    }

    public func jumpToDiagnostic(_ diagnostic: PowerShellDiagnostic) {
        jumpToLine(diagnostic.lineNumber)
    }

    private func persistScratchpadIfNeeded(at idx: Int) {
        if documents.indices.contains(idx), documents[idx].isScratchpad {
            scheduleScratchpadSave(documents[idx].content)
        }
    }

    /// Computes inclusive 0-based `[startLine, endLine]` for a selection, excluding a trailing line
    /// when a multi-line selection ends cleanly at column 0 after a newline.
    private static func lineSpan(for doc: EditorDocument) -> (startLine: Int, endLine: Int) {
        let s = doc.safeSelectionStart
        let e = doc.safeSelectionEnd
        let startLine = doc.lineIndexForUTF16Offset(s)
        var endLine = doc.lineIndexForUTF16Offset(e)
        if e > s && endLine > startLine {
            let ns = doc.content as NSString
            if e <= ns.length && ns.character(at: e - 1) == 10 {
                endLine -= 1
            }
        }
        return (startLine, endLine)
    }

    private static func selectLineSpan(in doc: inout EditorDocument, startLine: Int, endLine: Int) {
        let startRange = doc.nsRangeForLineIndex(startLine)
        let endRange = doc.nsRangeForLineIndex(endLine)
        doc.selectionStart = startRange.location
        doc.selectionEnd = NSMaxRange(endRange)
    }

    private func guardWritableFocusedDocumentIndex() -> Int? {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return nil }
        if documents[idx].isReadOnly {
            postToast(tr(.readOnlyLockedToast))
            return nil
        }
        return idx
    }

    public func applyQuickFix(_ diagnostic: PowerShellDiagnostic) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let updated = PowerShellEngine.applyDiagnosticQuickFix(
            documentContent: documents[idx].content,
            diagnostic: diagnostic
        )
        documents[idx].content = updated
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        postToast("Applied Quick Fix: \(diagnostic.ruleId)")
    }

    public func applyAllQuickFixes() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let (updated, count) = PowerShellEngine.applyAllQuickFixes(documentContent: documents[idx].content)
        guard count > 0 else {
            postToast("No automatic Quick Fixes needed")
            return
        }
        documents[idx].content = updated
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        postToast("Applied \(count) PSScriptAnalyzer Quick Fix\(count == 1 ? "" : "es")")
    }

    public func duplicateCurrentLine() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(.duplicateLine))
        let doc = documents[idx]
        var lines = doc.lines
        guard !lines.isEmpty else { return }
        let (rawStart, rawEnd) = Self.lineSpan(for: doc)
        let startLine = min(max(0, rawStart), lines.count - 1)
        let endLine = min(max(startLine, rawEnd), lines.count - 1)
        let slice = Array(lines[startLine...endLine])
        lines.insert(contentsOf: slice, at: endLine + 1)
        documents[idx].content = lines.joined(separator: "\n")
        let count = slice.count
        Self.selectLineSpan(in: &documents[idx], startLine: endLine + 1, endLine: endLine + count)
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
    }

    public func deleteCurrentLine() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(.deleteLine))
        let doc = documents[idx]
        var lines = doc.lines
        guard !lines.isEmpty else { return }
        let (rawStart, rawEnd) = Self.lineSpan(for: doc)
        let startLine = min(max(0, rawStart), lines.count - 1)
        let endLine = min(max(startLine, rawEnd), lines.count - 1)
        lines.removeSubrange(startLine...endLine)
        documents[idx].content = lines.isEmpty ? "" : lines.joined(separator: "\n")
        let targetLine = min(startLine, max(0, documents[idx].lines.count - 1))
        let targetRange = documents[idx].nsRangeForLineIndex(targetLine)
        documents[idx].selectionStart = targetRange.location
        documents[idx].selectionEnd = targetRange.location
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
    }

    public func selectCurrentLine() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let doc = documents[idx]
        let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
        let r = doc.nsRangeForLineIndex(lineIdx)
        documents[idx].selectionStart = r.location
        documents[idx].selectionEnd = NSMaxRange(r)
        scrollJumpRequest = ScrollJumpRequest(documentId: doc.id, utf16Range: r)
    }

    public func toggleCommentOnSelection() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(.toggleComment))
        let doc = documents[idx]
        let hadMultiSelection = doc.safeSelectionEnd > doc.safeSelectionStart
        var lines = doc.lines
        let (startLine, endLine) = Self.lineSpan(for: doc)
        guard startLine <= endLine, endLine < lines.count else { return }

        if let prefix = doc.language.singleLineCommentPrefix {
            let nonBlankSlice = (startLine...endLine).map { lines[$0] }.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            let allCommented = !nonBlankSlice.isEmpty && nonBlankSlice.allSatisfy {
                $0.trimmingCharacters(in: .whitespaces).hasPrefix(prefix)
            }

            for i in startLine...endLine {
                if allCommented {
                    if let range = lines[i].range(of: prefix + " ") {
                        lines[i].removeSubrange(range)
                    } else if let range = lines[i].range(of: prefix) {
                        lines[i].removeSubrange(range)
                    }
                } else {
                    lines[i] = "\(prefix) \(lines[i])"
                }
            }
        } else {
            // Block HTML/XML/Markdown comments (`<!-- ... -->`)
            let nonBlankSlice = (startLine...endLine).map { lines[$0] }.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            let allCommented = !nonBlankSlice.isEmpty && nonBlankSlice.allSatisfy {
                let t = $0.trimmingCharacters(in: .whitespaces)
                return t.hasPrefix("<!--") && t.hasSuffix("-->")
            }
            for i in startLine...endLine {
                let t = lines[i].trimmingCharacters(in: .whitespaces)
                guard !t.isEmpty else { continue }
                if allCommented {
                    lines[i] = lines[i]
                        .replacingOccurrences(of: "<!-- ", with: "")
                        .replacingOccurrences(of: " -->", with: "")
                        .replacingOccurrences(of: "<!--", with: "")
                        .replacingOccurrences(of: "-->", with: "")
                } else {
                    lines[i] = "<!-- \(lines[i]) -->"
                }
            }
        }

        documents[idx].content = lines.joined(separator: "\n")
        if hadMultiSelection || startLine < endLine {
            Self.selectLineSpan(in: &documents[idx], startLine: startLine, endLine: endLine)
        } else {
            let lineRange = documents[idx].nsRangeForLineIndex(startLine)
            documents[idx].selectionStart = NSMaxRange(lineRange)
            documents[idx].selectionEnd = NSMaxRange(lineRange)
        }
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
    }

    public func indentSelection(outdent: Bool) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(outdent ? .outdentSelection : .indentSelection))
        let doc = documents[idx]
        let hadMultiSelection = doc.safeSelectionEnd > doc.safeSelectionStart
        let spaces = String(repeating: " ", count: max(1, tabWidth))
        var lines = doc.lines
        let (startLine, endLine) = Self.lineSpan(for: doc)
        guard startLine <= endLine, endLine < lines.count else { return }

        var firstLineDelta = 0
        for i in startLine...endLine {
            let beforeLen = (lines[i] as NSString).length
            if outdent {
                if lines[i].hasPrefix(spaces) {
                    lines[i].removeFirst(spaces.count)
                } else if lines[i].hasPrefix("\t") {
                    lines[i].removeFirst()
                } else {
                    let lead = lines[i].prefix(while: { $0 == " " }).count
                    if lead > 0 { lines[i].removeFirst(min(lead, tabWidth)) }
                }
            } else {
                lines[i] = spaces + lines[i]
            }
            if i == startLine {
                firstLineDelta = (lines[i] as NSString).length - beforeLen
            }
        }
        documents[idx].content = lines.joined(separator: "\n")
        if hadMultiSelection || startLine < endLine {
            Self.selectLineSpan(in: &documents[idx], startLine: startLine, endLine: endLine)
        } else {
            let newCursor = max(0, doc.safeSelectionStart + firstLineDelta)
            documents[idx].selectionStart = newCursor
            documents[idx].selectionEnd = newCursor
        }
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
    }

    public func zoomIn() { fontSize = min(32.0, fontSize + 1.0) }
    public func zoomOut() { fontSize = max(9.0, fontSize - 1.0) }
    public func zoomReset() { fontSize = 13.5 }

    // MARK: - Direct BBEdit Menu Bar Text Transformations

    public func applyQuickStepToSelectionOrDocument(_ step: TextFactoryStep) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.pipeline([step], label: step.operationType.title))
        let doc = documents[idx]
        let selStart = doc.safeSelectionStart
        let selEnd = doc.safeSelectionEnd
        let hasSelection = selEnd > selStart

        let targetInput = hasSelection ? doc.selectedText : doc.content
        let result = TextTransformEngine.executePipeline(
            inputText: targetInput,
            steps: [step],
            documentLanguage: doc.language
        )

        if hasSelection {
            let ns = doc.content as NSString
            documents[idx].content = ns.replacingCharacters(
                in: NSRange(location: selStart, length: selEnd - selStart),
                with: result.transformedText
            )
            let newEnd = selStart + (result.transformedText as NSString).length
            documents[idx].selectionStart = selStart
            documents[idx].selectionEnd = newEnd
        } else {
            documents[idx].content = result.transformedText
        }

        if let le = result.targetLineEnding {
            documents[idx].lineEnding = le
        }

        persistScratchpadIfNeeded(at: idx)

        for extra in result.extractedDocuments {
            let newDoc = EditorDocument(title: extra.title, content: extra.content, savedContent: "", language: .plainText)
            documents.insert(newDoc, at: max(0, documents.count - 1))
        }

        refreshActiveAnalysisImmediate()
        postToast(step.operationType.title)
    }

    public func runFullTextFactoryPipeline() {
        switch textFactoryScope {
        case .selection:
            guard let idx = guardWritableFocusedDocumentIndex() else { return }
            recordMacroActionIfActive(.pipeline(textFactorySteps))
            let doc = documents[idx]
            let selStart = doc.safeSelectionStart
            let selEnd = doc.safeSelectionEnd
            guard selEnd > selStart else {
                postToast("Select text first or switch scope to Active Document")
                return
            }
            let result = TextTransformEngine.executePipeline(
                inputText: doc.selectedText,
                steps: textFactorySteps,
                documentLanguage: doc.language
            )
            let ns = doc.content as NSString
            documents[idx].content = ns.replacingCharacters(
                in: NSRange(location: selStart, length: selEnd - selStart),
                with: result.transformedText
            )
            documents[idx].selectionStart = selStart
            documents[idx].selectionEnd = selStart + (result.transformedText as NSString).length
            if let le = result.targetLineEnding { documents[idx].lineEnding = le }
            persistScratchpadIfNeeded(at: idx)
            for extra in result.extractedDocuments {
                let newDoc = EditorDocument(title: extra.title, content: extra.content, savedContent: "", language: .plainText)
                documents.insert(newDoc, at: max(0, documents.count - 1))
            }
            refreshActiveAnalysisImmediate()
            postToast("\(result.summary) (Selection)")

        case .activeDocument:
            guard let idx = guardWritableFocusedDocumentIndex() else { return }
            recordMacroActionIfActive(.pipeline(textFactorySteps))
            let doc = documents[idx]
            let result = TextTransformEngine.executePipeline(
                inputText: doc.content,
                steps: textFactorySteps,
                documentLanguage: doc.language
            )
            documents[idx].content = result.transformedText
            if let le = result.targetLineEnding {
                documents[idx].lineEnding = le
            }
            persistScratchpadIfNeeded(at: idx)
            for extra in result.extractedDocuments {
                let newDoc = EditorDocument(title: extra.title, content: extra.content, savedContent: "", language: .plainText)
                documents.insert(newDoc, at: max(0, documents.count - 1))
                activeDocumentId = newDoc.id
            }
            refreshActiveAnalysisImmediate()
            postToast(result.summary)

        case .allOpenDocuments:
            var transformedTabs = 0
            var extracted: [EditorDocument] = []
            for idx in documents.indices where !documents[idx].isScratchpad && !documents[idx].isReadOnly {
                let doc = documents[idx]
                let result = TextTransformEngine.executePipeline(
                    inputText: doc.content,
                    steps: textFactorySteps,
                    documentLanguage: doc.language
                )
                documents[idx].content = result.transformedText
                if let le = result.targetLineEnding {
                    documents[idx].lineEnding = le
                }
                transformedTabs += 1
                for extra in result.extractedDocuments {
                    extracted.append(
                        EditorDocument(title: "\(doc.title)-\(extra.title)", content: extra.content, savedContent: "", language: .plainText)
                    )
                }
            }
            for newDoc in extracted {
                documents.insert(newDoc, at: max(0, documents.count - 1))
            }
            refreshActiveAnalysisImmediate()
            scheduleSessionSave()
            postToast("Applied pipeline across \(transformedTabs) open document\(transformedTabs == 1 ? "" : "s")")

        case .mountedFolder:
            guard let root = mountedFolderURL else {
                postToast("Mount a project folder first to run batch Text Factory")
                return
            }
            switch TextTransformEngine.executePipelineInDirectory(
                rootURL: root,
                steps: textFactorySteps,
                fileFilter: searchOptions.fileFilter
            ) {
            case .success(let stats):
                syncOpenDiskDocumentsAfterBatchOperation()
                refreshActiveAnalysisImmediate()
                postToast("Batch Text Factory modified \(stats.filesModified) of \(stats.filesScanned) file(s)")
            case .failure(let err):
                postToast("Batch Text Factory failed: \(err.localizedDescription)")
            }
        }
    }

    public func applyEncodingUtility(
        _ transform: (String) -> String,
        label: String,
        validateBase64: Bool = false,
        macroOperation: MacroQuickOperation? = nil
    ) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        if let macroOp = macroOperation {
            recordMacroActionIfActive(.operation(macroOp))
        }
        let doc = documents[idx]
        let s = doc.safeSelectionStart
        let e = doc.safeSelectionEnd
        let hasSelection = e > s
        let source = hasSelection ? doc.selectedText : doc.content

        if validateBase64 {
            let cleaned = source.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty, Data(base64Encoded: cleaned, options: [.ignoreUnknownCharacters]) != nil else {
                postToast("Input is not valid Base64 text")
                return
            }
        }

        let replaced = transform(source)
        if hasSelection {
            let ns = doc.content as NSString
            documents[idx].content = ns.replacingCharacters(in: NSRange(location: s, length: e - s), with: replaced)
            documents[idx].selectionStart = s
            documents[idx].selectionEnd = s + (replaced as NSString).length
        } else {
            documents[idx].content = replaced
        }
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
        scheduleSessionSave()
        postToast(label)
    }

    // MARK: - Notepad++ Line Operations, Blank Operations & Bookmark Line Filtering

    public func moveSelectedLines(up: Bool) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(up ? .moveLineUp : .moveLineDown))
        let doc = documents[idx]
        let sel = NSRange(location: doc.safeSelectionStart, length: max(0, doc.safeSelectionEnd - doc.safeSelectionStart))
        let res = TextTransformEngine.moveLines(doc.content, selectionRange: sel, moveUp: up)
        guard res.updatedText != doc.content else { return }
        documents[idx].content = res.updatedText
        documents[idx].selectionStart = res.newSelection.location
        documents[idx].selectionEnd = NSMaxRange(res.newSelection)
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
        scheduleSessionSave()
    }

    public func joinSelectedOrCurrentLines() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.operation(.joinLines))
        let doc = documents[idx]
        let ns = doc.content as NSString
        if doc.safeSelectionEnd > doc.safeSelectionStart {
            let lineSpan = ns.lineRange(for: NSRange(location: doc.safeSelectionStart, length: doc.safeSelectionEnd - doc.safeSelectionStart))
            let slice = ns.substring(with: lineSpan)
            let hasTrailingNL = slice.hasSuffix("\n")
            let body = hasTrailingNL ? String(slice.dropLast()) : slice
            let joined = TextTransformEngine.joinLines(body) + (hasTrailingNL ? "\n" : "")
            documents[idx].content = ns.replacingCharacters(in: lineSpan, with: joined)
            documents[idx].selectionStart = lineSpan.location
            documents[idx].selectionEnd = lineSpan.location + (joined as NSString).length - (hasTrailingNL ? 1 : 0)
        } else {
            let curLineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            guard curLineIdx + 1 < doc.lineCount else { return }
            let r1 = doc.nsRangeForLineIndex(curLineIdx)
            let r2 = doc.nsRangeForLineIndex(curLineIdx + 1)
            let combinedRange = NSRange(location: r1.location, length: NSMaxRange(r2) - r1.location)
            let joined = TextTransformEngine.joinLines(ns.substring(with: combinedRange))
            documents[idx].content = ns.replacingCharacters(in: combinedRange, with: joined)
            documents[idx].selectionStart = r1.location + r1.length
            documents[idx].selectionEnd = documents[idx].selectionStart
        }
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
        scheduleSessionSave()
        postToast(tr(.joinLines))
    }

    public func bookmarkMatchingLinesInDocument() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        guard !searchOptions.query.isEmpty else {
            postToast("Enter a search query first to bookmark matching lines")
            return
        }
        recordMacroActionIfActive(.bookmarkMatching(searchOptions))
        let matchedLines = TextTransformEngine.bookmarkLinesMatching(documents[idx].content, options: searchOptions)
        guard !matchedLines.isEmpty else {
            postToast("No lines matched '\(searchOptions.query)'")
            return
        }
        documents[idx].bookmarkedLines.formUnion(matchedLines)
        scheduleSessionSave()
        postToast("Bookmarked \(matchedLines.count) matching line\(matchedLines.count == 1 ? "" : "s")")
    }

    public func copyBookmarkedLinesInDocument() {
        guard let doc = focusedDocument else { return }
        let extracted = TextTransformEngine.extractBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
        guard !extracted.isEmpty else {
            postToast("No bookmarked lines to copy")
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(extracted, forType: .string)
        postToast("Copied \(doc.bookmarkedLines.count) bookmarked line\(doc.bookmarkedLines.count == 1 ? "" : "s")")
    }

    public func cutBookmarkedLinesInDocument() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let doc = documents[idx]
        let extracted = TextTransformEngine.extractBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
        guard !extracted.isEmpty else {
            postToast("No bookmarked lines to cut")
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(extracted, forType: .string)
        recordMacroActionIfActive(.operation(.deleteBookmarkedLines))
        let res = TextTransformEngine.deleteBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
        documents[idx].content = res.updatedText
        documents[idx].bookmarkedLines.removeAll()
        documents[idx].selectionStart = min(documents[idx].selectionStart, (res.updatedText as NSString).length)
        documents[idx].selectionEnd = documents[idx].selectionStart
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
        postToast("Cut \(res.removedCount) bookmarked line\(res.removedCount == 1 ? "" : "s")")
    }

    public func deleteBookmarkedLinesInDocument() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let doc = documents[idx]
        guard !doc.bookmarkedLines.isEmpty else {
            postToast("No bookmarked lines to delete")
            return
        }
        recordMacroActionIfActive(.operation(.deleteBookmarkedLines))
        let res = TextTransformEngine.deleteBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
        documents[idx].content = res.updatedText
        documents[idx].bookmarkedLines.removeAll()
        documents[idx].selectionStart = min(documents[idx].selectionStart, (res.updatedText as NSString).length)
        documents[idx].selectionEnd = documents[idx].selectionStart
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
        postToast("Deleted \(res.removedCount) bookmarked line\(res.removedCount == 1 ? "" : "s")")
    }

    public func keepOnlyBookmarkedLinesInDocument() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let doc = documents[idx]
        guard !doc.bookmarkedLines.isEmpty else {
            postToast("No bookmarked lines to keep")
            return
        }
        recordMacroActionIfActive(.operation(.keepOnlyBookmarkedLines))
        let res = TextTransformEngine.keepOnlyBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
        documents[idx].content = res.updatedText
        documents[idx].bookmarkedLines = res.keptCount > 0 ? Set(1...res.keptCount) : []
        documents[idx].selectionStart = 0
        documents[idx].selectionEnd = 0
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
        postToast("Kept \(res.keptCount) bookmarked line\(res.keptCount == 1 ? "" : "s")")
    }

    public func invertBookmarksInFocusedDocument() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        recordMacroActionIfActive(.operation(.invertBookmarks))
        documents[idx].bookmarkedLines = TextTransformEngine.invertBookmarks(
            lineCount: documents[idx].lineCount,
            bookmarkedLines: documents[idx].bookmarkedLines
        )
        scheduleSessionSave()
        postToast("Inverted bookmarks (\(documents[idx].bookmarkedLines.count) active)")
    }

    // MARK: - Find & Replace Actions

    public func evaluateDocumentSearch() {
        guard let doc = focusedDocument else {
            documentMatches = []
            return
        }
        let selRange = (searchOptions.searchInSelectionOnly && doc.safeSelectionEnd > doc.safeSelectionStart)
            ? NSRange(location: doc.safeSelectionStart, length: doc.safeSelectionEnd - doc.safeSelectionStart)
            : nil
        switch FindReplaceEngine.findAllMatches(in: doc.content, options: searchOptions, selectionRange: selRange) {
        case .success(let matches):
            documentMatches = matches
            searchErrorMessage = nil
            activeMatchIndex = min(max(0, activeMatchIndex), max(0, matches.count - 1))
        case .failure(let err):
            documentMatches = []
            searchErrorMessage = err.localizedDescription
        }
    }

    public func jumpToSearchMatch(_ match: SearchMatch) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        if let mIdx = documentMatches.firstIndex(where: { $0.id == match.id }) {
            activeMatchIndex = mIdx
        }
        documents[idx].selectionStart = match.nsRange.location
        documents[idx].selectionEnd = NSMaxRange(match.nsRange)
        scrollJumpRequest = ScrollJumpRequest(documentId: documents[idx].id, utf16Range: match.nsRange)
    }

    public func findNextMatch(forward: Bool = true) {
        evaluateDocumentSearch()
        guard !documentMatches.isEmpty,
              let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let doc = documents[idx]
        let curSel = NSRange(location: doc.safeSelectionStart, length: max(0, doc.safeSelectionEnd - doc.safeSelectionStart))
        let currentMatch = documentMatches[min(activeMatchIndex, documentMatches.count - 1)]

        if curSel != currentMatch.nsRange {
            // Jump to the first/current match after cursor before stepping past index 0
            if forward {
                if let nextIdx = documentMatches.firstIndex(where: { $0.nsRange.location >= doc.safeSelectionStart }) {
                    activeMatchIndex = nextIdx
                } else if searchOptions.wrapAround {
                    activeMatchIndex = 0
                } else {
                    postToast("Reached end of document")
                    return
                }
            } else {
                if let prevIdx = documentMatches.lastIndex(where: { $0.nsRange.location <= doc.safeSelectionStart }) {
                    activeMatchIndex = prevIdx
                } else if searchOptions.wrapAround {
                    activeMatchIndex = documentMatches.count - 1
                } else {
                    postToast("Reached beginning of document")
                    return
                }
            }
        } else {
            if forward {
                if activeMatchIndex + 1 < documentMatches.count {
                    activeMatchIndex += 1
                } else if searchOptions.wrapAround {
                    activeMatchIndex = 0
                } else {
                    postToast("Reached end of document")
                    return
                }
            } else {
                if activeMatchIndex > 0 {
                    activeMatchIndex -= 1
                } else if searchOptions.wrapAround {
                    activeMatchIndex = documentMatches.count - 1
                } else {
                    postToast("Reached beginning of document")
                    return
                }
            }
        }

        let match = documentMatches[activeMatchIndex]
        documents[idx].selectionStart = match.nsRange.location
        documents[idx].selectionEnd = NSMaxRange(match.nsRange)
        scrollJumpRequest = ScrollJumpRequest(documentId: doc.id, utf16Range: match.nsRange)
    }

    public func replaceCurrentMatch() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        evaluateDocumentSearch()
        guard !documentMatches.isEmpty else { return }
        let match = documentMatches[min(activeMatchIndex, documentMatches.count - 1)]
        switch FindReplaceEngine.replaceSingleMatch(
            in: documents[idx].content,
            match: match,
            options: searchOptions
        ) {
        case .success(let res):
            documents[idx].content = res.updatedText
            documents[idx].selectionStart = res.updatedCursorOffset
            documents[idx].selectionEnd = res.updatedCursorOffset
            persistScratchpadIfNeeded(at: idx)
            evaluateDocumentSearch()
            refreshActiveAnalysis()
        case .failure(let err):
            searchErrorMessage = err.localizedDescription
        }
    }

    public func replaceAllInDocument() {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        recordMacroActionIfActive(.replaceAll(searchOptions))
        let doc = documents[idx]
        let selRange = (searchOptions.searchInSelectionOnly && doc.safeSelectionEnd > doc.safeSelectionStart)
            ? NSRange(location: doc.safeSelectionStart, length: doc.safeSelectionEnd - doc.safeSelectionStart)
            : nil
        switch FindReplaceEngine.replaceAllMatches(
            in: doc.content,
            options: searchOptions,
            selectionRange: selRange
        ) {
        case .success(let res):
            documents[idx].content = res.updatedText
            persistScratchpadIfNeeded(at: idx)
            evaluateDocumentSearch()
            refreshActiveAnalysis()
            postToast("Replaced \(res.replacedCount) occurrence\(res.replacedCount == 1 ? "" : "s")")
        case .failure(let err):
            searchErrorMessage = err.localizedDescription
        }
    }

    public func extractMatchesToNewDocument() {
        guard let doc = focusedDocument else { return }
        if case .success(let res) = FindReplaceEngine.extractMatchesToText(in: doc.content, options: searchOptions),
           res.matchCount > 0 {
            let extracted = EditorDocument(
                title: "Extracted-\(res.matchCount)-Matches.txt",
                content: res.extractedContent,
                savedContent: "",
                language: .plainText
            )
            documents.insert(extracted, at: max(0, documents.count - 1))
            selectTab(extracted.id)
            showFindReplaceSheet = false
            postToast("Extracted \(res.matchCount) matches to \(extracted.title)")
        } else {
            postToast("No matches found to extract")
        }
    }

    public func runMultiFileSearch() {
        guard let root = mountedFolderURL else {
            searchErrorMessage = "Mount a project folder first to search across files."
            return
        }
        switch FindReplaceEngine.searchInDirectory(rootURL: root, options: searchOptions) {
        case .success(let results):
            multiFileMatches = results
            searchErrorMessage = nil
        case .failure(let err):
            multiFileMatches = []
            searchErrorMessage = err.localizedDescription
        }
    }

    public func previewMultiFileReplace() {
        guard let root = mountedFolderURL else {
            searchErrorMessage = "Mount a project folder first to preview multi-file replacements."
            return
        }
        switch FindReplaceEngine.previewReplaceInDirectory(rootURL: root, options: searchOptions) {
        case .success(let items):
            multiFileReplacePreviews = items
            searchErrorMessage = nil
            showMultiFileReplacePreview = true
            if items.isEmpty {
                postToast("No matching files require replacement")
            }
        case .failure(let err):
            multiFileReplacePreviews = []
            searchErrorMessage = err.localizedDescription
        }
    }

    public func toggleMultiFilePreviewSelection(path: String) {
        guard let idx = multiFileReplacePreviews.firstIndex(where: { $0.fileURL.path == path }) else { return }
        multiFileReplacePreviews[idx].isSelected.toggle()
    }

    public func commitPreviewedMultiFileReplace() {
        let selectedPaths = Set(multiFileReplacePreviews.filter(\.isSelected).map(\.fileURL.path))
        guard !selectedPaths.isEmpty else {
            postToast("Select at least one file to apply replacements")
            return
        }
        runMultiFileReplaceAll(selectedPaths: selectedPaths)
        showMultiFileReplacePreview = false
    }

    public func runMultiFileReplaceAll(selectedPaths: Set<String>? = nil) {
        guard let root = mountedFolderURL else { return }
        switch FindReplaceEngine.replaceInDirectory(rootURL: root, options: searchOptions, selectedFilePaths: selectedPaths) {
        case .success(let res):
            syncOpenDiskDocumentsAfterBatchOperation()
            runMultiFileSearch()
            multiFileReplacePreviews = []
            refreshActiveAnalysisImmediate()
            postToast("Modified \(res.filesModified) files (\(res.totalReplacements) replacements)")
        case .failure(let err):
            searchErrorMessage = err.localizedDescription
        }
    }

    private func syncOpenDiskDocumentsAfterBatchOperation() {
        for idx in documents.indices {
            guard !documents[idx].isScratchpad, let url = documents[idx].fileURL,
                  let data = try? Data(contentsOf: url) else { continue }
            let (rawText, encoding) = DocumentEncoding.decode(data)
            let normalized = LineEnding.normalizeToLf(rawText)
            if documents[idx].content != normalized {
                documents[idx].content = normalized
                documents[idx].savedContent = normalized
                documents[idx].encoding = encoding
                documents[idx].savedEncoding = encoding
                documents[idx].lastKnownDiskModDate = ExternalFileWatcher.inspectDiskMetadata(at: url)?.modificationTime
            }
        }
    }

    // MARK: - Side-by-Side Diff & Hunk Merge

    public func openDiffTool() {
        if diffLeftDocumentId.isEmpty || !documents.contains(where: { $0.id == diffLeftDocumentId }) {
            diffLeftDocumentId = activeDocumentId
        }
        if diffRightDocumentId.isEmpty || !documents.contains(where: { $0.id == diffRightDocumentId }) || diffRightDocumentId == diffLeftDocumentId {
            diffRightDocumentId = documents.first(where: { $0.id != diffLeftDocumentId })?.id ?? activeDocumentId
        }
        recomputeDiff()
        showDiffSheet = true
    }

    public func swapDiffDocuments() {
        let tmp = diffLeftDocumentId
        diffLeftDocumentId = diffRightDocumentId
        diffRightDocumentId = tmp
        recomputeDiff()
    }

    public func recomputeDiff() {
        let leftDoc = documents.first(where: { $0.id == diffLeftDocumentId }) ?? documents.first
        let rightDoc = documents.first(where: { $0.id == diffRightDocumentId }) ?? documents.last
        guard let l = leftDoc, let r = rightDoc else { return }
        currentDiffResult = DiffEngine.computeDiff(
            leftText: l.content,
            rightText: r.content,
            leftDocumentId: l.id,
            rightDocumentId: r.id,
            leftTitle: l.title,
            rightTitle: r.title
        )
    }

    public func mergeDiffRow(rowIndex: Int, rightToLeft: Bool) {
        guard let diff = currentDiffResult else { return }
        if rightToLeft {
            guard let leftId = diff.leftDocumentId,
                  let idx = documents.firstIndex(where: { $0.id == leftId }) else { return }
            documents[idx].content = DiffEngine.mergeRowRightToLeft(diff: diff, rowIndex: rowIndex)
            persistScratchpadIfNeeded(at: idx)
        } else {
            guard let rightId = diff.rightDocumentId,
                  let idx = documents.firstIndex(where: { $0.id == rightId }) else { return }
            documents[idx].content = DiffEngine.mergeRowLeftToRight(diff: diff, rowIndex: rowIndex)
            persistScratchpadIfNeeded(at: idx)
        }
        recomputeDiff()
        refreshActiveAnalysisImmediate()
    }

    // MARK: - Clippings Insertion & Management

    public func insertClipping(_ clipping: Clipping) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let clipboard = NSPasteboard.general.string(forType: .string) ?? ""
        let updated = ClippingsManager.applyClippingToDocument(
            documents[idx],
            clipping: clipping,
            clipboardText: clipboard
        )
        documents[idx] = updated
        persistScratchpadIfNeeded(at: idx)
        let selLen = max(0, updated.selectionEnd - updated.selectionStart)
        scrollJumpRequest = ScrollJumpRequest(
            documentId: updated.id,
            utf16Range: NSRange(location: updated.selectionStart, length: selLen)
        )
        refreshActiveAnalysisImmediate()
        postToast("Inserted clipping: \(clipping.name)")
    }

    public func addCustomClipping(name: String, prefix: String, description: String, body: String, language: SyntaxLanguage) {
        let clip = Clipping(
            name: name,
            triggerPrefix: prefix,
            category: .userCustom,
            description: description,
            templateBody: body,
            syntaxLanguage: language,
            isBuiltIn: false
        )
        customClippings.append(clip)
        saveCustomClippings()
        postToast("Saved custom clipping '\(name)'")
    }

    public func deleteCustomClipping(id: String) {
        customClippings.removeAll { $0.id == id }
        saveCustomClippings()
    }

    // MARK: - v1.4.0 PowerShell Runner & BBEdit Worksheet Execution

    public func runActiveScript() {
        guard let doc = focusedDocument else { return }
        executeCodeInRunner(
            code: doc.content,
            language: doc.language,
            workingDirectory: doc.fileURL?.deletingLastPathComponent() ?? mountedFolderURL,
            lineNumberBaseOffset: 0
        )
    }

    public func runSelectionOrCurrentLine() {
        guard let doc = focusedDocument else { return }
        let code: String
        let lineOffset: Int
        if doc.safeSelectionEnd > doc.safeSelectionStart {
            code = doc.selectedText
            lineOffset = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
        } else {
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            let lines = doc.lines
            code = lines.indices.contains(lineIdx) ? lines[lineIdx] : ""
            lineOffset = lineIdx
        }
        executeCodeInRunner(
            code: code,
            language: doc.language,
            workingDirectory: doc.fileURL?.deletingLastPathComponent() ?? mountedFolderURL,
            lineNumberBaseOffset: lineOffset
        )
    }

    public func evaluateWorksheetInline() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let doc = documents[idx]
        let selStart = doc.safeSelectionStart
        let selEnd = doc.safeSelectionEnd
        let hasSel = selEnd > selStart
        let codeToEval: String
        let lineOffset: Int
        if hasSel {
            codeToEval = doc.selectedText
            lineOffset = doc.lineIndexForUTF16Offset(selStart)
        } else {
            let lineIdx = doc.lineIndexForUTF16Offset(selStart)
            let lines = doc.lines
            codeToEval = lines.indices.contains(lineIdx) ? lines[lineIdx] : ""
            lineOffset = lineIdx
        }
        let selRange = NSRange(location: selStart, length: max(0, selEnd - selStart))
        let docId = doc.id
        let lang = doc.language
        let workDir = doc.fileURL?.deletingLastPathComponent() ?? mountedFolderURL

        isScriptRunning = true
        let token = ScriptRunCancellationToken()
        activeCancellationToken = token

        Task { [weak self] in
            let res = await Task.detached(priority: .userInitiated) {
                PowerShellRunnerEngine.executeScript(
                    code: codeToEval,
                    language: lang,
                    workingDirectory: workDir,
                    lineNumberBaseOffset: lineOffset,
                    cancellationToken: token
                )
            }.value
            guard let self, let curIdx = self.documents.firstIndex(where: { $0.id == docId }) else { return }
            self.isScriptRunning = false
            self.activeCancellationToken = nil
            self.lastExecutionResult = res
            let formatted = PowerShellRunnerEngine.formatWorksheetInsertion(
                in: self.documents[curIdx].content,
                selectionRange: selRange,
                result: res
            )
            self.documents[curIdx].content = formatted.updatedText
            self.documents[curIdx].selectionStart = formatted.updatedSelection.location
            self.documents[curIdx].selectionEnd = NSMaxRange(formatted.updatedSelection)
            self.persistScratchpadIfNeeded(at: curIdx)
            self.refreshActiveAnalysis()
            self.scheduleSessionSave()
            self.postToast("Worksheet evaluated (\(res.durationMs) ms)")
        }
    }

    private func executeCodeInRunner(
        code: String,
        language: SyntaxLanguage,
        workingDirectory: URL?,
        lineNumberBaseOffset: Int
    ) {
        activeCancellationToken?.cancel()
        let token = ScriptRunCancellationToken()
        activeCancellationToken = token
        isScriptRunning = true
        showRunnerDrawer = true

        Task { [weak self] in
            let res = await Task.detached(priority: .userInitiated) {
                PowerShellRunnerEngine.executeScript(
                    code: code,
                    language: language,
                    workingDirectory: workingDirectory,
                    lineNumberBaseOffset: lineNumberBaseOffset,
                    cancellationToken: token
                )
            }.value
            guard let self else { return }
            self.isScriptRunning = false
            self.activeCancellationToken = nil
            self.lastExecutionResult = res
        }
    }

    public func cancelRunningScript() {
        activeCancellationToken?.cancel()
        activeCancellationToken = nil
        isScriptRunning = false
        postToast("Cancelled running script")
    }

    public func clearRunnerOutput() {
        lastExecutionResult = nil
    }

    public func jumpToExecutionOutputLine(_ outputLine: ScriptOutputLine) {
        guard let loc = outputLine.location else { return }
        if let path = loc.filePath, FileManager.default.fileExists(atPath: path) {
            openFile(at: URL(fileURLWithPath: path))
        }
        jumpToLineAndColumn(oneBasedLine: loc.lineNumber, oneBasedColumn: loc.columnNumber)
    }

    public func jumpToLineAndColumn(oneBasedLine: Int, oneBasedColumn: Int) {
        guard let doc = focusedDocument,
              let idx = documents.firstIndex(where: { $0.id == doc.id }) else { return }
        let clampedLine = min(max(1, oneBasedLine), doc.lineCount)
        let lineRange = doc.nsRangeForLineIndex(clampedLine - 1)
        let colOffset = min(max(0, oneBasedColumn - 1), lineRange.length)
        let targetLoc = lineRange.location + colOffset
        let targetRange = NSRange(location: targetLoc, length: 0)
        documents[idx].selectionStart = targetLoc
        documents[idx].selectionEnd = targetLoc
        scrollJumpRequest = ScrollJumpRequest(documentId: doc.id, utf16Range: targetRange)
    }

    // MARK: - v1.4.0 Saved Text Factory Presets

    private func loadCustomTextFactoryPresets() {
        guard let data = try? Data(contentsOf: customPresetsFileURL),
              let decoded = try? JSONDecoder().decode([SavedTextFactoryPreset].self, from: data) else {
            return
        }
        customTextFactoryPresets = decoded
    }

    private func saveCustomTextFactoryPresets() {
        guard let data = try? JSONEncoder().encode(customTextFactoryPresets) else { return }
        try? data.write(to: customPresetsFileURL, options: .atomic)
    }

    public func saveCurrentPipelineAsPreset(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let preset = SavedTextFactoryPreset(name: trimmed, steps: textFactorySteps, isBuiltIn: false)
        customTextFactoryPresets.removeAll { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }
        customTextFactoryPresets.append(preset)
        saveCustomTextFactoryPresets()
        postToast("Saved Text Factory preset '\(trimmed)'")
    }

    public func loadTextFactoryPreset(_ preset: SavedTextFactoryPreset) {
        textFactorySteps = preset.steps.map { step in
            var copy = step
            copy.id = UUID().uuidString
            return copy
        }
        postToast("Loaded preset '\(preset.name)'")
    }

    public func deleteTextFactoryPreset(id: String) {
        customTextFactoryPresets.removeAll { $0.id == id }
        saveCustomTextFactoryPresets()
    }

    public func moveTextFactoryStep(id: String, delta: Int) {
        guard let idx = textFactorySteps.firstIndex(where: { $0.id == id }) else { return }
        let target = idx + delta
        guard textFactorySteps.indices.contains(target) else { return }
        textFactorySteps.swapAt(idx, target)
    }

    // MARK: - v1.4.0 Column / Rectangular Block Editing & Line Bookmarks

    public func openColumnEditSheet() {
        if let doc = focusedDocument {
            let (startLn, endLn) = Self.lineSpan(for: doc)
            let (_, curCol) = doc.cursorLineAndColumn()
            columnBlockSpec = ColumnBlockSpec(
                startLine: startLn + 1,
                endLine: max(startLn + 1, endLn + 1),
                startColumn: curCol,
                endColumn: max(curCol, curCol + 4)
            )
        }
        showColumnEditSheet = true
    }

    public func updateColumnSpecFromMultiRanges(documentId: String, ranges: [NSRange]) {
        guard ranges.count > 1,
              let doc = documents.first(where: { $0.id == documentId }),
              let first = ranges.first,
              let last = ranges.last else { return }
        let startLine = doc.lineIndexForUTF16Offset(first.location) + 1
        let endLine = doc.lineIndexForUTF16Offset(last.location) + 1
        let lineStart = doc.nsRangeForLineIndex(startLine - 1).location
        let startCol = max(1, (first.location - lineStart) + 1)
        let endCol = max(startCol, startCol + max(0, first.length - 1))
        columnBlockSpec = ColumnBlockSpec(
            startLine: startLine,
            endLine: endLine,
            startColumn: startCol,
            endColumn: endCol
        )
    }

    public func applyColumnBlockOperation(
        action: ColumnEditAction,
        insertText: String,
        startNumber: Int = 1,
        stepNumber: Int = 1,
        zeroPadWidth: Int = 0
    ) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        documents[idx].content = TextTransformEngine.applyColumnEdit(
            documents[idx].content,
            spec: columnBlockSpec,
            action: action,
            insertText: insertText,
            startNumber: startNumber,
            stepNumber: stepNumber,
            zeroPadWidth: zeroPadWidth
        )
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
        postToast("\(action.rawValue) (Ln \(columnBlockSpec.startLine)–\(columnBlockSpec.endLine))")
    }

    public func toggleBookmarkOnCurrentLine() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let (ln, _) = documents[idx].cursorLineAndColumn()
        let added = documents[idx].toggleBookmark(oneBasedLine: ln)
        scheduleSessionSave()
        postToast(added ? "Bookmarked line \(ln)" : "Removed bookmark on line \(ln)")
    }

    public func toggleBookmark(documentId: String, oneBasedLine: Int) {
        guard let idx = documents.firstIndex(where: { $0.id == documentId }) else { return }
        _ = documents[idx].toggleBookmark(oneBasedLine: oneBasedLine)
        scheduleSessionSave()
    }

    public func jumpToNextBookmark(forward: Bool = true) {
        guard let doc = focusedDocument else { return }
        let (curLn, _) = doc.cursorLineAndColumn()
        let target = forward
            ? doc.nextBookmarkedLine(after: curLn, wrap: true)
            : doc.previousBookmarkedLine(before: curLn, wrap: true)
        if let target {
            jumpToLine(target)
        } else {
            postToast("No bookmarks in active document (press ⌘F2 or click gutter to add)")
        }
    }

    public func clearBookmarksInFocusedDocument() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        recordMacroActionIfActive(.operation(.clearBookmarks))
        let count = documents[idx].bookmarkedLines.count
        documents[idx].bookmarkedLines.removeAll()
        scheduleSessionSave()
        postToast("Cleared \(count) bookmark\(count == 1 ? "" : "s")")
    }

    // MARK: - v1.4.0 External Disk Watcher & Live Log Tail

    private func startExternalFileWatchTimer() {
        fileWatchTimer?.invalidate()
        fileWatchTimer = Timer.scheduledTimer(withTimeInterval: 1.25, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.pollExternalDiskChanges()
            }
        }
    }

    public func pollExternalDiskChanges() {
        for idx in documents.indices {
            let doc = documents[idx]
            guard !doc.isScratchpad, let url = doc.fileURL else { continue }
            switch ExternalFileWatcher.checkExternalChange(at: url, lastKnownModDate: doc.lastKnownDiskModDate) {
            case .unchanged, .deletedOnDisk:
                continue
            case .modifiedExternally(let newMeta):
                if doc.isLiveTailing {
                    if let latest = ExternalFileWatcher.readLatestDiskText(at: url, maxTailBytes: 2_000_000) {
                        documents[idx].content = latest.text
                        documents[idx].savedContent = latest.text
                        documents[idx].encoding = latest.encoding
                        documents[idx].savedEncoding = latest.encoding
                        documents[idx].lineEnding = latest.lineEnding
                        documents[idx].savedLineEnding = latest.lineEnding
                        documents[idx].lastKnownDiskModDate = latest.metadata.modificationTime
                        let lastRange = documents[idx].nsRangeForLineIndex(max(0, documents[idx].lineCount - 1))
                        scrollJumpRequest = ScrollJumpRequest(documentId: doc.id, utf16Range: lastRange)
                        refreshActiveAnalysis()
                    }
                } else if !doc.isDirty && autoReloadCleanExternalFiles {
                    if let latest = ExternalFileWatcher.readLatestDiskText(at: url) {
                        documents[idx].content = latest.text
                        documents[idx].savedContent = latest.text
                        documents[idx].encoding = latest.encoding
                        documents[idx].savedEncoding = latest.encoding
                        documents[idx].lineEnding = latest.lineEnding
                        documents[idx].savedLineEnding = latest.lineEnding
                        documents[idx].lastKnownDiskModDate = latest.metadata.modificationTime
                        externallyModifiedDocumentIds.remove(doc.id)
                        refreshActiveAnalysis()
                        postToast("Auto-reloaded \(doc.title) from disk")
                    }
                } else {
                    documents[idx].lastKnownDiskModDate = newMeta.modificationTime
                    externallyModifiedDocumentIds.insert(doc.id)
                }
            }
        }
    }

    public func reloadFocusedDocumentFromDisk() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }),
              let url = documents[idx].fileURL,
              let latest = ExternalFileWatcher.readLatestDiskText(at: url) else {
            return
        }
        documents[idx].content = latest.text
        documents[idx].savedContent = latest.text
        documents[idx].encoding = latest.encoding
        documents[idx].savedEncoding = latest.encoding
        documents[idx].lineEnding = latest.lineEnding
        documents[idx].savedLineEnding = latest.lineEnding
        documents[idx].lastKnownDiskModDate = latest.metadata.modificationTime
        externallyModifiedDocumentIds.remove(documents[idx].id)
        refreshActiveAnalysisImmediate()
        postToast("Reloaded \(documents[idx].title) from disk")
    }

    public func dismissExternalModificationWarning(id: String) {
        externallyModifiedDocumentIds.remove(id)
    }

    public func toggleLiveTailOnFocusedDocument() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        guard documents[idx].fileURL != nil else {
            postToast("Save document to disk first to enable Live Tail")
            return
        }
        documents[idx].isLiveTailing.toggle()
        let active = documents[idx].isLiveTailing
        if active {
            reloadFocusedDocumentFromDisk()
            jumpToLine(documents[idx].lineCount)
        }
        postToast(active ? "Live Tail enabled for \(documents[idx].title)" : "Live Tail paused")
    }

    // MARK: - v1.4.0 Workspace Session Restoration, Recent Files & `gravity` CLI IPC

    private func recordRecentFile(_ url: URL) {
        let path = url.standardizedFileURL.path
        recentFilePaths.removeAll { $0 == path }
        recentFilePaths.insert(path, at: 0)
        if recentFilePaths.count > 15 {
            recentFilePaths = Array(recentFilePaths.prefix(15))
        }
    }

    public func openRecentFile(path: String) {
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.fileExists(atPath: path) else {
            recentFilePaths.removeAll { $0 == path }
            scheduleSessionSave()
            postToast("File no longer exists on disk")
            return
        }
        openFile(at: url)
    }

    public func clearRecentFiles() {
        recentFilePaths.removeAll()
        NSDocumentController.shared.clearRecentDocuments(nil)
        scheduleSessionSave()
        postToast("Cleared Recent Files")
    }

    public func scheduleSessionSave() {
        sessionSaveWorkItem?.cancel()
        let docsSnapshot: [EditorDocument] = documents.map { doc in
            // Avoid duplicating multi-megabyte disk-backed clean files inside workspace_session.json
            if !doc.isDirty, doc.fileURL != nil, doc.content.utf8.count > 262_144 {
                var light = doc
                light.content = ""
                light.savedContent = ""
                return light
            }
            return doc
        }
        let activeId = activeDocumentId
        let secondaryId = secondaryDocumentId
        let mode = splitMode
        let folderURL = mountedFolderURL
        let recents = recentFilePaths
        let targetSessionURL = sessionFileURL

        let work = DispatchWorkItem {
            let bookmark = try? folderURL?.bookmarkData(
                options: [.withSecurityScope],
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
            let session = PersistedWorkspaceSession(
                openDocuments: docsSnapshot,
                activeDocumentId: activeId,
                secondaryDocumentId: secondaryId,
                splitMode: mode,
                mountedFolderPath: folderURL?.path,
                mountedFolderBookmarkData: bookmark,
                recentFilePaths: recents
            )
            if let encoded = try? JSONEncoder().encode(session) {
                try? encoded.write(to: targetSessionURL, options: .atomic)
            }
        }
        sessionSaveWorkItem = work
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.55, execute: work)
    }

    public func flushSessionSaveSynchronously() {
        sessionSaveWorkItem?.cancel()
        sessionSaveWorkItem = nil
        let docsSnapshot: [EditorDocument] = documents.map { doc in
            if !doc.isDirty, doc.fileURL != nil, doc.content.utf8.count > 262_144 {
                var light = doc
                light.content = ""
                light.savedContent = ""
                return light
            }
            return doc
        }
        let bookmark = try? mountedFolderURL?.bookmarkData(
            options: [.withSecurityScope],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )
        let session = PersistedWorkspaceSession(
            openDocuments: docsSnapshot,
            activeDocumentId: activeDocumentId,
            secondaryDocumentId: secondaryDocumentId,
            splitMode: splitMode,
            mountedFolderPath: mountedFolderURL?.path,
            mountedFolderBookmarkData: bookmark,
            recentFilePaths: recentFilePaths
        )
        if let encoded = try? JSONEncoder().encode(session) {
            try? encoded.write(to: sessionFileURL, options: .atomic)
        }
    }

    private func loadPersistedWorkspaceSession(scratchpad: EditorDocument) -> PersistedWorkspaceSession? {
        guard let data = try? Data(contentsOf: sessionFileURL),
              var decoded = try? JSONDecoder().decode(PersistedWorkspaceSession.self, from: data),
              !decoded.openDocuments.isEmpty else {
            return nil
        }

        var hydrated: [EditorDocument] = []
        for var doc in decoded.openDocuments {
            if doc.isScratchpad {
                continue
            }
            if let url = doc.fileURL {
                if FileManager.default.fileExists(atPath: url.path) {
                    if !doc.isDirty, let latest = ExternalFileWatcher.readLatestDiskText(at: url) {
                        doc.content = latest.text
                        doc.savedContent = latest.text
                        doc.encoding = latest.encoding
                        doc.savedEncoding = latest.encoding
                        doc.lineEnding = latest.lineEnding
                        doc.savedLineEnding = latest.lineEnding
                        doc.lastKnownDiskModDate = latest.metadata.modificationTime
                    }
                    hydrated.append(doc)
                } else if doc.isDirty {
                    doc.fileURL = nil
                    hydrated.append(doc)
                }
            } else {
                hydrated.append(doc)
            }
        }
        if hydrated.isEmpty {
            hydrated.append(Self.createWelcomeTextDocument())
        }
        hydrated.append(scratchpad)
        decoded.openDocuments = hydrated
        if !hydrated.contains(where: { $0.id == decoded.activeDocumentId }) {
            decoded.activeDocumentId = hydrated.first?.id ?? scratchpad.id
        }
        if !hydrated.contains(where: { $0.id == decoded.secondaryDocumentId }) {
            decoded.secondaryDocumentId = scratchpad.id
        }
        return decoded
    }

    private func registerCLIHandoffListener() {
        cliNotificationObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name(GravityCLICommandPayload.distributedNotificationName),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.drainPendingCLIHandoffPayloads()
                NSApplication.shared.activate(ignoringOtherApps: true)
            }
        }
    }

    public func drainPendingCLIHandoffPayloads() {
        let fm = FileManager.default
        let dir = cliHandoffDirectoryURL
        guard let items = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return }
        let jsonFiles = items.filter { $0.pathExtension == "json" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
        for file in jsonFiles {
            defer { try? fm.removeItem(at: file) }
            guard let data = try? Data(contentsOf: file),
                  let payload = try? JSONDecoder().decode(GravityCLICommandPayload.self, from: data) else {
                continue
            }
            applyCLIHandoffPayload(payload)
        }
    }

    public func applyCLIHandoffPayload(_ payload: GravityCLICommandPayload) {
        // 1. Stdin pipe payload (`pwsh -c ... | gravity`)
        if let stdinPath = payload.stdinTempFilePath,
           let data = try? Data(contentsOf: URL(fileURLWithPath: stdinPath)) {
            try? FileManager.default.removeItem(atPath: stdinPath)
            let (rawText, encoding) = DocumentEncoding.decode(data)
            let normalized = LineEnding.normalizeToLf(rawText)
            let inferredLang: SyntaxLanguage = {
                let trimmed = normalized.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.hasPrefix("{") || trimmed.hasPrefix("[") { return .json }
                if trimmed.hasPrefix("<?xml") || trimmed.hasPrefix("<") { return .xml }
                if trimmed.contains("function ") || trimmed.contains("$") { return .powershell }
                return .plainText
            }()
            let baseTitle = payload.stdinTitle ?? "Pipe-\(documents.count)"
            let title = EditorDocument.titleSynchronizedWithLanguage(currentTitle: baseTitle, language: inferredLang)
            let doc = EditorDocument(
                title: title,
                content: normalized,
                savedContent: "",
                language: inferredLang,
                encoding: encoding,
                lineEnding: .lf
            )
            let insertAt = max(0, documents.firstIndex(where: \.isScratchpad) ?? documents.count)
            documents.insert(doc, at: insertAt)
            selectTab(doc.id)
            postToast("Opened piped stdin in \(title)")
        }

        // 2. Side-by-side `--diff left right`
        if let leftPath = payload.diffLeftPath, let rightPath = payload.diffRightPath {
            let leftURL = URL(fileURLWithPath: leftPath)
            let rightURL = URL(fileURLWithPath: rightPath)
            openFile(at: leftURL)
            let leftDocId = documents.first(where: { $0.fileURL?.standardizedFileURL == leftURL.standardizedFileURL })?.id ?? activeDocumentId
            openFile(at: rightURL)
            let rightDocId = documents.first(where: { $0.fileURL?.standardizedFileURL == rightURL.standardizedFileURL })?.id ?? activeDocumentId
            diffLeftDocumentId = leftDocId
            diffRightDocumentId = rightDocId
            recomputeDiff()
            showDiffSheet = true
            return
        }

        // 3. Open files or folders + optional `:line` jump
        for rawPath in payload.filesToOpen {
            let url = URL(fileURLWithPath: rawPath)
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) {
                if isDir.boolValue {
                    mountProjectFolder(url: url)
                } else {
                    openFile(at: url)
                }
            } else {
                // Create new buffer targeted at requested path
                let lang = SyntaxLanguage.fromFileName(url.lastPathComponent)
                let doc = EditorDocument(
                    title: url.lastPathComponent,
                    fileURL: url,
                    content: "",
                    savedContent: "",
                    language: lang
                )
                let insertAt = max(0, documents.firstIndex(where: \.isScratchpad) ?? documents.count)
                documents.insert(doc, at: insertAt)
                selectTab(doc.id)
            }
        }
        if let jumpLn = payload.jumpToLine {
            jumpToLine(jumpLn)
        }
    }

    public func copyGravityCLIInstallCommand() {
        let bundleExeDir = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/gravity").path
        let cmd = "sudo ln -sf \"\(bundleExeDir)\" /usr/local/bin/gravity"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(cmd, forType: .string)
        postToast("Copied `gravity` CLI symlink command to Clipboard")
    }

    // MARK: - v1.5.0 Git Workbench, PowerShell Tooling, Data Grid, Live Preview & Remote SFTP

    public func refreshGutterChangesForVisiblePanes() {
        func computeForDoc(_ doc: EditorDocument?) -> [Int: GutterLineChangeKind] {
            guard let doc, !doc.isLargeFileMode else { return [:] }
            let baseline: String
            if let url = doc.fileURL {
                let normPath = url.resolvingSymlinksInPath().path
                baseline = gitHeadBaselineCache[normPath] ?? doc.savedContent
            } else {
                baseline = doc.savedContent
            }
            return DiffEngine.computeGutterLineChanges(baselineText: baseline, currentText: doc.content)
        }

        let newPrimary = computeForDoc(primaryDocument)
        if primaryGutterChanges != newPrimary {
            primaryGutterChanges = newPrimary
        }
        if splitMode != .none {
            let newSecondary = computeForDoc(secondaryDocument)
            if secondaryGutterChanges != newSecondary {
                secondaryGutterChanges = newSecondary
            }
        }
    }

    public func refreshGitContextIfNeeded(force: Bool = true) {
        let probeURL = focusedDocument?.fileURL ?? mountedFolderURL
        guard let targetURL = probeURL else {
            if gitStatusSummary != nil { gitStatusSummary = nil }
            lastGitInspectedPath = nil
            return
        }
        let normPath = targetURL.resolvingSymlinksInPath().path
        if !force && lastGitInspectedPath == normPath {
            return
        }
        lastGitInspectedPath = normPath
        let docFileURL = focusedDocument?.fileURL

        Task { [weak self] in
            let payload = await Task.detached(priority: .utility) { () -> (GitRepoStatusSummary?, String?, String?) in
                let summary = GitWorkbenchEngine.detectRepositoryStatus(for: targetURL)
                if let fileURL = docFileURL, summary != nil {
                    let resolvedPath = fileURL.resolvingSymlinksInPath().path
                    let headText = GitWorkbenchEngine.fetchHeadBaselineContent(for: fileURL)
                    return (summary, resolvedPath, headText)
                }
                return (summary, nil, nil)
            }.value
            guard let self else { return }
            self.gitStatusSummary = payload.0
            if let filePath = payload.1 {
                if let headText = payload.2 {
                    self.gitHeadBaselineCache[filePath] = headText
                } else {
                    self.gitHeadBaselineCache.removeValue(forKey: filePath)
                }
                self.refreshGutterChangesForVisiblePanes()
            }
        }
    }

    public func compareFocusedFileWithGitHead() {
        guard let doc = focusedDocument, let fileURL = doc.fileURL else {
            postToast("Save or open a local Git-tracked file first to compare with HEAD")
            return
        }
        guard let headText = GitWorkbenchEngine.fetchHeadBaselineContent(for: fileURL) else {
            postToast("File is not committed in Git HEAD yet")
            return
        }
        currentDiffResult = DiffEngine.computeDiff(
            leftText: headText,
            rightText: doc.content,
            leftDocumentId: nil,
            rightDocumentId: doc.id,
            leftTitle: "\(doc.title) (Git HEAD)",
            rightTitle: "\(doc.title) (Working Copy)"
        )
        diffLeftDocumentId = ""
        diffRightDocumentId = doc.id
        showDiffSheet = true
    }

    public func stageFocusedFileInGit() {
        guard let doc = focusedDocument, let fileURL = doc.fileURL else {
            postToast("Active document is not saved in a local Git repository")
            return
        }
        if doc.isDirty {
            _ = saveDocument(id: doc.id)
        }
        do {
            try GitWorkbenchEngine.stageFile(at: fileURL)
            refreshGitContextIfNeeded(force: true)
            postToast("Staged \(doc.title) in Git index")
        } catch {
            postToast("Git stage failed: \(error.localizedDescription)")
        }
    }

    public func revertFocusedFileToBaseline() {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let doc = documents[idx]

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = trf(.revertGitPromptFormat, doc.title)
        alert.informativeText = tr(.revertGitInformative)
        alert.addButton(withTitle: tr(.revertChanges))
        alert.addButton(withTitle: tr(.cancel))
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        if let fileURL = doc.fileURL, gitStatusSummary?.isFileTracked == true {
            do {
                try GitWorkbenchEngine.discardWorkingTreeChanges(at: fileURL)
                reloadFocusedDocumentFromDisk()
                refreshGitContextIfNeeded(force: true)
                postToast("Reverted \(doc.title) to Git HEAD")
                return
            } catch {
                postToast("Git checkout failed: \(error.localizedDescription)")
                return
            }
        }

        documents[idx].content = doc.savedContent
        refreshActiveAnalysisImmediate()
        postToast("Reverted \(doc.title) to last saved state")
    }

    // PowerShell Show-Command, F1 Quick Help & Pester Suite Runner

    public func openParameterFormBuilder() {
        guard let doc = focusedDocument else { return }
        parameterFormSpecs = PowerShellToolingEngine.extractParameterFormSpecs(
            from: doc.content,
            defaultScriptName: doc.title
        )
        showParameterFormSheet = true
    }

    public func applyGeneratedParameterCommand(_ command: String, executeImmediately: Bool) {
        if executeImmediately {
            showParameterFormSheet = false
            let fullCode: String
            if let doc = focusedDocument, doc.language == .powershell {
                fullCode = doc.content + "\n\n" + command
            } else {
                fullCode = command
            }
            executeCodeInRunner(
                code: fullCode,
                language: .powershell,
                workingDirectory: focusedDocument?.fileURL?.deletingLastPathComponent() ?? mountedFolderURL,
                lineNumberBaseOffset: 0
            )
            return
        }

        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let doc = documents[idx]
        let suffix = doc.content.hasSuffix("\n") || doc.content.isEmpty ? "" : "\n"
        documents[idx].content = doc.content + suffix + command + "\n"
        let endLen = (documents[idx].content as NSString).length
        documents[idx].selectionStart = endLen
        documents[idx].selectionEnd = endLen
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        showParameterFormSheet = false
        postToast("Inserted PowerShell invocation into \(doc.title)")
    }

    public func openQuickHelpForCursorOrSelection() {
        if let doc = focusedDocument {
            let selected = doc.selectedText.trimmingCharacters(in: .whitespacesAndNewlines)
            let token = !selected.isEmpty
                ? selected
                : PowerShellToolingEngine.tokenUnderCursor(in: doc.content, cursorOffset: doc.safeSelectionStart)
            let effective = token.isEmpty ? "Get-ChildItem" : token
            quickHelpQuery = effective
            activeHelpTopic = PowerShellToolingEngine.lookupQuickHelp(
                queryOrCursorToken: effective,
                documentContent: doc.content,
                preferLivePwsh: false
            )
        }
        showQuickHelpSheet = true
    }

    public func searchQuickHelp(query: String, preferLivePwsh: Bool = false) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        quickHelpQuery = trimmed
        let docContent = focusedDocument?.content ?? ""
        if preferLivePwsh {
            Task { [weak self] in
                let topic = await Task.detached(priority: .userInitiated) {
                    PowerShellToolingEngine.lookupQuickHelp(
                        queryOrCursorToken: trimmed,
                        documentContent: docContent,
                        preferLivePwsh: true
                    )
                }.value
                guard let self else { return }
                self.activeHelpTopic = topic
            }
        } else {
            activeHelpTopic = PowerShellToolingEngine.lookupQuickHelp(
                queryOrCursorToken: trimmed,
                documentContent: docContent,
                preferLivePwsh: false
            )
        }
    }

    public func openAndRunPesterSuite() {
        showPesterRunnerSheet = true
        runFocusedPesterSuite()
    }

    public func runFocusedPesterSuite() {
        guard let doc = focusedDocument else { return }
        let code = doc.content
        let workDir = doc.fileURL?.deletingLastPathComponent() ?? mountedFolderURL
        isRunningPester = true

        Task { [weak self] in
            let res = await Task.detached(priority: .userInitiated) {
                PowerShellToolingEngine.runPesterTests(code: code, workingDirectory: workDir)
            }.value
            guard let self else { return }
            self.isRunningPester = false
            self.lastPesterSuiteResult = res
        }
    }

    // Structured Data Grid & Live Markdown/HTML Split Preview

    public func isGridModeActive(for docId: String) -> Bool {
        activeGridDocumentIds.contains(docId)
    }

    public func toggleDataGridMode() {
        guard let doc = focusedDocument else { return }
        if activeGridDocumentIds.contains(doc.id) {
            activeGridDocumentIds.remove(doc.id)
            postToast("Switched \(doc.title) to Code View")
        } else {
            guard StructuredDataGridEngine.parseTable(from: doc.content, language: doc.language, fileName: doc.title) != nil else {
                postToast("Active document is not a CSV/TSV table or JSON object array")
                return
            }
            activeGridDocumentIds.insert(doc.id)
            postToast("Opened \(doc.title) in Structured Data Grid")
        }
    }

    public func toggleLiveMarkdownPreview() {
        showLiveMarkdownPreview.toggle()
        postToast(showLiveMarkdownPreview ? "Live Markdown / HTML Preview enabled" : "Live Preview hidden")
    }

    // Remote SFTP / SSH Open & Save

    private func sftpPasswordKey(host: String, port: Int, username: String) -> String {
        "\(username)@\(host):\(port)"
    }

    private func loadSftpProfiles() {
        guard let data = try? Data(contentsOf: sftpProfilesFileURL),
              let decoded = try? JSONDecoder().decode([SFTPConnectionProfile].self, from: data) else {
            return
        }
        sftpProfiles = decoded
    }

    private func persistSftpProfiles() {
        guard let data = try? JSONEncoder().encode(sftpProfiles) else { return }
        try? data.write(to: sftpProfilesFileURL, options: .atomic)
    }

    public func saveSftpProfile(_ profile: SFTPConnectionProfile) {
        if let idx = sftpProfiles.firstIndex(where: { $0.id == profile.id }) {
            sftpProfiles[idx] = profile
        } else {
            sftpProfiles.append(profile)
        }
        persistSftpProfiles()
        postToast("Saved SFTP bookmark '\(profile.name)'")
    }

    public func deleteSftpProfile(id: String) {
        sftpProfiles.removeAll { $0.id == id }
        persistSftpProfiles()
    }

    public func openSftpBrowser() {
        sftpErrorMessage = nil
        showSftpBrowserSheet = true
    }

    public func openRemoteSftpFile(
        profile: SFTPConnectionProfile,
        entry: SFTPRemoteEntry,
        sessionPassword: String?
    ) {
        let loc = RemoteFileLocation(
            host: profile.host.trimmingCharacters(in: .whitespacesAndNewlines),
            port: profile.port,
            username: profile.username.trimmingCharacters(in: .whitespacesAndNewlines),
            remotePath: entry.fullPath,
            keyFilePath: profile.keyFilePath
        )
        if let pwd = sessionPassword, !pwd.isEmpty {
            sessionSftpPasswords[sftpPasswordKey(host: loc.host, port: loc.port, username: loc.username)] = pwd
        }
        if let existing = documents.first(where: { $0.remoteLocation == loc }) {
            selectTab(existing.id)
            showSftpBrowserSheet = false
            return
        }

        isSftpBusy = true
        sftpErrorMessage = nil
        let effectivePassword = sessionPassword?.isEmpty == false
            ? sessionPassword
            : sessionSftpPasswords[sftpPasswordKey(host: loc.host, port: loc.port, username: loc.username)]

        Task { [weak self] in
            let outcome = await Task.detached(priority: .userInitiated) { () -> Result<(content: String, encoding: DocumentEncoding, lineEnding: LineEnding), Error> in
                do {
                    let dl = try RemoteSFTPEngine.downloadRemoteFile(location: loc, password: effectivePassword)
                    return .success(dl)
                } catch {
                    return .failure(error)
                }
            }.value
            guard let self else { return }
            self.isSftpBusy = false
            switch outcome {
            case .success(let dl):
                let doc = EditorDocument(
                    title: entry.name,
                    fileURL: nil,
                    remoteLocation: loc,
                    content: dl.content,
                    savedContent: dl.content,
                    isScratchpad: false,
                    language: SyntaxLanguage.fromFileName(entry.name),
                    encoding: dl.encoding,
                    lineEnding: dl.lineEnding
                )
                let insertAt = max(0, self.documents.firstIndex(where: \.isScratchpad) ?? self.documents.count)
                self.documents.insert(doc, at: insertAt)
                self.selectTab(doc.id)
                self.scheduleSessionSave()
                self.showSftpBrowserSheet = false
                self.postToast("Opened \(loc.displayBadge)")
            case .failure(let err):
                self.sftpErrorMessage = err.localizedDescription
            }
        }
    }

    private func writeRemoteDocument(at idx: Int, location: RemoteFileLocation) -> Bool {
        let doc = documents[idx]
        let pwd = sessionSftpPasswords[sftpPasswordKey(host: location.host, port: location.port, username: location.username)]
        do {
            try RemoteSFTPEngine.uploadRemoteFile(
                content: doc.content,
                encoding: doc.encoding,
                lineEnding: doc.lineEnding,
                to: location,
                password: pwd
            )
            documents[idx].savedContent = doc.content
            documents[idx].savedEncoding = doc.encoding
            documents[idx].savedLineEnding = doc.lineEnding
            refreshActiveAnalysisImmediate()
            scheduleSessionSave()
            postToast("Saved to \(location.displayBadge)")
            return true
        } catch {
            postToast("Remote SFTP save failed: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Command Palette Catalog

    public func buildCommandPaletteItems(updateManager: SparkleUpdateManager) -> [CommandPaletteItem] {
        var items: [CommandPaletteItem] = [
            CommandPaletteItem(id: "run_ps", title: tr(.runPowerShellScript), subtitle: tr(.runnerDrawerTitle), shortcutHint: "⌘R", sfSymbol: "play.fill") { [weak self] in
                self?.runActiveScript()
            },
            CommandPaletteItem(id: "run_sel", title: tr(.runSelectionOrLine), subtitle: tr(.runnerDrawerTitle), shortcutHint: "F8", sfSymbol: "play.rectangle") { [weak self] in
                self?.runSelectionOrCurrentLine()
            },
            CommandPaletteItem(id: "worksheet_eval", title: tr(.evaluateWorksheetInline), subtitle: tr(.runnerDrawerTitle), shortcutHint: "⌃↩", sfSymbol: "terminal") { [weak self] in
                self?.evaluateWorksheetInline()
            },
            CommandPaletteItem(id: "ps_show_cmd", title: tr(.psShowCommandMenu), subtitle: tr(.showCommandSubtitle), shortcutHint: "⇧⌘I", sfSymbol: "slider.horizontal.below.rectangle") { [weak self] in
                self?.openParameterFormBuilder()
            },
            CommandPaletteItem(id: "ps_quick_help", title: tr(.psQuickHelpMenu), subtitle: tr(.quickHelpTitle), shortcutHint: "F1", sfSymbol: "questionmark.circle") { [weak self] in
                self?.openQuickHelpForCursorOrSelection()
            },
            CommandPaletteItem(id: "ps_pester", title: tr(.runPesterMenu), subtitle: tr(.pesterRunnerSubtitle), shortcutHint: "⌃⇧T", sfSymbol: "checkmark.seal.fill") { [weak self] in
                self?.openAndRunPesterSuite()
            },
            CommandPaletteItem(id: "sftp_open", title: tr(.openRemoteSftpMenu), subtitle: tr(.sftpSheetSubtitle), shortcutHint: "⌥⌘K", sfSymbol: "network") { [weak self] in
                self?.openSftpBrowser()
            },
            CommandPaletteItem(id: "data_grid", title: tr(.toggleDataGrid), subtitle: "CSV / TSV / JSON", shortcutHint: "⌃⇧G", sfSymbol: "tablecells") { [weak self] in
                self?.toggleDataGridMode()
            },
            CommandPaletteItem(id: "live_preview", title: tr(.toggleLivePreview), subtitle: "Markdown / HTML5", shortcutHint: "⌃⌘P", sfSymbol: "doc.richtext") { [weak self] in
                self?.toggleLiveMarkdownPreview()
            },
            CommandPaletteItem(id: "git_diff_head", title: tr(.gitCompareWithHead), subtitle: tr(.gitWorkbenchMenu), shortcutHint: "", sfSymbol: "arrow.triangle.branch") { [weak self] in
                self?.compareFocusedFileWithGitHead()
            },
            CommandPaletteItem(id: "git_stage", title: tr(.gitStageActiveFile), subtitle: tr(.gitWorkbenchMenu), shortcutHint: "", sfSymbol: "plus.circle") { [weak self] in
                self?.stageFocusedFileInGit()
            },
            CommandPaletteItem(id: "new_doc", title: tr(.newDocument), subtitle: "Untitled.txt", shortcutHint: "⌘N", sfSymbol: "doc.badge.plus") { [weak self] in
                self?.createInstantUntitledTab()
            },
            CommandPaletteItem(id: "new_doc_tpl", title: tr(.newFromTemplateMenu), subtitle: tr(.syntaxAndFileType), shortcutHint: "⇧⌘N", sfSymbol: "doc.text.fill.viewfinder") { [weak self] in
                self?.showNewDocumentSheet = true
            },
            CommandPaletteItem(id: "open_file", title: tr(.openFile), subtitle: tr(.diskBrowser), shortcutHint: "⌘O", sfSymbol: "folder") { [weak self] in
                self?.openDocumentWithPanel()
            },
            CommandPaletteItem(id: "mount_dir", title: tr(.mountFolder), subtitle: tr(.diskBrowser), shortcutHint: "⇧⌘O", sfSymbol: "folder.badge.gearshape") { [weak self] in
                self?.mountProjectFolderWithPanel()
            },
            CommandPaletteItem(id: "save", title: tr(.save), subtitle: "UTF-8 / LF / CRLF", shortcutHint: "⌘S", sfSymbol: "square.and.arrow.down") { [weak self] in
                _ = self?.saveFocusedDocument()
            },
            CommandPaletteItem(id: "find", title: tr(.inlineFindBarMenu), subtitle: tr(.findReplace), shortcutHint: "⌘F", sfSymbol: "magnifyingglass") { [weak self] in
                self?.openInlineFindBar(withReplace: false)
            },
            CommandPaletteItem(id: "find_advanced", title: tr(.advancedFindSheetMenu), subtitle: tr(.findReplaceSheetTitle), shortcutHint: "⌥⌘F", sfSymbol: "text.magnifyingglass") { [weak self] in
                self?.findSheetInitialTab = .document
                self?.showFindReplaceSheet = true
            },
            CommandPaletteItem(id: "find_open_tabs", title: tr(.searchOpenTabsBtn), subtitle: tr(.tabOpenTabsSearch), shortcutHint: "", sfSymbol: "doc.on.doc") { [weak self] in
                self?.findSheetInitialTab = .openTabs
                self?.runOpenTabsSearch()
                self?.showFindReplaceSheet = true
            },
            CommandPaletteItem(id: "doc_map", title: tr(.documentMapMenu), subtitle: "Minimap", shortcutHint: "⌃⇧M", sfSymbol: "sidebar.right") { [weak self] in
                self?.showDocumentMap.toggle()
            },
            CommandPaletteItem(id: "macro_mgr", title: tr(.runMacroMultipleTimes), subtitle: tr(.macroSheetTitle), shortcutHint: "⌃⇧R", sfSymbol: "record.circle") { [weak self] in
                self?.showMacroSheet = true
            },
            CommandPaletteItem(id: "converter_hex", title: tr(.converterHashHexMenu), subtitle: "MD5 / SHA-256 / Epoch / Hex Dump", shortcutHint: "⌃⇧H", sfSymbol: "number.square") { [weak self] in
                self?.showConverterHexSheet = true
            },
            CommandPaletteItem(id: "read_only", title: tr(.readOnlyMode), subtitle: focusedDocument?.title ?? "", shortcutHint: "", sfSymbol: "lock") { [weak self] in
                guard let self else { return }
                self.toggleReadOnly(documentId: self.focusedDocumentId)
            },
            CommandPaletteItem(id: "find_dir", title: tr(.multiFileSearchMenu), subtitle: tr(.tabMultiFileSearch), shortcutHint: "⇧⌘F", sfSymbol: "doc.text.magnifyingglass") { [weak self] in
                self?.findSheetInitialTab = .directory
                self?.showFindReplaceSheet = true
            },
            CommandPaletteItem(id: "text_factory", title: tr(.openTextFactoryMenu), subtitle: tr(.textFactoryPipelineTitle), shortcutHint: "⇧⌘T", sfSymbol: "wand.and.stars") { [weak self] in
                self?.showTextFactorySheet = true
            },
            CommandPaletteItem(id: "col_block", title: tr(.columnBlockEditMenu), subtitle: tr(.columnBlockSheetTitle), shortcutHint: "⌃⇧B", sfSymbol: "rectangle.split.3x3") { [weak self] in
                self?.openColumnEditSheet()
            },
            CommandPaletteItem(id: "bookmark_toggle", title: tr(.toggleBookmark), subtitle: "F2", shortcutHint: "⌘F2", sfSymbol: "bookmark.fill") { [weak self] in
                self?.toggleBookmarkOnCurrentLine()
            },
            CommandPaletteItem(id: "bookmark_next", title: tr(.nextBookmark), subtitle: "F2", shortcutHint: "F2", sfSymbol: "bookmark") { [weak self] in
                self?.jumpToNextBookmark(forward: true)
            },
            CommandPaletteItem(id: "bookmark_match", title: tr(.bookmarkMatchingLines), subtitle: tr(.bookmarkLinesMenu), shortcutHint: "", sfSymbol: "text.magnifyingglass") { [weak self] in
                self?.bookmarkMatchingLinesInDocument()
            },
            CommandPaletteItem(id: "bookmark_copy", title: tr(.copyBookmarkedLines), subtitle: tr(.bookmarkLinesMenu), shortcutHint: "", sfSymbol: "doc.on.doc") { [weak self] in
                self?.copyBookmarkedLinesInDocument()
            },
            CommandPaletteItem(id: "bookmark_keep", title: tr(.keepOnlyBookmarkedLines), subtitle: tr(.bookmarkLinesMenu), shortcutHint: "", sfSymbol: "line.3.horizontal.decrease.circle") { [weak self] in
                self?.keepOnlyBookmarkedLinesInDocument()
            },
            CommandPaletteItem(id: "bookmark_del", title: tr(.deleteBookmarkedLines), subtitle: tr(.bookmarkLinesMenu), shortcutHint: "", sfSymbol: "trash") { [weak self] in
                self?.deleteBookmarkedLinesInDocument()
            },
            CommandPaletteItem(id: "bookmark_invert", title: tr(.invertBookmarks), subtitle: tr(.bookmarkLinesMenu), shortcutHint: "", sfSymbol: "arrow.triangle.swap") { [weak self] in
                self?.invertBookmarksInFocusedDocument()
            },
            CommandPaletteItem(id: "scratchpad_txt", title: tr(.switchToScratchpadMenu), subtitle: "Scratchpad.txt", shortcutHint: "⇧⌘K", sfSymbol: "note.text") { [weak self] in
                self?.switchToScratchpad()
            },
            CommandPaletteItem(id: "live_tail", title: tr(.toggleLiveTailMenu), subtitle: tr(.liveTailActive), shortcutHint: "⌃⌘L", sfSymbol: "dot.radiowaves.left.and.right") { [weak self] in
                self?.toggleLiveTailOnFocusedDocument()
            },
            CommandPaletteItem(id: "format_code", title: tr(.formatPrettifyDocument), subtitle: "PowerShell / JSON / XML", shortcutHint: "⌃⌥F", sfSymbol: "text.alignleft") { [weak self] in
                self?.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .formatPrettify))
            },
            CommandPaletteItem(id: "fix_all_ps", title: "\(tr(.diagnostics)): \(tr(.quickFixAll))", subtitle: "PSScriptAnalyzer", shortcutHint: "⌥⇧F", sfSymbol: "checkmark.shield.fill") { [weak self] in
                self?.applyAllQuickFixes()
            },
            CommandPaletteItem(id: "diff", title: tr(.compareDiff), subtitle: tr(.diffSheetTitle), shortcutHint: "⌃⌘D", sfSymbol: "arrow.left.arrow.right.square") { [weak self] in
                self?.openDiffTool()
            },
            CommandPaletteItem(id: "clippings", title: tr(.clippingsAndSnippetsMenu), subtitle: tr(.clippingsSheetTitle), shortcutHint: "⌃⌘C", sfSymbol: "text.badge.plus") { [weak self] in
                self?.showClippingsSheet = true
            },
            CommandPaletteItem(id: "cli_install", title: tr(.copyGravityCliCommand), subtitle: "/usr/local/bin/gravity", shortcutHint: "", sfSymbol: "apple.terminal") { [weak self] in
                self?.copyGravityCLIInstallCommand()
            },
            CommandPaletteItem(id: "split_v", title: tr(.splitVertical), subtitle: "2x1", shortcutHint: "⌥⌘2", sfSymbol: "rectangle.split.2x1") { [weak self] in
                guard let self else { return }
                self.splitMode = (self.splitMode == .vertical) ? .none : .vertical
                self.refreshActiveAnalysisImmediate()
            },
            CommandPaletteItem(id: "split_h", title: tr(.splitHorizontal), subtitle: "1x2", shortcutHint: "⌥⌘3", sfSymbol: "rectangle.split.1x2") { [weak self] in
                guard let self else { return }
                self.splitMode = (self.splitMode == .horizontal) ? .none : .horizontal
                self.refreshActiveAnalysisImmediate()
            },
            CommandPaletteItem(id: "updates", title: tr(.checkForUpdates), subtitle: tr(.softwareUpdateTitle), shortcutHint: "", sfSymbol: "arrow.triangle.2.circlepath.circle") {
                updateManager.openSoftwareUpdateCenter()
            }
        ]

        for lang in AppLanguage.supportedExplicitLanguages {
            items.append(
                CommandPaletteItem(
                    id: "lang_\(lang.rawValue)",
                    title: "\(tr(.interfaceLanguage)): \(lang.displayName)",
                    subtitle: "EN • DE • ES • IT • FR • GR",
                    shortcutHint: lang.shortBadge,
                    sfSymbol: "globe"
                ) { [weak self] in
                    self?.appLanguage = lang
                }
            )
        }
        return items
    }

    // MARK: - v1.8.0 Notepad++ Style Tokens, Inline Find, Open-Tabs Search, Macros, Tab Protection & Hex/Hash Helpers

    public func openInlineFindBar(withReplace: Bool = false) {
        if let doc = focusedDocument {
            let sel = doc.selectedText.trimmingCharacters(in: .newlines)
            if !sel.isEmpty && !sel.contains("\n") && sel.count <= 120 {
                searchOptions.query = sel
            }
        }
        showInlineFindBar = true
        if withReplace {
            showInlineReplaceRow = true
        }
        inlineFindFocusNonce = UUID()
        evaluateDocumentSearch()
    }

    public func closeInlineFindBar() {
        showInlineFindBar = false
    }

    public func extractWordUnderCursor(in doc: EditorDocument) -> String {
        let sel = doc.selectedText.trimmingCharacters(in: .newlines)
        if !sel.isEmpty { return sel }
        let ns = doc.content as NSString
        guard ns.length > 0 else { return "" }
        let cursor = min(max(0, doc.safeSelectionStart), ns.length)
        let wordChars = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_-$"))
        var start = cursor
        while start > 0,
              let scalar = UnicodeScalar(ns.character(at: start - 1)),
              wordChars.contains(scalar) {
            start -= 1
        }
        var end = cursor
        while end < ns.length,
              let scalar = UnicodeScalar(ns.character(at: end)),
              wordChars.contains(scalar) {
            end += 1
        }
        guard end > start else { return "" }
        return ns.substring(with: NSRange(location: start, length: end - start))
    }

    public func markSelectionOrWordWithStyle(_ style: TokenHighlightStyle) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        let candidate = extractWordUnderCursor(in: documents[idx])
        let token = candidate.isEmpty ? searchOptions.query.trimmingCharacters(in: .newlines) : candidate
        guard !token.isEmpty else {
            postToast("Select a word or place cursor on a token first")
            return
        }
        documents[idx].markToken(token, style: style)
        scheduleSessionSave()
        postToast("\(trf(.markStyleFormat, style.styleNumber)): \"\(token)\"")
    }

    public func clearStyleMarks(_ style: TokenHighlightStyle? = nil) {
        guard let idx = documents.firstIndex(where: { $0.id == focusedDocumentId }) else { return }
        documents[idx].clearStyledTokens(style: style)
        scheduleSessionSave()
        if let style {
            postToast(trf(.clearStyleFormat, style.styleNumber))
        } else {
            postToast(tr(.clearAllStyles))
        }
    }

    public func runOpenTabsSearch() {
        switch FindReplaceEngine.searchAcrossOpenDocuments(documents: documents, options: searchOptions) {
        case .success(let groups):
            openTabSearchGroups = groups
            searchErrorMessage = nil
        case .failure(let err):
            openTabSearchGroups = []
            searchErrorMessage = err.localizedDescription
        }
    }

    public func runOpenTabsReplaceAll() {
        switch FindReplaceEngine.replaceAcrossOpenDocuments(documents: documents, options: searchOptions) {
        case .success(let outcome):
            documents = outcome.updatedDocuments
            for idx in documents.indices where documents[idx].isScratchpad {
                persistScratchpadIfNeeded(at: idx)
            }
            runOpenTabsSearch()
            evaluateDocumentSearch()
            refreshActiveAnalysisImmediate()
            scheduleSessionSave()
            postToast("Replaced \(outcome.totalReplacements) matches across \(outcome.filesModified) open tab\(outcome.filesModified == 1 ? "" : "s")")
        case .failure(let err):
            searchErrorMessage = err.localizedDescription
        }
    }

    public func jumpToOpenTabMatch(documentId: String, match: SearchMatch) {
        selectTab(documentId)
        guard let idx = documents.firstIndex(where: { $0.id == documentId }) else { return }
        documents[idx].selectionStart = match.nsRange.location
        documents[idx].selectionEnd = NSMaxRange(match.nsRange)
        scrollJumpRequest = ScrollJumpRequest(documentId: documentId, utf16Range: match.nsRange)
    }

    // Tab Protection: Read-Only, Pin Tab, Tab Color & Close Other Tabs

    public func toggleReadOnly(documentId: String) {
        guard let idx = documents.firstIndex(where: { $0.id == documentId }) else { return }
        documents[idx].isReadOnly.toggle()
        scheduleSessionSave()
        postToast("\(documents[idx].title): \(documents[idx].isReadOnly ? tr(.readOnlyMode) : tr(.editAction))")
    }

    public func togglePinTab(documentId: String) {
        guard let idx = documents.firstIndex(where: { $0.id == documentId }),
              !documents[idx].isScratchpad else { return }
        documents[idx].isPinned.toggle()
        let isNowPinned = documents[idx].isPinned
        let title = documents[idx].title
        reorderPinnedTabsFirst()
        scheduleSessionSave()
        postToast("\(isNowPinned ? tr(.pinTab) : tr(.unpinTab)): \(title)")
    }

    private func reorderPinnedTabsFirst() {
        let pinned = documents.filter { $0.isPinned && !$0.isScratchpad }
        let regular = documents.filter { !$0.isPinned && !$0.isScratchpad }
        let scratchpads = documents.filter(\.isScratchpad)
        documents = pinned + regular + scratchpads
    }

    public func setTabColorTag(documentId: String, tag: TabColorTag) {
        guard let idx = documents.firstIndex(where: { $0.id == documentId }) else { return }
        documents[idx].tabColorTag = tag
        scheduleSessionSave()
    }

    public func closeOtherDocuments(keepingId: String) {
        let closableIds = documents
            .filter { $0.id != keepingId && !$0.isScratchpad && !$0.isPinned }
            .map(\.id)
        for id in closableIds {
            closeDocument(id: id)
        }
        selectTab(keepingId)
    }

    // Document Map Jump

    public func jumpFocusedDocumentToFraction(_ fraction: Double, inSecondaryPane: Bool = false) {
        let targetId = inSecondaryPane ? secondaryDocumentId : activeDocumentId
        guard let idx = documents.firstIndex(where: { $0.id == targetId }) else { return }
        let totalLines = max(1, documents[idx].lineCount)
        let clampedFrac = min(1.0, max(0.0, fraction))
        let lineIdx = min(totalLines - 1, max(0, Int((clampedFrac * Double(totalLines - 1)).rounded())))
        let range = documents[idx].nsRangeForLineIndex(lineIdx)
        documents[idx].selectionStart = range.location
        documents[idx].selectionEnd = range.location
        scrollJumpRequest = ScrollJumpRequest(documentId: targetId, utf16Range: range)
    }

    // Macro Recorder & Multi-Run Persistence

    private func loadCustomMacros() {
        guard let data = try? Data(contentsOf: savedMacrosFileURL),
              let decoded = try? JSONDecoder().decode([RecordedMacro].self, from: data) else {
            return
        }
        customMacros = decoded
    }

    private func saveCustomMacros() {
        guard let data = try? JSONEncoder().encode(customMacros) else { return }
        try? data.write(to: savedMacrosFileURL, options: .atomic)
    }

    public func recordMacroActionIfActive(_ action: MacroAction) {
        guard isRecordingMacro else { return }
        recordedMacroActions.append(action)
    }

    public func startMacroRecording() {
        recordedMacroActions.removeAll()
        isRecordingMacro = true
        postToast("\(tr(.startRecordingMacro)) (● \(tr(.macroRecordingBadge)))")
    }

    public func stopMacroRecording() {
        isRecordingMacro = false
        postToast("\(tr(.stopRecordingMacro)) (\(recordedMacroActions.count) steps)")
    }

    public func toggleMacroRecording() {
        if isRecordingMacro {
            stopMacroRecording()
        } else {
            startMacroRecording()
        }
    }

    public func playRecordedOrLastMacro(repeatCount: Int = 1, untilEndOfFile: Bool = false) {
        if !recordedMacroActions.isEmpty {
            let temp = RecordedMacro(name: "Current Recorded Macro", actions: recordedMacroActions)
            runMacro(temp, repeatCount: repeatCount, untilEndOfFile: untilEndOfFile)
        } else if let first = customMacros.last ?? NotepadPlusPlusToolsEngine.builtInMacros.first {
            runMacro(first, repeatCount: repeatCount, untilEndOfFile: untilEndOfFile)
        } else {
            postToast("Record a macro first or open Macro Manager")
        }
    }

    public func runMacro(_ macro: RecordedMacro, repeatCount: Int = 1, untilEndOfFile: Bool = false) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let wasRecording = isRecordingMacro
        isRecordingMacro = false
        let outcome = NotepadPlusPlusToolsEngine.replayMacro(
            macro,
            on: documents[idx],
            repeatCount: repeatCount,
            untilEndOfFile: untilEndOfFile,
            tabWidth: tabWidth
        )
        isRecordingMacro = wasRecording
        documents[idx] = outcome.updatedDocument
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysisImmediate()
        scheduleSessionSave()
        postToast("\(macro.name) (\(outcome.iterationsExecuted)×)")
    }

    public func saveCurrentRecordedMacro(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !recordedMacroActions.isEmpty else { return }
        let saved = RecordedMacro(name: trimmed, actions: recordedMacroActions, isBuiltIn: false)
        customMacros.append(saved)
        saveCustomMacros()
        postToast("Saved macro '\(trimmed)'")
    }

    public func deleteCustomMacro(id: String) {
        customMacros.removeAll { $0.id == id }
        saveCustomMacros()
    }

    public func insertTextIntoFocusedDocument(_ insertion: String) {
        guard let idx = guardWritableFocusedDocumentIndex() else { return }
        let doc = documents[idx]
        let s = doc.safeSelectionStart
        let e = doc.safeSelectionEnd
        let ns = doc.content as NSString
        documents[idx].content = ns.replacingCharacters(in: NSRange(location: s, length: max(0, e - s)), with: insertion)
        let newCursor = s + (insertion as NSString).length
        documents[idx].selectionStart = newCursor
        documents[idx].selectionEnd = newCursor
        persistScratchpadIfNeeded(at: idx)
        refreshActiveAnalysis()
        scheduleSessionSave()
        postToast(tr(.insertHashIntoDoc))
    }

    // MARK: - Status Toast

    public func postToast(_ message: String) {
        statusBannerMessage = message
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            if self?.statusBannerMessage == message {
                self?.statusBannerMessage = nil
            }
        }
    }
}
