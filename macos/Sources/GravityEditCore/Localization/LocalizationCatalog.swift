import Foundation

public enum AppLanguage: String, CaseIterable, Codable, Identifiable, Sendable {
    case system = "system"
    case english = "en"
    case german = "de"
    case spanish = "es"
    case italian = "it"
    case french = "fr"
    case greek = "el"

    public static let supportedExplicitLanguages: [AppLanguage] = [
        .english, .german, .spanish, .italian, .french, .greek
    ]

    public var id: String { rawValue }

    public var shortBadge: String {
        switch self {
        case .system: return "AUTO"
        case .english: return "EN"
        case .german: return "DE"
        case .spanish: return "ES"
        case .italian: return "IT"
        case .french: return "FR"
        case .greek: return "GR"
        }
    }

    public var displayName: String {
        switch self {
        case .system: return "System Default (macOS)"
        case .english: return "English (EN)"
        case .german: return "Deutsch (DE)"
        case .spanish: return "Español (ES)"
        case .italian: return "Italiano (IT)"
        case .french: return "Français (FR)"
        case .greek: return "Ελληνικά (GR)"
        }
    }

    public func localizedDisplayName(in activeLanguage: AppLanguage) -> String {
        if self == .system {
            return LocalizationCatalog.tr(.systemDefaultLanguage, language: activeLanguage)
        }
        return displayName
    }

    public static func fromCode(_ raw: String) -> AppLanguage {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized == "system" || normalized == "auto" || normalized.isEmpty {
            return .system
        }
        if normalized == "gr" || normalized.hasPrefix("el") {
            return .greek
        }
        for candidate in supportedExplicitLanguages {
            if normalized == candidate.rawValue || normalized.hasPrefix(candidate.rawValue + "-") || normalized.hasPrefix(candidate.rawValue + "_") {
                return candidate
            }
        }
        return .system
    }

    public var resolvedCode: String {
        if self != .system { return rawValue }
        for preferredRaw in Locale.preferredLanguages {
            let preferred = preferredRaw.lowercased()
            if preferred.hasPrefix("gr") || preferred.hasPrefix("el") {
                return "el"
            }
            for code in ["en", "de", "es", "it", "fr"] {
                if preferred.hasPrefix(code) { return code }
            }
        }
        return "en"
    }

    public var locale: Locale {
        Locale(identifier: resolvedCode)
    }
}

public enum L10nKey: String, CaseIterable, Sendable {
    // Core Workspace & Navigation (preserved keys + expanded)
    case appTitle
    case systemDefaultLanguage
    case interfaceLanguage
    case openDocuments
    case diskBrowser
    case functionNavigator
    case noFunctionsFound
    case clippings
    case diagnostics
    case scratchpad
    case newDocument
    case openFile
    case mountFolder
    case chooseAnotherFolder
    case save
    case saveAs
    case close
    case done
    case cancel
    case apply
    case delete
    case copy
    case go
    case clear
    case refresh

    // File, Tab & Edit Menus
    case quickNewPowerShell
    case openRemoteSftpMenu
    case openRecent
    case noRecentDocuments
    case clearRecentMenu
    case closeActiveTab
    case closeDocument
    case renameTab
    case openInSecondarySplit
    case quickActions
    case duplicateLine
    case deleteLine
    case selectCurrentLine
    case toggleLineComment
    case indentSelection
    case outdentSelection
    case columnBlockEditMenu

    // Search Menu & Find/Replace Sheet
    case menuSearch
    case findReplace
    case findReplaceSheetTitle
    case multiFileSearchMenu
    case regexPlaygroundMenu
    case tabDocumentSearch
    case tabMultiFileSearch
    case tabRegexPlayground
    case findLabel
    case replaceLabel
    case findPlaceholder
    case replacePlaceholder
    case optGrepRegex
    case optCaseSensitive
    case optEntireWords
    case optMultiLine
    case optDotMatchesAll
    case optWrapAround
    case optSelectionOnly
    case findNext
    case findPrevious
    case replaceOne
    case replaceAll
    case extractMatchesToNewDoc
    case folderLabel
    case noFolderMounted
    case searchFiles
    case previewReplace
    case applySelectedCount
    case replaceAllNow
    case sampleInputText
    case liveReplacementOutput
    case matchesInDocumentFormat
    case matchesAcrossFilesFormat
    case playgroundMatchesFormat
    case goToLine
    case jumpToFunctionOutline
    case toggleBookmark
    case nextBookmark
    case previousBookmark
    case clearBookmarks

    // Text Menu & BBEdit Text Factory Sheet
    case menuText
    case textFactory
    case openTextFactoryMenu
    case textFactoryPipelineTitle
    case presets
    case builtInAndSavedPresets
    case savePipelineAsPreset
    case deleteCustomPreset
    case presetNameLabel
    case savePreset
    case scopeLabel
    case scopeSelection
    case scopeActiveDocument
    case scopeAllOpenDocuments
    case scopeMountedFolder
    case addOperation
    case runPipeline
    case textFactoryEmptyHint
    case moveStepUp
    case moveStepDown
    case changeCase
    case sortLines
    case sortAscending
    case sortDescending
    case sortNumerically
    case reverseLineOrder
    case processDuplicateLines
    case prefixSuffixLines
    case quoteSingleLines
    case bulletLines
    case customPrefixSuffixMenu
    case processLinesContaining
    case removeBlankLines
    case configurePatternMenu
    case stripTrailingWhitespace
    case zapGremlinsMenu
    case tabsAndIndentation
    case detabMenu
    case entabMenu
    case wrapAndLineNumbers
    case hardWrap80Menu
    case unwrapParagraphsMenu
    case addZeroPaddedLineNumbers
    case removeLineNumbersMenu
    case quotesAndCanonize
    case straightenQuotesMenu
    case educateQuotesMenu
    case canonizePowerShellAliases
    case convertLineEndings
    case encodeDecodeMenu
    case base64Encode
    case base64Decode
    case urlEncode
    case urlDecode
    case formatPrettifyDocument

    // View Menu & Status Bar
    case softWrap
    case showInvisibles
    case lineNumbers
    case pageGuide
    case highlightCurrentLine
    case splitSingle
    case splitVertical
    case splitHorizontal
    case foldAllRegions
    case unfoldAllRegions
    case toggleDataGrid
    case openDataGridBtn
    case switchToCodeBtn
    case toggleLivePreview
    case livePreviewBtn
    case hidePreviewBtn
    case syntaxAndFileType
    case zoomIn
    case zoomOut
    case actualSize100
    case cursorLnColFormat
    case selectionStatsFormat
    case documentStatsFormat
    case fastViewport
    case liveTailActive
    case liveTailIdle
    case outputPill
    case linterOff
    case cleanScript
    case issuesCountFormat
    case updateBadge

    // Tools & Help Menus + Runner Drawer
    case menuTools
    case runPowerShellScript
    case stopRunningScript
    case runSelectionOrLine
    case evaluateWorksheetInline
    case showOutputDrawer
    case hideOutputDrawer
    case psShowCommandMenu
    case runPesterMenu
    case psQuickHelpMenu
    case gitWorkbenchMenu
    case gitCompareWithHead
    case gitStageActiveFile
    case gitRevertActiveFile
    case gitRefreshStatus
    case commandPalette
    case compareDiff
    case clippingsAndSnippetsMenu
    case toggleLiveTailMenu
    case reloadFromDisk
    case keepMyEdits
    case externalDiskModifiedFormat
    case psDiagnosticsMenu
    case quickFixAll
    case switchToScratchpadMenu
    case copyGravityCliCommand
    case githubRepositoryMenu
    case runnerDrawerTitle
    case streamAll
    case streamOut
    case streamWarn
    case streamErrors
    case executingScript
    case runnerEmptyHint

    // Sidebar Details
    case mountFolderEmptyHint
    case emptyFolderNoFiles
    case filterFunctionsPlaceholder
    case showInSidebarOutline
    case manageAndCreateClippings
    case cleanScriptDetail

    // Modal Sheets: New Document, Diff, Clippings, Diagnostics, Command Palette, Column Edit
    case docNameOptionalLabel
    case charEncodingLabel
    case lineEndingsLabel
    case populateStarterTemplate
    case createFileFormat
    case diffSheetTitle
    case leftLabel
    case rightLabel
    case swap
    case diffIdenticalMessage
    case clippingsSheetTitle
    case browseLibrary
    case newCustomClipping
    case clippingNameLabel
    case triggerPrefixLabel
    case descriptionLabel
    case saveCustomClipping
    case searchClippingsPlaceholder
    case insertAtCursor
    case lintingPausedMessage
    case enableLiveLinting
    case commandPalettePlaceholder
    case columnBlockSheetTitle
    case columnBlockTip
    case rectCoordinatesSection
    case operationSection
    case actionLabel
    case currentSlicePreviewSection
    case copyRectangularBlock
    case applyBlockEdit

    // v1.5.0 Workbench Sheets: Show-Command, Quick Help, Pester, SFTP, Data Grid
    case showCommandTitle
    case showCommandSubtitle
    case showCommandEmptyTitle
    case showCommandEmptyHint
    case synthesizedCommand
    case insertIntoScript
    case runNow
    case mandatoryBadge
    case quickHelpTitle
    case queryLivePwsh
    case searchCmdletPlaceholder
    case synopsisHeader
    case syntaxHeader
    case parametersHeader
    case examplesHeader
    case pesterRunnerTitle
    case pesterRunnerSubtitle
    case runningEllipsis
    case rerunTests
    case sftpSheetTitle
    case sftpSheetSubtitle
    case savedBookmarks
    case sftpNoBookmarksHint
    case hostLabel
    case portLabel
    case userLabel
    case bookmarkLabel
    case sshKeyLabel
    case passwordLabel
    case connectingEllipsis
    case browseAction
    case sftpEmptyBrowseHint
    case openDirectoryAction
    case editAction
    case filterRowsPlaceholder
    case addRowAction
    case codeViewAction

    // Settings Scene & Software Update Sheet
    case tabGeneral
    case tabEditor
    case tabAppearance
    case tabUpdates
    case toggleLiveScriptAnalyzer
    case toggleRestoreSession
    case toggleAutoReloadClean
    case cliHelperSection
    case copySymlinkCommand
    case aboutSection
    case versionLabel
    case bundleIdentifierLabel
    case fontSizeFormat
    case tabWidthLabel
    case spaces2
    case spaces4Standard
    case spaces8
    case workspaceThemeLabel
    case liquidGlassHigCaption
    case autoCheckUpdates
    case autoDownloadUpdates
    case feedAndVerificationSection
    case settings
    case checkForUpdates
    case updateAvailable
    case upToDate
    case installAndRelaunch
    case softwareUpdateTitle
    case checkingUpdatesMessage
    case updateErrorTitle
    case viewGitHubReleases
    case checkAgain

    // Native AppKit Alerts & Panels
    case saveChangesPromptFormat
    case saveChangesInformative
    case dontSave
    case unsavedDocsQuitFormat
    case saveAllAndQuit
    case quitWithoutSaving
    case revertGitPromptFormat
    case revertGitInformative
    case revertChanges

    // v1.7.0 Notepad++ Text-First Workflow, Line/Blank Operations & Bookmark Filtering
    case newFromTemplateMenu
    case moveLineUp
    case moveLineDown
    case joinLines
    case lineOperationsMenu
    case blankOperationsMenu
    case removeEmptyLinesStrict
    case trimLeadingWhitespace
    case trimLeadingAndTrailing
    case eolToSpace
    case removeUnnecessaryBlankAndEol
    case sortNaturalAscending
    case sortNaturalDescending
    case bookmarkLinesMenu
    case bookmarkMatchingLines
    case copyBookmarkedLines
    case cutBookmarkedLines
    case deleteBookmarkedLines
    case keepOnlyBookmarkedLines
    case invertBookmarks
    case powerShellToolsMenu
    case toggleWordWrapToolbar
    case toggleShowSymbolsToolbar

    // v1.8.0 Style Tokens, Inline Find Bar, Open-Tabs Search, Macros, Document Map, Tab Protection & Hex/Hash Tools
    case inlineFindBarMenu
    case advancedFindSheetMenu
    case styleTokensMenu
    case markStyleFormat
    case clearStyleFormat
    case clearAllStyles
    case tabOpenTabsSearch
    case searchOpenTabsBtn
    case replaceOpenTabsBtn
    case matchesAcrossOpenTabsFormat
    case menuMacro
    case startRecordingMacro
    case stopRecordingMacro
    case playRecordedMacro
    case runMacroMultipleTimes
    case saveCurrentMacroMenu
    case macroSheetTitle
    case macroRepeatCountLabel
    case macroRunUntilEof
    case macroRecordingBadge
    case documentMapMenu
    case readOnlyMode
    case readOnlyLockedToast
    case pinTab
    case unpinTab
    case closeOtherTabs
    case tabColorMenu
    case tabColorNone
    case converterHashHexMenu
    case converterSheetTitle
    case hashesAndConvertersTab
    case hexInspectorTab
    case insertHashIntoDoc
}

public enum LocalizationCatalog {

    public static func tr(_ key: L10nKey, language: AppLanguage = .system) -> String {
        let code = language.resolvedCode
        return table[code]?[key] ?? table["en"]?[key] ?? key.rawValue
    }

    public static func trf(_ key: L10nKey, language: AppLanguage = .system, _ args: CVarArg...) -> String {
        let format = tr(key, language: language)
        return String(format: format, locale: language.locale, arguments: args)
    }

    public static func hasExplicitTranslation(_ key: L10nKey, language: AppLanguage) -> Bool {
        let code = language.resolvedCode
        guard let value = table[code]?[key] else { return false }
        return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static let table: [String: [L10nKey: String]] = [
        // MARK: - 1. English (EN)
        "en": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "System Default (macOS)",
            .interfaceLanguage: "Interface Language",
            .openDocuments: "Open Documents",
            .diskBrowser: "Disk Browser",
            .functionNavigator: "Function Navigator",
            .noFunctionsFound: "No functions or landmarks found",
            .clippings: "Clippings",
            .diagnostics: "Script Diagnostics",
            .scratchpad: "Scratchpad",
            .newDocument: "New Document",
            .openFile: "Open File…",
            .mountFolder: "Mount Project Folder…",
            .chooseAnotherFolder: "Choose Another Folder…",
            .save: "Save",
            .saveAs: "Save As…",
            .close: "Close",
            .done: "Done",
            .cancel: "Cancel",
            .apply: "Apply",
            .delete: "Delete",
            .copy: "Copy",
            .go: "Go",
            .clear: "Clear",
            .refresh: "Refresh",
            .quickNewPowerShell: "Quick New PowerShell Script",
            .openRemoteSftpMenu: "Open Remote from SFTP / SSH…",
            .openRecent: "Open Recent",
            .noRecentDocuments: "No Recent Documents",
            .clearRecentMenu: "Clear Recent Menu",
            .closeActiveTab: "Close Active Tab",
            .closeDocument: "Close Document",
            .renameTab: "Rename Tab…",
            .openInSecondarySplit: "Open in Secondary Split Pane",
            .quickActions: "Quick Actions",
            .duplicateLine: "Duplicate Line",
            .deleteLine: "Delete Line",
            .selectCurrentLine: "Select Current Line",
            .toggleLineComment: "Toggle Line Comment",
            .indentSelection: "Indent Selection",
            .outdentSelection: "Outdent Selection",
            .columnBlockEditMenu: "Column / Rectangular Block Edit…",
            .menuSearch: "Search",
            .findReplace: "Find & Replace",
            .findReplaceSheetTitle: "Industrial PCRE Find & Replace",
            .multiFileSearchMenu: "Multi-File Search in Folder…",
            .regexPlaygroundMenu: "Live Regex Pattern Playground…",
            .tabDocumentSearch: "Document Find & Replace",
            .tabMultiFileSearch: "Multi-File Search",
            .tabRegexPlayground: "Regex Playground",
            .findLabel: "Find:",
            .replaceLabel: "Replace:",
            .findPlaceholder: "Regular expression or literal string…",
            .replacePlaceholder: "Replacement ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Case Sensitive",
            .optEntireWords: "Entire Words",
            .optMultiLine: "Multi-Line (^$)",
            .optDotMatchesAll: "Dot Matches All",
            .optWrapAround: "Wrap Around",
            .optSelectionOnly: "Selection Only",
            .findNext: "Find Next",
            .findPrevious: "Find Previous",
            .replaceOne: "Replace",
            .replaceAll: "Replace All",
            .extractMatchesToNewDoc: "Extract Matches to New Document",
            .folderLabel: "Folder:",
            .noFolderMounted: "No project folder mounted",
            .searchFiles: "Search Files",
            .previewReplace: "Preview Replace…",
            .applySelectedCount: "Apply Selected (%d)",
            .replaceAllNow: "Replace All Now",
            .sampleInputText: "Sample Input Text",
            .liveReplacementOutput: "Live Replacement Output (%d matches • %lld µs)",
            .matchesInDocumentFormat: "%d matches in active document",
            .matchesAcrossFilesFormat: "%d matches across %d files",
            .playgroundMatchesFormat: "%d playground matches (%lld µs)",
            .goToLine: "Go to Line",
            .jumpToFunctionOutline: "Jump to Function / Outline",
            .toggleBookmark: "Toggle Line Bookmark",
            .nextBookmark: "Next Bookmark",
            .previousBookmark: "Previous Bookmark",
            .clearBookmarks: "Clear Bookmarks in Document",
            .menuText: "Text",
            .textFactory: "Text Factory",
            .openTextFactoryMenu: "Open BBEdit Text Factory Pipeline…",
            .textFactoryPipelineTitle: "BBEdit Text Factory Pipeline",
            .presets: "Presets",
            .builtInAndSavedPresets: "Built-in & Saved Presets",
            .savePipelineAsPreset: "Save Current Pipeline as Preset…",
            .deleteCustomPreset: "Delete Custom Preset",
            .presetNameLabel: "Preset Name:",
            .savePreset: "Save Preset",
            .scopeLabel: "Scope:",
            .scopeSelection: "Selection Only",
            .scopeActiveDocument: "Active Document",
            .scopeAllOpenDocuments: "All Open Documents",
            .scopeMountedFolder: "Mounted Folder (Batch)",
            .addOperation: "Add Operation",
            .runPipeline: "Run Pipeline",
            .textFactoryEmptyHint: "Add one or more BBEdit Text Factory operations to build a reusable pipeline.",
            .moveStepUp: "Move Step Up",
            .moveStepDown: "Move Step Down",
            .changeCase: "Change Case",
            .sortLines: "Sort Lines",
            .sortAscending: "Sort Ascending (A → Z)",
            .sortDescending: "Sort Descending (Z → A)",
            .sortNumerically: "Sort Numerically",
            .reverseLineOrder: "Reverse Line Order",
            .processDuplicateLines: "Process Duplicate Lines",
            .prefixSuffixLines: "Prefix & Suffix Lines",
            .quoteSingleLines: "Quote Lines with Single Quotes ('…')",
            .bulletLines: "Bullet Lines (- …)",
            .customPrefixSuffixMenu: "Custom Prefix / Suffix in Text Factory…",
            .processLinesContaining: "Process Lines Containing…",
            .removeBlankLines: "Remove Blank / Whitespace-Only Lines",
            .configurePatternMenu: "Configure Pattern in Text Factory…",
            .stripTrailingWhitespace: "Strip Trailing Whitespace",
            .zapGremlinsMenu: "Zap Gremlins (Strip Null & Control Bytes)",
            .tabsAndIndentation: "Tabs & Indentation",
            .detabMenu: "Detab (Tabs → Spaces)",
            .entabMenu: "Entab (Spaces → Tabs)",
            .wrapAndLineNumbers: "Wrap & Line Numbers",
            .hardWrap80Menu: "Hard Wrap at Column 80",
            .unwrapParagraphsMenu: "Unwrap Paragraph Line Breaks",
            .addZeroPaddedLineNumbers: "Add Zero-Padded Line Numbers",
            .removeLineNumbersMenu: "Remove Existing Line Numbers",
            .quotesAndCanonize: "Quotes & Canonize",
            .straightenQuotesMenu: "Straighten Curly Quotes (“ ” → \")",
            .educateQuotesMenu: "Educate Curly Quotes (\" → “ ”)",
            .canonizePowerShellAliases: "Canonize PowerShell Shorthand Aliases",
            .convertLineEndings: "Convert Line Endings",
            .encodeDecodeMenu: "Encode / Decode",
            .base64Encode: "Base64 Encode",
            .base64Decode: "Base64 Decode",
            .urlEncode: "URL Percent-Encode",
            .urlDecode: "URL Percent-Decode",
            .formatPrettifyDocument: "Format / Prettify Document",
            .softWrap: "Soft Wrap",
            .showInvisibles: "Show Invisibles",
            .lineNumbers: "Line Numbers",
            .pageGuide: "Page Guides (80 / 120)",
            .highlightCurrentLine: "Highlight Current Cursor Line",
            .splitSingle: "Single Pane",
            .splitVertical: "Vertical Split",
            .splitHorizontal: "Horizontal Split",
            .foldAllRegions: "Fold All Regions",
            .unfoldAllRegions: "Unfold All Regions",
            .toggleDataGrid: "Toggle Structured CSV / JSON Data Grid",
            .openDataGridBtn: "Open Data Grid (⌃⇧G)",
            .switchToCodeBtn: "Switch to Code (⌃⇧G)",
            .toggleLivePreview: "Toggle Live Markdown / HTML Preview",
            .livePreviewBtn: "Live Preview (⌃⌘P)",
            .hidePreviewBtn: "Hide Preview (⌃⌘P)",
            .syntaxAndFileType: "Syntax & File Type",
            .zoomIn: "Zoom In",
            .zoomOut: "Zoom Out",
            .actualSize100: "Actual Size (100%)",
            .cursorLnColFormat: "Ln %d, Col %d",
            .selectionStatsFormat: "Sel: %d chars (%d ln)",
            .documentStatsFormat: "%d lines • %d words • %d chars",
            .fastViewport: "Fast Viewport",
            .liveTailActive: "Live Tail",
            .liveTailIdle: "Tail",
            .outputPill: "Output",
            .linterOff: "Linter Off",
            .cleanScript: "0 Issues",
            .issuesCountFormat: "%d Issues",
            .updateBadge: "Update",
            .menuTools: "Tools",
            .runPowerShellScript: "Run PowerShell / Active Script",
            .stopRunningScript: "Stop Running Script",
            .runSelectionOrLine: "Run Selection or Current Line",
            .evaluateWorksheetInline: "Evaluate Inline (BBEdit Worksheet)",
            .showOutputDrawer: "Show PowerShell Output Drawer",
            .hideOutputDrawer: "Hide PowerShell Output Drawer",
            .psShowCommandMenu: "PowerShell Show-Command Builder…",
            .runPesterMenu: "Run Pester Unit Tests…",
            .psQuickHelpMenu: "PowerShell Cmdlet Quick Help…",
            .gitWorkbenchMenu: "Git Workbench",
            .gitCompareWithHead: "Compare Active File with Git HEAD",
            .gitStageActiveFile: "Stage Active File (git add)",
            .gitRevertActiveFile: "Revert Active File to HEAD…",
            .gitRefreshStatus: "Refresh Git Status",
            .commandPalette: "Command Palette",
            .compareDiff: "Compare Documents (Diff)",
            .clippingsAndSnippetsMenu: "Clippings & Snippets…",
            .toggleLiveTailMenu: "Toggle Live Log Tail on Active File",
            .reloadFromDisk: "Reload from Disk",
            .keepMyEdits: "Keep My Edits",
            .externalDiskModifiedFormat: "“%@” was modified on disk outside GravityEdit while you have unsaved edits.",
            .psDiagnosticsMenu: "PSScriptAnalyzer Diagnostics…",
            .quickFixAll: "Fix All",
            .switchToScratchpadMenu: "Switch to Persistent Scratchpad",
            .copyGravityCliCommand: "Copy 'gravity' CLI Install Command",
            .githubRepositoryMenu: "GravityEdit GitHub Repository",
            .runnerDrawerTitle: "PowerShell & Worksheet Output",
            .streamAll: "All",
            .streamOut: "Out",
            .streamWarn: "Warn",
            .streamErrors: "Errors",
            .executingScript: "Executing script…",
            .runnerEmptyHint: "Press ⌘R to run the active script, F8 to run the current selection/line, or ⌃Return to evaluate inline as a BBEdit Worksheet.",
            .mountFolderEmptyHint: "Mount a project folder to browse scripts and run multi-file regex searches.",
            .emptyFolderNoFiles: "This folder contains no visible files.",
            .filterFunctionsPlaceholder: "Filter functions & landmarks…",
            .showInSidebarOutline: "Show in Sidebar Outline",
            .manageAndCreateClippings: "Manage & Create Clippings…",
            .cleanScriptDetail: "PSScriptAnalyzer found zero warnings or unbalanced delimiters.",
            .docNameOptionalLabel: "Document Name (optional stem):",
            .charEncodingLabel: "Character Encoding:",
            .lineEndingsLabel: "Line Endings:",
            .populateStarterTemplate: "Populate starter template",
            .createFileFormat: "Create %@",
            .diffSheetTitle: "Compare Documents (Myers Diff)",
            .leftLabel: "Left:",
            .rightLabel: "Right:",
            .swap: "Swap",
            .diffIdenticalMessage: "Documents are byte-for-byte identical (normalized line endings).",
            .clippingsSheetTitle: "PowerShell & BBEdit Clippings Library",
            .browseLibrary: "Browse Library",
            .newCustomClipping: "New Custom Clipping",
            .clippingNameLabel: "Clipping Name:",
            .triggerPrefixLabel: "Trigger Prefix (e.g. my-func):",
            .descriptionLabel: "Description:",
            .saveCustomClipping: "Save Custom Clipping",
            .searchClippingsPlaceholder: "Search clippings by name, prefix, or category…",
            .insertAtCursor: "Insert at Cursor",
            .lintingPausedMessage: "Live PSScriptAnalyzer linting is currently paused.",
            .enableLiveLinting: "Enable Live Linting",
            .commandPalettePlaceholder: "Type a command or action… (↑↓ to select, Return to run, Esc to close)",
            .columnBlockSheetTitle: "Column / Rectangular Block Edit",
            .columnBlockTip: "Tip: Hold Option (⌥) + drag in the editor for live multi-line rectangular typing",
            .rectCoordinatesSection: "Rectangular Coordinates (1-Based Inclusive)",
            .operationSection: "Operation",
            .actionLabel: "Action:",
            .currentSlicePreviewSection: "Current Rectangular Slice Preview",
            .copyRectangularBlock: "Copy Rectangular Block",
            .applyBlockEdit: "Apply Block Edit",
            .showCommandTitle: "PowerShell Show-Command Parameter Builder",
            .showCommandSubtitle: "Inspect param() attributes and build a strongly-typed command line",
            .showCommandEmptyTitle: "No PowerShell param(...) blocks or functions found in the active document.",
            .showCommandEmptyHint: "Add a top-level `param(...)` block or `function Verb-Noun { param(...) }` to inspect parameters interactively.",
            .synthesizedCommand: "Synthesized Command",
            .insertIntoScript: "Insert into Script",
            .runNow: "Run Now",
            .mandatoryBadge: "Mandatory",
            .quickHelpTitle: "PowerShell Quick Help Reference (F1)",
            .queryLivePwsh: "Query Live pwsh",
            .searchCmdletPlaceholder: "Search cmdlet or alias…",
            .synopsisHeader: "SYNOPSIS",
            .syntaxHeader: "SYNTAX",
            .parametersHeader: "PARAMETERS",
            .examplesHeader: "EXAMPLES",
            .pesterRunnerTitle: "Pester Unit Test Runner",
            .pesterRunnerSubtitle: "Discover and execute Describe / Context / It assertions",
            .runningEllipsis: "Running…",
            .rerunTests: "Re-Run Tests",
            .sftpSheetTitle: "Open from SFTP / SSH Server",
            .sftpSheetSubtitle: "Uses system SSH Agent, ~/.ssh/config & identity keys — remote tabs save atomically via ⌘S",
            .savedBookmarks: "Saved Bookmarks",
            .sftpNoBookmarksHint: "No saved servers yet. Fill in host & username and click + to bookmark.",
            .hostLabel: "Host:",
            .portLabel: "Port:",
            .userLabel: "User:",
            .bookmarkLabel: "Bookmark:",
            .sshKeyLabel: "SSH Key:",
            .passwordLabel: "Password:",
            .connectingEllipsis: "Connecting…",
            .browseAction: "Browse",
            .sftpEmptyBrowseHint: "Enter host & username and click Browse to inspect remote files.",
            .openDirectoryAction: "Open Dir",
            .editAction: "Edit",
            .filterRowsPlaceholder: "Filter rows…",
            .addRowAction: "Add Row",
            .codeViewAction: "Code View",
            .tabGeneral: "General",
            .tabEditor: "Editor",
            .tabAppearance: "Appearance",
            .tabUpdates: "Updates",
            .toggleLiveScriptAnalyzer: "Enable live PSScriptAnalyzer PowerShell linting",
            .toggleRestoreSession: "Restore open tabs, split layout & mounted folder on launch",
            .toggleAutoReloadClean: "Auto-reload clean files when modified externally on disk",
            .cliHelperSection: "Command-Line Helper (`gravity`)",
            .copySymlinkCommand: "Copy Symlink Command",
            .aboutSection: "About GravityEdit for macOS",
            .versionLabel: "Version",
            .bundleIdentifierLabel: "Bundle Identifier",
            .fontSizeFormat: "Font Size (%.1f pt)",
            .tabWidthLabel: "Tab Width (Spaces):",
            .spaces2: "2 Spaces",
            .spaces4Standard: "4 Spaces (PowerShell Standard)",
            .spaces8: "8 Spaces",
            .workspaceThemeLabel: "Workspace Theme:",
            .liquidGlassHigCaption: "Following Apple Human Interface Guidelines, Liquid Glass translucency is applied strictly to the floating sidebar, window toolbar, morphing tab strip, status pills, and transient overlays — keeping the AppKit code canvas crisp and high-contrast.",
            .autoCheckUpdates: "Automatically check for updates",
            .autoDownloadUpdates: "Automatically download updates in the background",
            .feedAndVerificationSection: "Feed & Verification",
            .settings: "Settings…",
            .checkForUpdates: "Check for Updates…",
            .updateAvailable: "Update Available",
            .upToDate: "GravityEdit is up to date",
            .installAndRelaunch: "Install Update & Relaunch",
            .softwareUpdateTitle: "GravityEdit Software Update",
            .checkingUpdatesMessage: "Checking petrosvassiliou/GravityEdit for macOS updates…",
            .updateErrorTitle: "Update check encountered an error",
            .viewGitHubReleases: "View GitHub Releases",
            .checkAgain: "Check Again",
            .saveChangesPromptFormat: "Do you want to save changes made to “%@”?",
            .saveChangesInformative: "Your changes will be lost if you don’t save them.",
            .dontSave: "Don’t Save",
            .unsavedDocsQuitFormat: "You have %d unsaved document(s).",
            .saveAllAndQuit: "Save All & Quit",
            .quitWithoutSaving: "Quit Without Saving",
            .revertGitPromptFormat: "Revert “%@” to Git HEAD / Saved Baseline?",
            .revertGitInformative: "All uncommitted or unsaved edits in this file will be discarded.",
            .revertChanges: "Revert Changes",
            .newFromTemplateMenu: "New from Template…",
            .moveLineUp: "Move Line Up",
            .moveLineDown: "Move Line Down",
            .joinLines: "Join Lines",
            .lineOperationsMenu: "Line Operations",
            .blankOperationsMenu: "Blank Operations",
            .removeEmptyLinesStrict: "Remove Empty Lines",
            .trimLeadingWhitespace: "Trim Leading Space",
            .trimLeadingAndTrailing: "Trim Leading and Trailing Space",
            .eolToSpace: "EOL to Space",
            .removeUnnecessaryBlankAndEol: "Remove Unnecessary Blank and EOL",
            .sortNaturalAscending: "Sort Lines Naturally (A → Z, 1 → 10)",
            .sortNaturalDescending: "Sort Lines Naturally (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Bookmarks",
            .bookmarkMatchingLines: "Bookmark Matching Lines",
            .copyBookmarkedLines: "Copy Bookmarked Lines",
            .cutBookmarkedLines: "Cut Bookmarked Lines",
            .deleteBookmarkedLines: "Delete Bookmarked Lines",
            .keepOnlyBookmarkedLines: "Remove Unbookmarked Lines",
            .invertBookmarks: "Invert Bookmarks",
            .powerShellToolsMenu: "PowerShell Tools",
            .toggleWordWrapToolbar: "Word Wrap",
            .toggleShowSymbolsToolbar: "Show Whitespace & EOL",
            .inlineFindBarMenu: "Inline Find & Replace Bar",
            .advancedFindSheetMenu: "Advanced Find, Multi-File & Regex…",
            .styleTokensMenu: "Style All Occurrences of Token",
            .markStyleFormat: "Using Style %d",
            .clearStyleFormat: "Clear Style %d",
            .clearAllStyles: "Clear All Styles",
            .tabOpenTabsSearch: "Open Tabs",
            .searchOpenTabsBtn: "Find in All Open Tabs",
            .replaceOpenTabsBtn: "Replace in All Open Tabs",
            .matchesAcrossOpenTabsFormat: "%d matches across %d open tabs",
            .menuMacro: "Macro",
            .startRecordingMacro: "Start Recording",
            .stopRecordingMacro: "Stop Recording",
            .playRecordedMacro: "Playback",
            .runMacroMultipleTimes: "Run a Macro Multiple Times…",
            .saveCurrentMacroMenu: "Save Current Recorded Macro…",
            .macroSheetTitle: "Macro Recorder & Multi-Run",
            .macroRepeatCountLabel: "Run times:",
            .macroRunUntilEof: "Run until the end of file",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Document Map",
            .readOnlyMode: "Read-Only",
            .readOnlyLockedToast: "Document is Read-Only — unlock Read-Only to edit",
            .pinTab: "Pin Tab",
            .unpinTab: "Unpin Tab",
            .closeOtherTabs: "Close Other Tabs",
            .tabColorMenu: "Tab Color",
            .tabColorNone: "No Color",
            .converterHashHexMenu: "Converter, Hash & Hex Inspector…",
            .converterSheetTitle: "Converter, Hash & Hex Inspector",
            .hashesAndConvertersTab: "Hashes & Converters",
            .hexInspectorTab: "Hex / Byte Inspector",
            .insertHashIntoDoc: "Insert into Document"
        ],

        // MARK: - 2. Deutsch (DE)
        "de": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "Systemstandard (macOS)",
            .interfaceLanguage: "Oberflächensprache",
            .openDocuments: "Offene Dokumente",
            .diskBrowser: "Datei-Browser",
            .functionNavigator: "Funktionsnavigator",
            .noFunctionsFound: "Keine Funktionen oder Sprungmarken gefunden",
            .clippings: "Textbausteine",
            .diagnostics: "Skript-Diagnose",
            .scratchpad: "Notizblock",
            .newDocument: "Neues Dokument",
            .openFile: "Datei öffnen…",
            .mountFolder: "Projektordner einbinden…",
            .chooseAnotherFolder: "Anderen Ordner wählen…",
            .save: "Sichern",
            .saveAs: "Sichern unter…",
            .close: "Schließen",
            .done: "Fertig",
            .cancel: "Abbrechen",
            .apply: "Anwenden",
            .delete: "Löschen",
            .copy: "Kopieren",
            .go: "Los",
            .clear: "Leeren",
            .refresh: "Aktualisieren",
            .quickNewPowerShell: "Neues PowerShell-Skript (Schnell)",
            .openRemoteSftpMenu: "Remote über SFTP / SSH öffnen…",
            .openRecent: "Benutzte Dokumente",
            .noRecentDocuments: "Keine benutzten Dokumente",
            .clearRecentMenu: "Einträge löschen",
            .closeActiveTab: "Aktiven Tab schließen",
            .closeDocument: "Dokument schließen",
            .renameTab: "Tab umbenennen…",
            .openInSecondarySplit: "Im zweiten Teilfenster öffnen",
            .quickActions: "Schnellaktionen",
            .duplicateLine: "Zeile duplizieren",
            .deleteLine: "Zeile löschen",
            .selectCurrentLine: "Aktuelle Zeile auswählen",
            .toggleLineComment: "Zeilenkommentar umschalten",
            .indentSelection: "Auswahl einrücken",
            .outdentSelection: "Auswahl ausrücken",
            .columnBlockEditMenu: "Spalten- / Rechteckblock bearbeiten…",
            .menuSearch: "Suchen",
            .findReplace: "Suchen & Ersetzen",
            .findReplaceSheetTitle: "PCRE Suchen & Ersetzen",
            .multiFileSearchMenu: "Dateien im Ordner durchsuchen…",
            .regexPlaygroundMenu: "Live-Regex-Testumgebung…",
            .tabDocumentSearch: "Dokument-Suche",
            .tabMultiFileSearch: "Mehrdatei-Suche",
            .tabRegexPlayground: "Regex-Labor",
            .findLabel: "Suchen:",
            .replaceLabel: "Ersetzen:",
            .findPlaceholder: "Regulärer Ausdruck oder Suchtext…",
            .replacePlaceholder: "Ersetzung ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Groß-/Kleinschreibung",
            .optEntireWords: "Ganze Wörter",
            .optMultiLine: "Mehrzeilig (^$)",
            .optDotMatchesAll: "Punkt trifft alles",
            .optWrapAround: "Am Ende fortsetzen",
            .optSelectionOnly: "Nur in Auswahl",
            .findNext: "Weitersuchen",
            .findPrevious: "Vorheriges suchen",
            .replaceOne: "Ersetzen",
            .replaceAll: "Alle ersetzen",
            .extractMatchesToNewDoc: "Treffer in neues Dokument extrahieren",
            .folderLabel: "Ordner:",
            .noFolderMounted: "Kein Projektordner eingebunden",
            .searchFiles: "Dateien durchsuchen",
            .previewReplace: "Ersetzungsvorschau…",
            .applySelectedCount: "Ausgewählte anwenden (%d)",
            .replaceAllNow: "Jetzt alle ersetzen",
            .sampleInputText: "Beispiel-Eingabetext",
            .liveReplacementOutput: "Live-Ersetzungsvorschau (%d Treffer • %lld µs)",
            .matchesInDocumentFormat: "%d Treffer im aktiven Dokument",
            .matchesAcrossFilesFormat: "%d Treffer in %d Dateien",
            .playgroundMatchesFormat: "%d Labor-Treffer (%lld µs)",
            .goToLine: "Gehe zu Zeile",
            .jumpToFunctionOutline: "Zu Funktion / Gliederung springen",
            .toggleBookmark: "Zeilen-Lesezeichen umschalten",
            .nextBookmark: "Nächstes Lesezeichen",
            .previousBookmark: "Vorheriges Lesezeichen",
            .clearBookmarks: "Lesezeichen im Dokument löschen",
            .menuText: "Text",
            .textFactory: "Text-Fabrik",
            .openTextFactoryMenu: "BBEdit Text-Fabrik-Pipeline öffnen…",
            .textFactoryPipelineTitle: "BBEdit Text-Fabrik-Pipeline",
            .presets: "Vorlagen",
            .builtInAndSavedPresets: "Integrierte & gespeicherte Vorlagen",
            .savePipelineAsPreset: "Aktuelle Pipeline als Vorlage sichern…",
            .deleteCustomPreset: "Eigene Vorlage löschen",
            .presetNameLabel: "Vorlagenname:",
            .savePreset: "Vorlage sichern",
            .scopeLabel: "Bereich:",
            .scopeSelection: "Nur Auswahl",
            .scopeActiveDocument: "Aktives Dokument",
            .scopeAllOpenDocuments: "Alle offenen Dokumente",
            .scopeMountedFolder: "Eingebundener Ordner (Stapel)",
            .addOperation: "Operation hinzufügen",
            .runPipeline: "Pipeline ausführen",
            .textFactoryEmptyHint: "Fügen Sie eine oder mehrere Text-Fabrik-Operationen für eine wiederverwendbare Pipeline hinzu.",
            .moveStepUp: "Schritt nach oben",
            .moveStepDown: "Schritt nach unten",
            .changeCase: "Groß-/Kleinschreibung ändern",
            .sortLines: "Zeilen sortieren",
            .sortAscending: "Aufsteigend sortieren (A → Z)",
            .sortDescending: "Absteigend sortieren (Z → A)",
            .sortNumerically: "Numerisch sortieren",
            .reverseLineOrder: "Zeilenreihenfolge umkehren",
            .processDuplicateLines: "Doppelte Zeilen verarbeiten",
            .prefixSuffixLines: "Zeilen-Präfix & -Suffix",
            .quoteSingleLines: "Zeilen in einfache Anführungszeichen setzen ('…')",
            .bulletLines: "Aufzählungszeichen voranstellen (- …)",
            .customPrefixSuffixMenu: "Eigenes Präfix / Suffix in Text-Fabrik…",
            .processLinesContaining: "Zeilen mit Muster verarbeiten…",
            .removeBlankLines: "Leerzeilen entfernen",
            .configurePatternMenu: "Muster in Text-Fabrik konfigurieren…",
            .stripTrailingWhitespace: "Leerzeichen am Zeilenende entfernen",
            .zapGremlinsMenu: "Gremlins entfernen (Null- & Steuerbytes)",
            .tabsAndIndentation: "Tabulatoren & Einrückung",
            .detabMenu: "Detab (Tabs → Leerzeichen)",
            .entabMenu: "Entab (Leerzeichen → Tabs)",
            .wrapAndLineNumbers: "Umbruch & Zeilennummern",
            .hardWrap80Menu: "Fester Umbruch bei Spalte 80",
            .unwrapParagraphsMenu: "Absatzumbrüche zusammenführen",
            .addZeroPaddedLineNumbers: "Zeilennummern voranstellen",
            .removeLineNumbersMenu: "Vorhandene Zeilennummern entfernen",
            .quotesAndCanonize: "Anführungszeichen & Ersetzungstabelle",
            .straightenQuotesMenu: "Typografische Anführungszeichen glätten (“ ” → \")",
            .educateQuotesMenu: "Typografische Anführungszeichen setzen (\" → “ ”)",
            .canonizePowerShellAliases: "PowerShell-Kurzaliase ausschreiben",
            .convertLineEndings: "Zeilenenden konvertieren",
            .encodeDecodeMenu: "Codieren / Decodieren",
            .base64Encode: "Base64-codieren",
            .base64Decode: "Base64-decodieren",
            .urlEncode: "URL-Prozent-codieren",
            .urlDecode: "URL-Prozent-decodieren",
            .formatPrettifyDocument: "Dokument formatieren / verschönern",
            .softWrap: "Zeilenumbruch",
            .showInvisibles: "Steuerzeichen anzeigen",
            .lineNumbers: "Zeilennummern",
            .pageGuide: "Seitenlinien (80 / 120)",
            .highlightCurrentLine: "Aktuelle Cursorzeile hervorheben",
            .splitSingle: "Einzelansicht",
            .splitVertical: "Vertikal teilen",
            .splitHorizontal: "Horizontal teilen",
            .foldAllRegions: "Alle Bereiche einklappen",
            .unfoldAllRegions: "Alle Bereiche ausklappen",
            .toggleDataGrid: "CSV- / JSON-Datengitter umschalten",
            .openDataGridBtn: "Datengitter öffnen (⌃⇧G)",
            .switchToCodeBtn: "Zur Codeansicht (⌃⇧G)",
            .toggleLivePreview: "Live-Markdown- / HTML-Vorschau umschalten",
            .livePreviewBtn: "Live-Vorschau (⌃⌘P)",
            .hidePreviewBtn: "Vorschau ausblenden (⌃⌘P)",
            .syntaxAndFileType: "Syntax & Dateityp",
            .zoomIn: "Vergrößern",
            .zoomOut: "Verkleinern",
            .actualSize100: "Originalgröße (100 %)",
            .cursorLnColFormat: "Zl %d, Sp %d",
            .selectionStatsFormat: "Ausw.: %d Zeich. (%d Zl)",
            .documentStatsFormat: "%d Zeilen • %d Wörter • %d Zeichen",
            .fastViewport: "Schnellansicht",
            .liveTailActive: "Live-Tail",
            .liveTailIdle: "Tail",
            .outputPill: "Ausgabe",
            .linterOff: "Linter aus",
            .cleanScript: "0 Probleme",
            .issuesCountFormat: "%d Probleme",
            .updateBadge: "Update",
            .menuTools: "Werkzeuge",
            .runPowerShellScript: "PowerShell / Aktives Skript ausführen",
            .stopRunningScript: "Laufendes Skript stoppen",
            .runSelectionOrLine: "Auswahl oder aktuelle Zeile ausführen",
            .evaluateWorksheetInline: "Inline auswerten (BBEdit-Worksheet)",
            .showOutputDrawer: "PowerShell-Ausgabebereich einblenden",
            .hideOutputDrawer: "PowerShell-Ausgabebereich ausblenden",
            .psShowCommandMenu: "PowerShell Show-Command-Generator…",
            .runPesterMenu: "Pester-Komponententests ausführen…",
            .psQuickHelpMenu: "PowerShell-Cmdlet-Schnellhilfe…",
            .gitWorkbenchMenu: "Git-Arbeitsbereich",
            .gitCompareWithHead: "Aktive Datei mit Git HEAD vergleichen",
            .gitStageActiveFile: "Aktive Datei vormerken (git add)",
            .gitRevertActiveFile: "Aktive Datei auf HEAD zurücksetzen…",
            .gitRefreshStatus: "Git-Status aktualisieren",
            .commandPalette: "Befehlspalette",
            .compareDiff: "Dokumente vergleichen (Diff)",
            .clippingsAndSnippetsMenu: "Textbausteine & Snippets…",
            .toggleLiveTailMenu: "Live-Log-Tail für aktive Datei umschalten",
            .reloadFromDisk: "Von Festplatte neu laden",
            .keepMyEdits: "Meine Änderungen behalten",
            .externalDiskModifiedFormat: "„%@“ wurde außerhalb von GravityEdit auf der Festplatte geändert, während ungesicherte Änderungen vorliegen.",
            .psDiagnosticsMenu: "PSScriptAnalyzer-Diagnose…",
            .quickFixAll: "Alle beheben",
            .switchToScratchpadMenu: "Zum dauerhaften Notizblock wechseln",
            .copyGravityCliCommand: "Installationsbefehl für ‚gravity‘-CLI kopieren",
            .githubRepositoryMenu: "GravityEdit GitHub-Repository",
            .runnerDrawerTitle: "PowerShell- & Worksheet-Ausgabe",
            .streamAll: "Alle",
            .streamOut: "Ausg.",
            .streamWarn: "Warn.",
            .streamErrors: "Fehler",
            .executingScript: "Skript wird ausgeführt…",
            .runnerEmptyHint: "Drücken Sie ⌘R zum Ausführen des Skripts, F8 für die Auswahl/Zeile oder ⌃Eingabe für BBEdit-Worksheet-Auswertung.",
            .mountFolderEmptyHint: "Binden Sie einen Projektordner ein, um Skripte zu durchsuchen und Mehrdatei-Suchen auszuführen.",
            .emptyFolderNoFiles: "Dieser Ordner enthält keine sichtbaren Dateien.",
            .filterFunctionsPlaceholder: "Funktionen & Marken filtern…",
            .showInSidebarOutline: "In Seitenleisten-Gliederung zeigen",
            .manageAndCreateClippings: "Textbausteine verwalten & erstellen…",
            .cleanScriptDetail: "PSScriptAnalyzer hat keine Warnungen oder unbalancierten Klammern gefunden.",
            .docNameOptionalLabel: "Dokumentname (optionaler Stamm):",
            .charEncodingLabel: "Zeichencodierung:",
            .lineEndingsLabel: "Zeilenenden:",
            .populateStarterTemplate: "Startvorlage einfügen",
            .createFileFormat: "%@ erstellen",
            .diffSheetTitle: "Dokumente vergleichen (Myers-Diff)",
            .leftLabel: "Links:",
            .rightLabel: "Rechts:",
            .swap: "Tauschen",
            .diffIdenticalMessage: "Die Dokumente sind Byte für Byte identisch (normalisierte Zeilenenden).",
            .clippingsSheetTitle: "PowerShell- & BBEdit-Textbausteine",
            .browseLibrary: "Bibliothek durchsuchen",
            .newCustomClipping: "Neuer eigener Baustein",
            .clippingNameLabel: "Bausteinname:",
            .triggerPrefixLabel: "Auslöser-Kürzel (z. B. my-func):",
            .descriptionLabel: "Beschreibung:",
            .saveCustomClipping: "Eigenen Baustein sichern",
            .searchClippingsPlaceholder: "Textbausteine nach Name, Kürzel oder Kategorie filtern…",
            .insertAtCursor: "Am Cursor einfügen",
            .lintingPausedMessage: "Die Live-Prüfung mit PSScriptAnalyzer ist derzeit pausiert.",
            .enableLiveLinting: "Live-Prüfung aktivieren",
            .commandPalettePlaceholder: "Befehl oder Aktion eingeben… (↑↓ wählen, Eingabe starten, Esc schließen)",
            .columnBlockSheetTitle: "Spalten- / Rechteckblock-Bearbeitung",
            .columnBlockTip: "Tipp: Option (⌥) gedrückt halten + ziehen für mehrzeilige Spalteneingabe im Editor",
            .rectCoordinatesSection: "Rechteck-Koordinaten (1-basiert inklusive)",
            .operationSection: "Aktion",
            .actionLabel: "Aktion:",
            .currentSlicePreviewSection: "Aktuelle Spaltenblock-Vorschau",
            .copyRectangularBlock: "Rechteckblock kopieren",
            .applyBlockEdit: "Blockbearbeitung anwenden",
            .showCommandTitle: "PowerShell Show-Command-Parameter-Editor",
            .showCommandSubtitle: "param()-Attribute prüfen und typisierte Befehlszeilen erstellen",
            .showCommandEmptyTitle: "Keine PowerShell-param(...)-Blöcke oder Funktionen im aktiven Dokument gefunden.",
            .showCommandEmptyHint: "Fügen Sie einen `param(...)`-Block oder `function Verb-Noun { param(...) }` hinzu, um Parameter interaktiv auszufüllen.",
            .synthesizedCommand: "Generierter Befehl",
            .insertIntoScript: "In Skript einfügen",
            .runNow: "Jetzt ausführen",
            .mandatoryBadge: "Pflichtfeld",
            .quickHelpTitle: "PowerShell-Schnellhilfe (F1)",
            .queryLivePwsh: "Live-pwsh abfragen",
            .searchCmdletPlaceholder: "Cmdlet oder Alias suchen…",
            .synopsisHeader: "KURZBESCHREIBUNG",
            .syntaxHeader: "SYNTAX",
            .parametersHeader: "PARAMETER",
            .examplesHeader: "BEISPIELE",
            .pesterRunnerTitle: "Pester-Komponententests",
            .pesterRunnerSubtitle: "Describe- / Context- / It-Tests erkennen und ausführen",
            .runningEllipsis: "Läuft…",
            .rerunTests: "Tests erneut starten",
            .sftpSheetTitle: "Vom SFTP- / SSH-Server öffnen",
            .sftpSheetSubtitle: "Nutzt SSH-Agent, ~/.ssh/config & Schlüsseldateien — direktes Sichern per ⌘S",
            .savedBookmarks: "Gespeicherte Lesezeichen",
            .sftpNoBookmarksHint: "Noch keine Server gespeichert. Host & Benutzer eingeben und + klicken.",
            .hostLabel: "Host:",
            .portLabel: "Port:",
            .userLabel: "Benutzer:",
            .bookmarkLabel: "Lesezeichen:",
            .sshKeyLabel: "SSH-Schlüssel:",
            .passwordLabel: "Passwort:",
            .connectingEllipsis: "Verbinde…",
            .browseAction: "Durchsuchen",
            .sftpEmptyBrowseHint: "Host & Benutzer eingeben und auf Durchsuchen klicken, um Remote-Dateien anzuzeigen.",
            .openDirectoryAction: "Ordner öffnen",
            .editAction: "Bearbeiten",
            .filterRowsPlaceholder: "Zeilen filtern…",
            .addRowAction: "Zeile hinzufügen",
            .codeViewAction: "Codeansicht",
            .tabGeneral: "Allgemein",
            .tabEditor: "Editor",
            .tabAppearance: "Darstellung",
            .tabUpdates: "Updates",
            .toggleLiveScriptAnalyzer: "Live-PowerShell-Prüfung mit PSScriptAnalyzer aktivieren",
            .toggleRestoreSession: "Offene Tabs, Teilansicht & Projektordner beim Start wiederherstellen",
            .toggleAutoReloadClean: "Unveränderte Dateien bei externen Änderungen automatisch neu laden",
            .cliHelperSection: "Befehlszeilen-Werkzeug (`gravity`)",
            .copySymlinkCommand: "Symlink-Befehl kopieren",
            .aboutSection: "Über GravityEdit für macOS",
            .versionLabel: "Version",
            .bundleIdentifierLabel: "Bundle-ID",
            .fontSizeFormat: "Schriftgröße (%.1f pt)",
            .tabWidthLabel: "Tabulatorbreite (Leerzeichen):",
            .spaces2: "2 Leerzeichen",
            .spaces4Standard: "4 Leerzeichen (PowerShell-Standard)",
            .spaces8: "8 Leerzeichen",
            .workspaceThemeLabel: "Arbeitsbereich-Design:",
            .liquidGlassHigCaption: "Gemäß den Apple Human Interface Guidelines wird Liquid-Glass-Transparenz gezielt auf Seitenleiste, Symbolleiste, Tableiste, Statuspillen und Dialoge angewendet — die Codefläche bleibt gestochen scharf.",
            .autoCheckUpdates: "Automatisch nach Updates suchen",
            .autoDownloadUpdates: "Updates automatisch im Hintergrund laden",
            .feedAndVerificationSection: "Update-Feed & Signaturprüfung",
            .settings: "Einstellungen…",
            .checkForUpdates: "Nach Updates suchen…",
            .updateAvailable: "Update verfügbar",
            .upToDate: "GravityEdit ist auf dem neuesten Stand",
            .installAndRelaunch: "Update installieren & neu starten",
            .softwareUpdateTitle: "GravityEdit Softwareupdate",
            .checkingUpdatesMessage: "Suche nach macOS-Updates auf petrosvassiliou/GravityEdit…",
            .updateErrorTitle: "Fehler bei der Suche nach Updates",
            .viewGitHubReleases: "GitHub-Releases öffnen",
            .checkAgain: "Erneut prüfen",
            .saveChangesPromptFormat: "Möchten Sie die Änderungen an „%@“ sichern?",
            .saveChangesInformative: "Ihre Änderungen gehen verloren, wenn Sie nicht sichern.",
            .dontSave: "Nicht sichern",
            .unsavedDocsQuitFormat: "Es gibt %d ungesicherte Dokumente.",
            .saveAllAndQuit: "Alle sichern & beenden",
            .quitWithoutSaving: "Ohne Sichern beenden",
            .revertGitPromptFormat: "„%@“ auf Git HEAD / letzten Stand zurücksetzen?",
            .revertGitInformative: "Alle ungesicherten Änderungen in dieser Datei werden verworfen.",
            .revertChanges: "Änderungen verwerfen",
            .newFromTemplateMenu: "Neu aus Vorlage…",
            .moveLineUp: "Zeile nach oben verschieben",
            .moveLineDown: "Zeile nach unten verschieben",
            .joinLines: "Zeilen verbinden",
            .lineOperationsMenu: "Zeilenoperationen",
            .blankOperationsMenu: "Leerzeichen-Operationen",
            .removeEmptyLinesStrict: "Leere Zeilen entfernen",
            .trimLeadingWhitespace: "Führende Leerzeichen entfernen",
            .trimLeadingAndTrailing: "Führende und nachfolgende Leerzeichen entfernen",
            .eolToSpace: "Zeilenumbruch in Leerzeichen",
            .removeUnnecessaryBlankAndEol: "Überflüssige Leerzeichen und Umbrüche entfernen",
            .sortNaturalAscending: "Natürlich sortieren (A → Z, 1 → 10)",
            .sortNaturalDescending: "Natürlich sortieren (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Lesezeichen",
            .bookmarkMatchingLines: "Trefferzeilen mit Lesezeichen markieren",
            .copyBookmarkedLines: "Lesezeichen-Zeilen kopieren",
            .cutBookmarkedLines: "Lesezeichen-Zeilen ausschneiden",
            .deleteBookmarkedLines: "Lesezeichen-Zeilen löschen",
            .keepOnlyBookmarkedLines: "Zeilen ohne Lesezeichen entfernen",
            .invertBookmarks: "Lesezeichen umkehren",
            .powerShellToolsMenu: "PowerShell-Werkzeuge",
            .toggleWordWrapToolbar: "Zeilenumbruch",
            .toggleShowSymbolsToolbar: "Leerzeichen & Zeilenenden anzeigen",
            .inlineFindBarMenu: "Kompakte Such- & Ersetzen-Leiste",
            .advancedFindSheetMenu: "Erweiterte Suche, Multi-Datei & Regex…",
            .styleTokensMenu: "Alle Vorkommen farbig markieren",
            .markStyleFormat: "Mit Stil %d markieren",
            .clearStyleFormat: "Stil %d löschen",
            .clearAllStyles: "Alle Stil-Markierungen löschen",
            .tabOpenTabsSearch: "Offene Tabs",
            .searchOpenTabsBtn: "In allen offenen Tabs suchen",
            .replaceOpenTabsBtn: "In allen offenen Tabs ersetzen",
            .matchesAcrossOpenTabsFormat: "%d Treffer in %d offenen Tabs",
            .menuMacro: "Makro",
            .startRecordingMacro: "Aufzeichnung starten",
            .stopRecordingMacro: "Aufzeichnung beenden",
            .playRecordedMacro: "Makro abspielen",
            .runMacroMultipleTimes: "Makro mehrfach ausführen…",
            .saveCurrentMacroMenu: "Aufgezeichnetes Makro speichern…",
            .macroSheetTitle: "Makro-Recorder & Mehrfachausführung",
            .macroRepeatCountLabel: "Anzahl Durchläufe:",
            .macroRunUntilEof: "Bis zum Dateiende ausführen",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Dokumentkarte (Minimap)",
            .readOnlyMode: "Schreibgeschützt",
            .readOnlyLockedToast: "Dokument ist schreibgeschützt — Schreibschutz zum Bearbeiten aufheben",
            .pinTab: "Tab anheften",
            .unpinTab: "Tab lösen",
            .closeOtherTabs: "Andere Tabs schließen",
            .tabColorMenu: "Tab-Farbe",
            .tabColorNone: "Keine Farbe",
            .converterHashHexMenu: "Konverter, Hash & Hex-Inspektor…",
            .converterSheetTitle: "Konverter, Hash & Hex-Inspektor",
            .hashesAndConvertersTab: "Hashes & Konverter",
            .hexInspectorTab: "Hex- / Byte-Inspektor",
            .insertHashIntoDoc: "In Dokument einfügen"
        ],

        // MARK: - 3. Español (ES)
        "es": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "Predeterminado del sistema (macOS)",
            .interfaceLanguage: "Idioma de la interfaz",
            .openDocuments: "Documentos abiertos",
            .diskBrowser: "Explorador de disco",
            .functionNavigator: "Navegador de funciones",
            .noFunctionsFound: "No se encontraron funciones ni marcadores",
            .clippings: "Recortes",
            .diagnostics: "Diagnóstico de script",
            .scratchpad: "Bloc de notas",
            .newDocument: "Nuevo documento",
            .openFile: "Abrir archivo…",
            .mountFolder: "Montar carpeta de proyecto…",
            .chooseAnotherFolder: "Elegir otra carpeta…",
            .save: "Guardar",
            .saveAs: "Guardar como…",
            .close: "Cerrar",
            .done: "Listo",
            .cancel: "Cancelar",
            .apply: "Aplicar",
            .delete: "Eliminar",
            .copy: "Copiar",
            .go: "Ir",
            .clear: "Limpiar",
            .refresh: "Actualizar",
            .quickNewPowerShell: "Nuevo script de PowerShell rápido",
            .openRemoteSftpMenu: "Abrir remoto por SFTP / SSH…",
            .openRecent: "Abrir recientes",
            .noRecentDocuments: "No hay documentos recientes",
            .clearRecentMenu: "Borrar recientes",
            .closeActiveTab: "Cerrar pestaña activa",
            .closeDocument: "Cerrar documento",
            .renameTab: "Renombrar pestaña…",
            .openInSecondarySplit: "Abrir en panel dividido secundario",
            .quickActions: "Acciones rápidas",
            .duplicateLine: "Duplicar línea",
            .deleteLine: "Eliminar línea",
            .selectCurrentLine: "Seleccionar línea actual",
            .toggleLineComment: "Alternar comentario de línea",
            .indentSelection: "Aumentar sangría",
            .outdentSelection: "Reducir sangría",
            .columnBlockEditMenu: "Edición de bloque / columna rectangular…",
            .menuSearch: "Buscar",
            .findReplace: "Buscar y reemplazar",
            .findReplaceSheetTitle: "Búsqueda y reemplazo PCRE industrial",
            .multiFileSearchMenu: "Búsqueda multiarchivo en carpeta…",
            .regexPlaygroundMenu: "Laboratorio de expresiones regulares…",
            .tabDocumentSearch: "Documento actual",
            .tabMultiFileSearch: "Búsqueda multiarchivo",
            .tabRegexPlayground: "Laboratorio Regex",
            .findLabel: "Buscar:",
            .replaceLabel: "Reemplazar:",
            .findPlaceholder: "Expresión regular o texto literal…",
            .replacePlaceholder: "Reemplazo ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Mayús./minús.",
            .optEntireWords: "Palabras completas",
            .optMultiLine: "Multilínea (^$)",
            .optDotMatchesAll: "El punto coincide con todo",
            .optWrapAround: "Búsqueda circular",
            .optSelectionOnly: "Solo en selección",
            .findNext: "Buscar siguiente",
            .findPrevious: "Buscar anterior",
            .replaceOne: "Reemplazar",
            .replaceAll: "Reemplazar todo",
            .extractMatchesToNewDoc: "Extraer coincidencias a nuevo documento",
            .folderLabel: "Carpeta:",
            .noFolderMounted: "Ninguna carpeta de proyecto montada",
            .searchFiles: "Buscar en archivos",
            .previewReplace: "Vista previa de reemplazo…",
            .applySelectedCount: "Aplicar seleccionados (%d)",
            .replaceAllNow: "Reemplazar todo ahora",
            .sampleInputText: "Texto de prueba",
            .liveReplacementOutput: "Resultado en vivo (%d coincidencias • %lld µs)",
            .matchesInDocumentFormat: "%d coincidencias en el documento activo",
            .matchesAcrossFilesFormat: "%d coincidencias en %d archivos",
            .playgroundMatchesFormat: "%d coincidencias de prueba (%lld µs)",
            .goToLine: "Ir a la línea",
            .jumpToFunctionOutline: "Ir a función / esquema",
            .toggleBookmark: "Alternar marcador de línea",
            .nextBookmark: "Siguiente marcador",
            .previousBookmark: "Marcador anterior",
            .clearBookmarks: "Borrar marcadores del documento",
            .menuText: "Texto",
            .textFactory: "Fábrica de texto",
            .openTextFactoryMenu: "Abrir canalización Text Factory de BBEdit…",
            .textFactoryPipelineTitle: "Canalización Text Factory de BBEdit",
            .presets: "Ajustes predefinidos",
            .builtInAndSavedPresets: "Preajustes integrados y guardados",
            .savePipelineAsPreset: "Guardar canalización actual como preajuste…",
            .deleteCustomPreset: "Eliminar preajuste personalizado",
            .presetNameLabel: "Nombre del preajuste:",
            .savePreset: "Guardar preajuste",
            .scopeLabel: "Ámbito:",
            .scopeSelection: "Solo selección",
            .scopeActiveDocument: "Documento activo",
            .scopeAllOpenDocuments: "Todos los documentos abiertos",
            .scopeMountedFolder: "Carpeta montada (lote)",
            .addOperation: "Añadir operación",
            .runPipeline: "Ejecutar canalización",
            .textFactoryEmptyHint: "Añada una o más operaciones de Text Factory para crear un flujo reutilizable.",
            .moveStepUp: "Subir paso",
            .moveStepDown: "Bajar paso",
            .changeCase: "Cambiar mayúsculas/minúsculas",
            .sortLines: "Ordenar líneas",
            .sortAscending: "Orden ascendente (A → Z)",
            .sortDescending: "Orden descendente (Z → A)",
            .sortNumerically: "Orden numérico",
            .reverseLineOrder: "Invertir orden de líneas",
            .processDuplicateLines: "Procesar líneas duplicadas",
            .prefixSuffixLines: "Prefijo y sufijo de líneas",
            .quoteSingleLines: "Entrecomillar líneas con comillas simples ('…')",
            .bulletLines: "Añadir viñetas a las líneas (- …)",
            .customPrefixSuffixMenu: "Prefijo / sufijo personalizado en Text Factory…",
            .processLinesContaining: "Procesar líneas que contengan…",
            .removeBlankLines: "Eliminar líneas vacías o en blanco",
            .configurePatternMenu: "Configurar patrón en Text Factory…",
            .stripTrailingWhitespace: "Eliminar espacios finales",
            .zapGremlinsMenu: "Eliminar Gremlins (bytes nulos y de control)",
            .tabsAndIndentation: "Tabulaciones y sangría",
            .detabMenu: "Detab (Tabulaciones → Espacios)",
            .entabMenu: "Entab (Espacios → Tabulaciones)",
            .wrapAndLineNumbers: "Ajuste y números de línea",
            .hardWrap80Menu: "Ajuste fijo en columna 80",
            .unwrapParagraphsMenu: "Unir saltos de línea de párrafo",
            .addZeroPaddedLineNumbers: "Añadir números de línea con ceros",
            .removeLineNumbersMenu: "Quitar números de línea existentes",
            .quotesAndCanonize: "Comillas y canonización",
            .straightenQuotesMenu: "Enderezar comillas tipográficas (“ ” → \")",
            .educateQuotesMenu: "Convertir a comillas tipográficas (\" → “ ”)",
            .canonizePowerShellAliases: "Expandir alias abreviados de PowerShell",
            .convertLineEndings: "Convertir saltos de línea",
            .encodeDecodeMenu: "Codificar / Decodificar",
            .base64Encode: "Codificar en Base64",
            .base64Decode: "Decodificar Base64",
            .urlEncode: "Codificar URL (%)",
            .urlDecode: "Decodificar URL (%)",
            .formatPrettifyDocument: "Formatear / embellecer documento",
            .softWrap: "Ajuste de línea",
            .showInvisibles: "Mostrar invisibles",
            .lineNumbers: "Números de línea",
            .pageGuide: "Guías de página (80 / 120)",
            .highlightCurrentLine: "Resaltar línea actual del cursor",
            .splitSingle: "Panel único",
            .splitVertical: "División vertical",
            .splitHorizontal: "División horizontal",
            .foldAllRegions: "Plegar todas las regiones",
            .unfoldAllRegions: "Desplegar todas las regiones",
            .toggleDataGrid: "Alternar cuadrícula de datos CSV / JSON",
            .openDataGridBtn: "Abrir cuadrícula (⌃⇧G)",
            .switchToCodeBtn: "Ver código (⌃⇧G)",
            .toggleLivePreview: "Alternar vista previa Markdown / HTML",
            .livePreviewBtn: "Vista previa (⌃⌘P)",
            .hidePreviewBtn: "Ocultar vista previa (⌃⌘P)",
            .syntaxAndFileType: "Sintaxis y tipo de archivo",
            .zoomIn: "Acercar",
            .zoomOut: "Alejar",
            .actualSize100: "Tamaño real (100 %)",
            .cursorLnColFormat: "Lín %d, Col %d",
            .selectionStatsFormat: "Sel.: %d car. (%d lín)",
            .documentStatsFormat: "%d líneas • %d palabras • %d caracteres",
            .fastViewport: "Vista rápida",
            .liveTailActive: "Tail activo",
            .liveTailIdle: "Tail",
            .outputPill: "Salida",
            .linterOff: "Linter desact.",
            .cleanScript: "0 problemas",
            .issuesCountFormat: "%d problemas",
            .updateBadge: "Actualizar",
            .menuTools: "Herramientas",
            .runPowerShellScript: "Ejecutar PowerShell / script activo",
            .stopRunningScript: "Detener script en ejecución",
            .runSelectionOrLine: "Ejecutar selección o línea actual",
            .evaluateWorksheetInline: "Evaluar en línea (BBEdit Worksheet)",
            .showOutputDrawer: "Mostrar panel de salida de PowerShell",
            .hideOutputDrawer: "Ocultar panel de salida de PowerShell",
            .psShowCommandMenu: "Generador Show-Command de PowerShell…",
            .runPesterMenu: "Ejecutar pruebas unitarias Pester…",
            .psQuickHelpMenu: "Ayuda rápida de cmdlets PowerShell…",
            .gitWorkbenchMenu: "Banco de trabajo Git",
            .gitCompareWithHead: "Comparar archivo activo con Git HEAD",
            .gitStageActiveFile: "Preparar archivo activo (git add)",
            .gitRevertActiveFile: "Revertir archivo activo a HEAD…",
            .gitRefreshStatus: "Actualizar estado de Git",
            .commandPalette: "Paleta de comandos",
            .compareDiff: "Comparar documentos (Diff)",
            .clippingsAndSnippetsMenu: "Recortes y fragmentos…",
            .toggleLiveTailMenu: "Alternar seguimiento de registro en vivo (Tail)",
            .reloadFromDisk: "Recargar desde el disco",
            .keepMyEdits: "Conservar mis cambios",
            .externalDiskModifiedFormat: "«%@» fue modificado en el disco fuera de GravityEdit mientras tiene cambios sin guardar.",
            .psDiagnosticsMenu: "Diagnóstico PSScriptAnalyzer…",
            .quickFixAll: "Corregir todo",
            .switchToScratchpadMenu: "Ir al bloc de notas persistente",
            .copyGravityCliCommand: "Copiar comando de instalación CLI 'gravity'",
            .githubRepositoryMenu: "Repositorio GitHub de GravityEdit",
            .runnerDrawerTitle: "Salida de PowerShell y Worksheet",
            .streamAll: "Todo",
            .streamOut: "Estándar",
            .streamWarn: "Avisos",
            .streamErrors: "Errores",
            .executingScript: "Ejecutando script…",
            .runnerEmptyHint: "Pulse ⌘R para ejecutar el script activo, F8 para la selección/línea o ⌃Intro para evaluar como hoja de trabajo BBEdit.",
            .mountFolderEmptyHint: "Monte una carpeta de proyecto para explorar scripts y ejecutar búsquedas multiarchivo.",
            .emptyFolderNoFiles: "Esta carpeta no contiene archivos visibles.",
            .filterFunctionsPlaceholder: "Filtrar funciones y marcadores…",
            .showInSidebarOutline: "Mostrar en el esquema lateral",
            .manageAndCreateClippings: "Gestionar y crear recortes…",
            .cleanScriptDetail: "PSScriptAnalyzer no detectó advertencias ni delimitadores sin cerrar.",
            .docNameOptionalLabel: "Nombre del documento (opcional):",
            .charEncodingLabel: "Codificación de caracteres:",
            .lineEndingsLabel: "Saltos de línea:",
            .populateStarterTemplate: "Incluir plantilla inicial",
            .createFileFormat: "Crear %@",
            .diffSheetTitle: "Comparar documentos (Diff Myers)",
            .leftLabel: "Izquierda:",
            .rightLabel: "Derecha:",
            .swap: "Intercambiar",
            .diffIdenticalMessage: "Los documentos son idénticos byte a byte (saltos de línea normalizados).",
            .clippingsSheetTitle: "Biblioteca de recortes PowerShell y BBEdit",
            .browseLibrary: "Explorar biblioteca",
            .newCustomClipping: "Nuevo recorte personalizado",
            .clippingNameLabel: "Nombre del recorte:",
            .triggerPrefixLabel: "Prefijo disparador (p. ej. my-func):",
            .descriptionLabel: "Descripción:",
            .saveCustomClipping: "Guardar recorte personalizado",
            .searchClippingsPlaceholder: "Buscar recortes por nombre, prefijo o categoría…",
            .insertAtCursor: "Insertar en el cursor",
            .lintingPausedMessage: "El análisis en vivo de PSScriptAnalyzer está en pausa.",
            .enableLiveLinting: "Activar análisis en vivo",
            .commandPalettePlaceholder: "Escriba un comando o acción… (↑↓ elegir, Intro ejecutar, Esc cerrar)",
            .columnBlockSheetTitle: "Edición de bloque / columna rectangular",
            .columnBlockTip: "Consejo: Mantenga Opción (⌥) + arrastrar en el editor para selección rectangular en vivo",
            .rectCoordinatesSection: "Coordenadas rectangulares (base 1 inclusiva)",
            .operationSection: "Operación",
            .actionLabel: "Acción:",
            .currentSlicePreviewSection: "Vista previa del bloque rectangular",
            .copyRectangularBlock: "Copiar bloque rectangular",
            .applyBlockEdit: "Aplicar edición de bloque",
            .showCommandTitle: "Generador de parámetros Show-Command",
            .showCommandSubtitle: "Inspeccione atributos param() y construya comandos tipados",
            .showCommandEmptyTitle: "No se encontraron bloques param(...) ni funciones en el documento activo.",
            .showCommandEmptyHint: "Añada un bloque `param(...)` o `function Verb-Noun { param(...) }` para editar parámetros de forma interactiva.",
            .synthesizedCommand: "Comando generado",
            .insertIntoScript: "Insertar en el script",
            .runNow: "Ejecutar ahora",
            .mandatoryBadge: "Obligatorio",
            .quickHelpTitle: "Referencia rápida de PowerShell (F1)",
            .queryLivePwsh: "Consultar pwsh local",
            .searchCmdletPlaceholder: "Buscar cmdlet o alias…",
            .synopsisHeader: "SINOPSIS",
            .syntaxHeader: "SINTAXIS",
            .parametersHeader: "PARÁMETROS",
            .examplesHeader: "EJEMPLOS",
            .pesterRunnerTitle: "Ejecutor de pruebas unitarias Pester",
            .pesterRunnerSubtitle: "Descubra y ejecute bloques Describe / Context / It",
            .runningEllipsis: "Ejecutando…",
            .rerunTests: "Repetir pruebas",
            .sftpSheetTitle: "Abrir desde servidor SFTP / SSH",
            .sftpSheetSubtitle: "Usa el agente SSH del sistema, ~/.ssh/config y claves — guardado directo con ⌘S",
            .savedBookmarks: "Marcadores guardados",
            .sftpNoBookmarksHint: "Aún no hay servidores guardados. Introduzca servidor y usuario y pulse +.",
            .hostLabel: "Servidor:",
            .portLabel: "Puerto:",
            .userLabel: "Usuario:",
            .bookmarkLabel: "Marcador:",
            .sshKeyLabel: "Clave SSH:",
            .passwordLabel: "Contraseña:",
            .connectingEllipsis: "Conectando…",
            .browseAction: "Explorar",
            .sftpEmptyBrowseHint: "Introduzca servidor y usuario y pulse Explorar para listar archivos remotos.",
            .openDirectoryAction: "Abrir dir.",
            .editAction: "Editar",
            .filterRowsPlaceholder: "Filtrar filas…",
            .addRowAction: "Añadir fila",
            .codeViewAction: "Vista de código",
            .tabGeneral: "General",
            .tabEditor: "Editor",
            .tabAppearance: "Apariencia",
            .tabUpdates: "Actualizaciones",
            .toggleLiveScriptAnalyzer: "Activar análisis PowerShell en vivo con PSScriptAnalyzer",
            .toggleRestoreSession: "Restaurar pestañas abiertas, vista dividida y carpeta al iniciar",
            .toggleAutoReloadClean: "Recargar automáticamente archivos sin cambios modificados externamente",
            .cliHelperSection: "Herramienta de línea de comandos (`gravity`)",
            .copySymlinkCommand: "Copiar comando de enlace",
            .aboutSection: "Acerca de GravityEdit para macOS",
            .versionLabel: "Versión",
            .bundleIdentifierLabel: "Identificador del paquete",
            .fontSizeFormat: "Tamaño de fuente (%.1f pt)",
            .tabWidthLabel: "Ancho de tabulación (espacios):",
            .spaces2: "2 espacios",
            .spaces4Standard: "4 espacios (estándar PowerShell)",
            .spaces8: "8 espacios",
            .workspaceThemeLabel: "Tema del espacio de trabajo:",
            .liquidGlassHigCaption: "Siguiendo las directrices de interfaz humana de Apple, la translucidez Liquid Glass se aplica a la barra lateral, barra de herramientas, pestañas y paneles flotantes, manteniendo el lienzo de código nítido y de alto contraste.",
            .autoCheckUpdates: "Buscar actualizaciones automáticamente",
            .autoDownloadUpdates: "Descargar actualizaciones automáticamente en segundo plano",
            .feedAndVerificationSection: "Canal y verificación criptográfica",
            .settings: "Ajustes…",
            .checkForUpdates: "Buscar actualizaciones…",
            .updateAvailable: "Actualización disponible",
            .upToDate: "GravityEdit está actualizado",
            .installAndRelaunch: "Instalar y reiniciar",
            .softwareUpdateTitle: "Actualización de software de GravityEdit",
            .checkingUpdatesMessage: "Buscando actualizaciones de macOS en petrosvassiliou/GravityEdit…",
            .updateErrorTitle: "Error al buscar actualizaciones",
            .viewGitHubReleases: "Ver versiones en GitHub",
            .checkAgain: "Comprobar de nuevo",
            .saveChangesPromptFormat: "¿Desea guardar los cambios realizados en «%@»?",
            .saveChangesInformative: "Sus cambios se perderán si no los guarda.",
            .dontSave: "No guardar",
            .unsavedDocsQuitFormat: "Tiene %d documento(s) sin guardar.",
            .saveAllAndQuit: "Guardar todo y salir",
            .quitWithoutSaving: "Salir sin guardar",
            .revertGitPromptFormat: "¿Revertir «%@» a Git HEAD / último estado guardado?",
            .revertGitInformative: "Se descartarán todos los cambios no confirmados o sin guardar en este archivo.",
            .revertChanges: "Revertir cambios",
            .newFromTemplateMenu: "Nuevo desde plantilla…",
            .moveLineUp: "Mover línea hacia arriba",
            .moveLineDown: "Mover línea hacia abajo",
            .joinLines: "Unir líneas",
            .lineOperationsMenu: "Operaciones de línea",
            .blankOperationsMenu: "Operaciones de espacios en blanco",
            .removeEmptyLinesStrict: "Eliminar líneas vacías",
            .trimLeadingWhitespace: "Recortar espacios iniciales",
            .trimLeadingAndTrailing: "Recortar espacios iniciales y finales",
            .eolToSpace: "Fin de línea a espacio",
            .removeUnnecessaryBlankAndEol: "Eliminar espacios y saltos innecesarios",
            .sortNaturalAscending: "Ordenar líneas naturalmente (A → Z, 1 → 10)",
            .sortNaturalDescending: "Ordenar líneas naturalmente (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Marcadores",
            .bookmarkMatchingLines: "Marcar líneas coincidentes",
            .copyBookmarkedLines: "Copiar líneas marcadas",
            .cutBookmarkedLines: "Cortar líneas marcadas",
            .deleteBookmarkedLines: "Eliminar líneas marcadas",
            .keepOnlyBookmarkedLines: "Eliminar líneas no marcadas",
            .invertBookmarks: "Invertir marcadores",
            .powerShellToolsMenu: "Herramientas PowerShell",
            .toggleWordWrapToolbar: "Ajuste de línea",
            .toggleShowSymbolsToolbar: "Mostrar espacios y saltos",
            .inlineFindBarMenu: "Barra rápida de buscar y reemplazar",
            .advancedFindSheetMenu: "Búsqueda avanzada, multiarchivo y Regex…",
            .styleTokensMenu: "Resaltar todas las apariciones",
            .markStyleFormat: "Marcar con estilo %d",
            .clearStyleFormat: "Borrar estilo %d",
            .clearAllStyles: "Borrar todos los estilos",
            .tabOpenTabsSearch: "Pestañas abiertas",
            .searchOpenTabsBtn: "Buscar en pestañas abiertas",
            .replaceOpenTabsBtn: "Reemplazar en pestañas abiertas",
            .matchesAcrossOpenTabsFormat: "%d coincidencias en %d pestañas abiertas",
            .menuMacro: "Macro",
            .startRecordingMacro: "Iniciar grabación",
            .stopRecordingMacro: "Detener grabación",
            .playRecordedMacro: "Reproducir",
            .runMacroMultipleTimes: "Ejecutar macro varias veces…",
            .saveCurrentMacroMenu: "Guardar macro grabada…",
            .macroSheetTitle: "Grabadora y ejecución de macros",
            .macroRepeatCountLabel: "Repeticiones:",
            .macroRunUntilEof: "Ejecutar hasta el final del archivo",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Mapa del documento",
            .readOnlyMode: "Solo lectura",
            .readOnlyLockedToast: "El documento es de solo lectura — desbloquéelo para editar",
            .pinTab: "Fijar pestaña",
            .unpinTab: "Desfijar pestaña",
            .closeOtherTabs: "Cerrar las demás pestañas",
            .tabColorMenu: "Color de pestaña",
            .tabColorNone: "Sin color",
            .converterHashHexMenu: "Convertidor, Hash e Inspector Hex…",
            .converterSheetTitle: "Convertidor, Hash e Inspector Hex",
            .hashesAndConvertersTab: "Hashes y convertidores",
            .hexInspectorTab: "Inspector Hex / Bytes",
            .insertHashIntoDoc: "Insertar en el documento"
        ],

        // MARK: - 4. Italiano (IT)
        "it": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "Predefinita di sistema (macOS)",
            .interfaceLanguage: "Lingua dell’interfaccia",
            .openDocuments: "Documenti aperti",
            .diskBrowser: "Esplora disco",
            .functionNavigator: "Navigatore funzioni",
            .noFunctionsFound: "Nessuna funzione o segnalibro trovato",
            .clippings: "Frammenti",
            .diagnostics: "Diagnostica script",
            .scratchpad: "Blocco note",
            .newDocument: "Nuovo documento",
            .openFile: "Apri file…",
            .mountFolder: "Monta cartella progetto…",
            .chooseAnotherFolder: "Scegli un’altra cartella…",
            .save: "Salva",
            .saveAs: "Salva col nome…",
            .close: "Chiudi",
            .done: "Fine",
            .cancel: "Annulla",
            .apply: "Applica",
            .delete: "Elimina",
            .copy: "Copia",
            .go: "Vai",
            .clear: "Cancella",
            .refresh: "Aggiorna",
            .quickNewPowerShell: "Nuovo script PowerShell rapido",
            .openRemoteSftpMenu: "Apri remoto da SFTP / SSH…",
            .openRecent: "Apri recenti",
            .noRecentDocuments: "Nessun documento recente",
            .clearRecentMenu: "Cancella menu recenti",
            .closeActiveTab: "Chiudi scheda attiva",
            .closeDocument: "Chiudi documento",
            .renameTab: "Rinomina scheda…",
            .openInSecondarySplit: "Apri nel riquadro diviso secondario",
            .quickActions: "Azioni rapide",
            .duplicateLine: "Duplica riga",
            .deleteLine: "Elimina riga",
            .selectCurrentLine: "Seleziona riga corrente",
            .toggleLineComment: "Attiva/disattiva commento riga",
            .indentSelection: "Aumenta rientro",
            .outdentSelection: "Riduci rientro",
            .columnBlockEditMenu: "Modifica blocco / colonna rettangolare…",
            .menuSearch: "Cerca",
            .findReplace: "Trova e sostituisci",
            .findReplaceSheetTitle: "Trova e sostituisci PCRE avanzato",
            .multiFileSearchMenu: "Ricerca multi-file nella cartella…",
            .regexPlaygroundMenu: "Laboratorio espressioni regolari…",
            .tabDocumentSearch: "Documento attivo",
            .tabMultiFileSearch: "Ricerca multi-file",
            .tabRegexPlayground: "Laboratorio Regex",
            .findLabel: "Trova:",
            .replaceLabel: "Sostituisci:",
            .findPlaceholder: "Espressione regolare o testo letterale…",
            .replacePlaceholder: "Sostituzione ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Maiuscole/minuscole",
            .optEntireWords: "Parole intere",
            .optMultiLine: "Multiriga (^$)",
            .optDotMatchesAll: "Il punto include a capo",
            .optWrapAround: "Ricerca circolare",
            .optSelectionOnly: "Solo nella selezione",
            .findNext: "Trova successivo",
            .findPrevious: "Trova precedente",
            .replaceOne: "Sostituisci",
            .replaceAll: "Sostituisci tutto",
            .extractMatchesToNewDoc: "Estrai corrispondenze in nuovo documento",
            .folderLabel: "Cartella:",
            .noFolderMounted: "Nessuna cartella progetto montata",
            .searchFiles: "Cerca nei file",
            .previewReplace: "Anteprima sostituzione…",
            .applySelectedCount: "Applica selezionati (%d)",
            .replaceAllNow: "Sostituisci tutto ora",
            .sampleInputText: "Testo di esempio",
            .liveReplacementOutput: "Anteprima sostituzione (%d corrispondenze • %lld µs)",
            .matchesInDocumentFormat: "%d corrispondenze nel documento attivo",
            .matchesAcrossFilesFormat: "%d corrispondenze in %d file",
            .playgroundMatchesFormat: "%d corrispondenze di prova (%lld µs)",
            .goToLine: "Vai alla riga",
            .jumpToFunctionOutline: "Vai a funzione / struttura",
            .toggleBookmark: "Attiva/disattiva segnalibro riga",
            .nextBookmark: "Segnalibro successivo",
            .previousBookmark: "Segnalibro precedente",
            .clearBookmarks: "Cancella segnalibri nel documento",
            .menuText: "Testo",
            .textFactory: "Fabbrica di testo",
            .openTextFactoryMenu: "Apri pipeline BBEdit Text Factory…",
            .textFactoryPipelineTitle: "Pipeline BBEdit Text Factory",
            .presets: "Predefiniti",
            .builtInAndSavedPresets: "Predefiniti integrati e salvati",
            .savePipelineAsPreset: "Salva pipeline corrente come predefinito…",
            .deleteCustomPreset: "Elimina predefinito personalizzato",
            .presetNameLabel: "Nome predefinito:",
            .savePreset: "Salva predefinito",
            .scopeLabel: "Ambito:",
            .scopeSelection: "Solo selezione",
            .scopeActiveDocument: "Documento attivo",
            .scopeAllOpenDocuments: "Tutti i documenti aperti",
            .scopeMountedFolder: "Cartella montata (batch)",
            .addOperation: "Aggiungi operazione",
            .runPipeline: "Esegui pipeline",
            .textFactoryEmptyHint: "Aggiungi una o più operazioni Text Factory per creare una pipeline riutilizzabile.",
            .moveStepUp: "Sposta passo su",
            .moveStepDown: "Sposta passo giù",
            .changeCase: "Cambia maiuscole/minuscole",
            .sortLines: "Ordina righe",
            .sortAscending: "Ordine crescente (A → Z)",
            .sortDescending: "Ordine decrescente (Z → A)",
            .sortNumerically: "Ordine numerico",
            .reverseLineOrder: "Inverti ordine righe",
            .processDuplicateLines: "Elabora righe duplicate",
            .prefixSuffixLines: "Prefisso e suffisso righe",
            .quoteSingleLines: "Racchiudi righe tra apici singoli ('…')",
            .bulletLines: "Elenco puntato righe (- …)",
            .customPrefixSuffixMenu: "Prefisso / suffisso personalizzato in Text Factory…",
            .processLinesContaining: "Elabora righe contenenti…",
            .removeBlankLines: "Rimuovi righe vuote o bianche",
            .configurePatternMenu: "Configura modello in Text Factory…",
            .stripTrailingWhitespace: "Rimuovi spazi finali",
            .zapGremlinsMenu: "Rimuovi Gremlins (byte nulli e di controllo)",
            .tabsAndIndentation: "Tabulazioni e rientro",
            .detabMenu: "Detab (Tab → Spazi)",
            .entabMenu: "Entab (Spazi → Tab)",
            .wrapAndLineNumbers: "A capo e numeri di riga",
            .hardWrap80Menu: "A capo fisso alla colonna 80",
            .unwrapParagraphsMenu: "Unisci interruzioni di paragrafo",
            .addZeroPaddedLineNumbers: "Aggiungi numeri di riga con zeri",
            .removeLineNumbersMenu: "Rimuovi numeri di riga esistenti",
            .quotesAndCanonize: "Virgolette e sostituzione tabella",
            .straightenQuotesMenu: "Raddrizza virgolette tipografiche (“ ” → \")",
            .educateQuotesMenu: "Converti in virgolette tipografiche (\" → “ ”)",
            .canonizePowerShellAliases: "Espandi alias abbreviati PowerShell",
            .convertLineEndings: "Converti fine riga",
            .encodeDecodeMenu: "Codifica / Decodifica",
            .base64Encode: "Codifica Base64",
            .base64Decode: "Decodifica Base64",
            .urlEncode: "Codifica URL (%)",
            .urlDecode: "Decodifica URL (%)",
            .formatPrettifyDocument: "Formatta / abbellisci documento",
            .softWrap: "A capo automatico",
            .showInvisibles: "Mostra invisibili",
            .lineNumbers: "Numeri di riga",
            .pageGuide: "Guide pagina (80 / 120)",
            .highlightCurrentLine: "Evidenzia riga corrente del cursore",
            .splitSingle: "Vista singola",
            .splitVertical: "Divisione verticale",
            .splitHorizontal: "Divisione orizzontale",
            .foldAllRegions: "Comprimi tutte le regioni",
            .unfoldAllRegions: "Espandi tutte le regioni",
            .toggleDataGrid: "Attiva/disattiva griglia dati CSV / JSON",
            .openDataGridBtn: "Apri griglia dati (⌃⇧G)",
            .switchToCodeBtn: "Passa al codice (⌃⇧G)",
            .toggleLivePreview: "Attiva/disattiva anteprima Markdown / HTML",
            .livePreviewBtn: "Anteprima live (⌃⌘P)",
            .hidePreviewBtn: "Nascondi anteprima (⌃⌘P)",
            .syntaxAndFileType: "Sintassi e tipo di file",
            .zoomIn: "Ingrandisci",
            .zoomOut: "Riduci",
            .actualSize100: "Dimensione reale (100%)",
            .cursorLnColFormat: "Rg %d, Col %d",
            .selectionStatsFormat: "Sel.: %d car. (%d rg)",
            .documentStatsFormat: "%d righe • %d parole • %d caratteri",
            .fastViewport: "Vista rapida",
            .liveTailActive: "Live Tail",
            .liveTailIdle: "Tail",
            .outputPill: "Output",
            .linterOff: "Linter disatt.",
            .cleanScript: "0 problemi",
            .issuesCountFormat: "%d problemi",
            .updateBadge: "Aggiorna",
            .menuTools: "Strumenti",
            .runPowerShellScript: "Esegui PowerShell / script attivo",
            .stopRunningScript: "Interrompi script in esecuzione",
            .runSelectionOrLine: "Esegui selezione o riga corrente",
            .evaluateWorksheetInline: "Valuta in linea (BBEdit Worksheet)",
            .showOutputDrawer: "Mostra pannello output PowerShell",
            .hideOutputDrawer: "Nascondi pannello output PowerShell",
            .psShowCommandMenu: "Generatore Show-Command PowerShell…",
            .runPesterMenu: "Esegui unit test Pester…",
            .psQuickHelpMenu: "Guida rapida cmdlet PowerShell…",
            .gitWorkbenchMenu: "Strumenti Git",
            .gitCompareWithHead: "Confronta file attivo con Git HEAD",
            .gitStageActiveFile: "Aggiungi file attivo allo stage (git add)",
            .gitRevertActiveFile: "Ripristina file attivo a HEAD…",
            .gitRefreshStatus: "Aggiorna stato Git",
            .commandPalette: "Tavolozza comandi",
            .compareDiff: "Confronta documenti (Diff)",
            .clippingsAndSnippetsMenu: "Frammenti e snippet…",
            .toggleLiveTailMenu: "Attiva/disattiva Live Log Tail sul file attivo",
            .reloadFromDisk: "Ricarica dal disco",
            .keepMyEdits: "Mantieni le mie modifiche",
            .externalDiskModifiedFormat: "«%@» è stato modificato sul disco fuori da GravityEdit mentre hai modifiche non salvate.",
            .psDiagnosticsMenu: "Diagnostica PSScriptAnalyzer…",
            .quickFixAll: "Correggi tutto",
            .switchToScratchpadMenu: "Passa al blocco note permanente",
            .copyGravityCliCommand: "Copia comando installazione CLI 'gravity'",
            .githubRepositoryMenu: "Repository GitHub di GravityEdit",
            .runnerDrawerTitle: "Output PowerShell e Worksheet",
            .streamAll: "Tutto",
            .streamOut: "Output",
            .streamWarn: "Avvisi",
            .streamErrors: "Errori",
            .executingScript: "Esecuzione script in corso…",
            .runnerEmptyHint: "Premi ⌘R per eseguire lo script attivo, F8 per la selezione/riga o ⌃Invio per valutare in modalità BBEdit Worksheet.",
            .mountFolderEmptyHint: "Monta una cartella progetto per esplorare gli script ed eseguire ricerche multi-file.",
            .emptyFolderNoFiles: "Questa cartella non contiene file visibili.",
            .filterFunctionsPlaceholder: "Filtra funzioni e segnalibri…",
            .showInSidebarOutline: "Mostra nella struttura laterale",
            .manageAndCreateClippings: "Gestisci e crea frammenti…",
            .cleanScriptDetail: "PSScriptAnalyzer non ha rilevato avvisi o parentesi non bilanciate.",
            .docNameOptionalLabel: "Nome documento (opzionale):",
            .charEncodingLabel: "Codifica caratteri:",
            .lineEndingsLabel: "Fine riga:",
            .populateStarterTemplate: "Inserisci modello iniziale",
            .createFileFormat: "Crea %@",
            .diffSheetTitle: "Confronta documenti (Myers Diff)",
            .leftLabel: "Sinistra:",
            .rightLabel: "Destra:",
            .swap: "Scambia",
            .diffIdenticalMessage: "I documenti sono identici byte per byte (fine riga normalizzati).",
            .clippingsSheetTitle: "Libreria frammenti PowerShell e BBEdit",
            .browseLibrary: "Sfoglia libreria",
            .newCustomClipping: "Nuovo frammento personalizzato",
            .clippingNameLabel: "Nome frammento:",
            .triggerPrefixLabel: "Prefisso rapido (es. my-func):",
            .descriptionLabel: "Descrizione:",
            .saveCustomClipping: "Salva frammento personalizzato",
            .searchClippingsPlaceholder: "Cerca frammenti per nome, prefisso o categoria…",
            .insertAtCursor: "Inserisci al cursore",
            .lintingPausedMessage: "L’analisi live di PSScriptAnalyzer è in pausa.",
            .enableLiveLinting: "Attiva analisi live",
            .commandPalettePlaceholder: "Digita un comando o un’azione… (↑↓ scegli, Invio esegui, Esc chiudi)",
            .columnBlockSheetTitle: "Modifica blocco / colonna rettangolare",
            .columnBlockTip: "Suggerimento: tieni premuto Opzione (⌥) + trascina nell’editor per la selezione rettangolare",
            .rectCoordinatesSection: "Coordinate rettangolari (base 1 inclusiva)",
            .operationSection: "Operazione",
            .actionLabel: "Azione:",
            .currentSlicePreviewSection: "Anteprima selezione rettangolare",
            .copyRectangularBlock: "Copia blocco rettangolare",
            .applyBlockEdit: "Applica modifica blocco",
            .showCommandTitle: "Generatore parametri Show-Command",
            .showCommandSubtitle: "Ispeziona gli attributi param() e genera una riga di comando tipizzata",
            .showCommandEmptyTitle: "Nessun blocco param(...) o funzione trovato nel documento attivo.",
            .showCommandEmptyHint: "Aggiungi un blocco `param(...)` o `function Verb-Noun { param(...) }` per compilare i parametri.",
            .synthesizedCommand: "Comando generato",
            .insertIntoScript: "Inserisci nello script",
            .runNow: "Esegui ora",
            .mandatoryBadge: "Obbligatorio",
            .quickHelpTitle: "Guida rapida PowerShell (F1)",
            .queryLivePwsh: "Interroga pwsh locale",
            .searchCmdletPlaceholder: "Cerca cmdlet o alias…",
            .synopsisHeader: "SINOSSI",
            .syntaxHeader: "SINTASSI",
            .parametersHeader: "PARAMETRI",
            .examplesHeader: "ESEMPI",
            .pesterRunnerTitle: "Esecutore unit test Pester",
            .pesterRunnerSubtitle: "Rileva ed esegui blocchi Describe / Context / It",
            .runningEllipsis: "Esecuzione…",
            .rerunTests: "Riesegui test",
            .sftpSheetTitle: "Apri da server SFTP / SSH",
            .sftpSheetSubtitle: "Usa SSH Agent di sistema, ~/.ssh/config e chiavi — salvataggio diretto con ⌘S",
            .savedBookmarks: "Segnalibri salvati",
            .sftpNoBookmarksHint: "Nessun server salvato. Inserisci host e utente e fai clic su +.",
            .hostLabel: "Host:",
            .portLabel: "Porta:",
            .userLabel: "Utente:",
            .bookmarkLabel: "Segnalibro:",
            .sshKeyLabel: "Chiave SSH:",
            .passwordLabel: "Password:",
            .connectingEllipsis: "Connessione…",
            .browseAction: "Sfoglia",
            .sftpEmptyBrowseHint: "Inserisci host e utente e fai clic su Sfoglia per esplorare i file remoti.",
            .openDirectoryAction: "Apri cartella",
            .editAction: "Modifica",
            .filterRowsPlaceholder: "Filtra righe…",
            .addRowAction: "Aggiungi riga",
            .codeViewAction: "Vista codice",
            .tabGeneral: "Generali",
            .tabEditor: "Editor",
            .tabAppearance: "Aspetto",
            .tabUpdates: "Aggiornamenti",
            .toggleLiveScriptAnalyzer: "Attiva analisi PowerShell live con PSScriptAnalyzer",
            .toggleRestoreSession: "Ripristina schede aperte, vista divisa e cartella all’avvio",
            .toggleAutoReloadClean: "Ricarica automaticamente i file non modificati cambiati sul disco",
            .cliHelperSection: "Strumento da riga di comando (`gravity`)",
            .copySymlinkCommand: "Copia comando symlink",
            .aboutSection: "Informazioni su GravityEdit per macOS",
            .versionLabel: "Versione",
            .bundleIdentifierLabel: "Identificatore bundle",
            .fontSizeFormat: "Dimensione carattere (%.1f pt)",
            .tabWidthLabel: "Larghezza tabulazione (spazi):",
            .spaces2: "2 spazi",
            .spaces4Standard: "4 spazi (standard PowerShell)",
            .spaces8: "8 spazi",
            .workspaceThemeLabel: "Tema area di lavoro:",
            .liquidGlassHigCaption: "Secondo le Apple Human Interface Guidelines, la traslucenza Liquid Glass è applicata a barra laterale, barra strumenti, schede e pannelli mobili, mantenendo l’area codice nitida e ad alto contrasto.",
            .autoCheckUpdates: "Controlla automaticamente gli aggiornamenti",
            .autoDownloadUpdates: "Scarica automaticamente gli aggiornamenti in background",
            .feedAndVerificationSection: "Feed e verifica crittografica",
            .settings: "Impostazioni…",
            .checkForUpdates: "Controlla aggiornamenti…",
            .updateAvailable: "Aggiornamento disponibile",
            .upToDate: "GravityEdit è aggiornato",
            .installAndRelaunch: "Installa e riavvia",
            .softwareUpdateTitle: "Aggiornamento software GravityEdit",
            .checkingUpdatesMessage: "Controllo aggiornamenti macOS su petrosvassiliou/GravityEdit…",
            .updateErrorTitle: "Errore durante il controllo degli aggiornamenti",
            .viewGitHubReleases: "Vedi rilasci su GitHub",
            .checkAgain: "Ricontrolla",
            .saveChangesPromptFormat: "Vuoi salvare le modifiche apportate a «%@»?",
            .saveChangesInformative: "Le modifiche andranno perse se non le salvi.",
            .dontSave: "Non salvare",
            .unsavedDocsQuitFormat: "Hai %d documenti non salvati.",
            .saveAllAndQuit: "Salva tutto ed esci",
            .quitWithoutSaving: "Esci senza salvare",
            .revertGitPromptFormat: "Ripristinare «%@» a Git HEAD / ultimo salvataggio?",
            .revertGitInformative: "Tutte le modifiche non salvate in questo file verranno annullate.",
            .revertChanges: "Ripristina modifiche",
            .newFromTemplateMenu: "Nuovo da modello…",
            .moveLineUp: "Sposta riga in alto",
            .moveLineDown: "Sposta riga in basso",
            .joinLines: "Unisci righe",
            .lineOperationsMenu: "Operazioni sulle righe",
            .blankOperationsMenu: "Operazioni sugli spazi bianchi",
            .removeEmptyLinesStrict: "Rimuovi righe vuote",
            .trimLeadingWhitespace: "Rimuovi spazi iniziali",
            .trimLeadingAndTrailing: "Rimuovi spazi iniziali e finali",
            .eolToSpace: "Fine riga in spazio",
            .removeUnnecessaryBlankAndEol: "Rimuovi spazi e a capo superflui",
            .sortNaturalAscending: "Ordina righe naturalmente (A → Z, 1 → 10)",
            .sortNaturalDescending: "Ordina righe naturalmente (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Segnalibri",
            .bookmarkMatchingLines: "Aggiungi segnalibro alle righe corrispondenti",
            .copyBookmarkedLines: "Copia righe con segnalibro",
            .cutBookmarkedLines: "Taglia righe con segnalibro",
            .deleteBookmarkedLines: "Elimina righe con segnalibro",
            .keepOnlyBookmarkedLines: "Rimuovi righe senza segnalibro",
            .invertBookmarks: "Inverti segnalibri",
            .powerShellToolsMenu: "Strumenti PowerShell",
            .toggleWordWrapToolbar: "A capo automatico",
            .toggleShowSymbolsToolbar: "Mostra spazi e fine riga",
            .inlineFindBarMenu: "Barra rapida trova e sostituisci",
            .advancedFindSheetMenu: "Ricerca avanzata, multi-file e Regex…",
            .styleTokensMenu: "Evidenzia tutte le occorrenze",
            .markStyleFormat: "Evidenzia con stile %d",
            .clearStyleFormat: "Cancella stile %d",
            .clearAllStyles: "Cancella tutti gli stili",
            .tabOpenTabsSearch: "Schede aperte",
            .searchOpenTabsBtn: "Cerca nelle schede aperte",
            .replaceOpenTabsBtn: "Sostituisci nelle schede aperte",
            .matchesAcrossOpenTabsFormat: "%d corrispondenze in %d schede aperte",
            .menuMacro: "Macro",
            .startRecordingMacro: "Avvia registrazione",
            .stopRecordingMacro: "Interrompi registrazione",
            .playRecordedMacro: "Riproduci",
            .runMacroMultipleTimes: "Esegui macro più volte…",
            .saveCurrentMacroMenu: "Salva macro registrata…",
            .macroSheetTitle: "Registratore ed esecuzione macro",
            .macroRepeatCountLabel: "Ripetizioni:",
            .macroRunUntilEof: "Esegui fino a fine file",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Mappa del documento",
            .readOnlyMode: "Sola lettura",
            .readOnlyLockedToast: "Il documento è in sola lettura — sblocca per modificare",
            .pinTab: "Fissa scheda",
            .unpinTab: "Sblocca scheda fissata",
            .closeOtherTabs: "Chiudi le altre schede",
            .tabColorMenu: "Colore scheda",
            .tabColorNone: "Nessun colore",
            .converterHashHexMenu: "Convertitore, Hash e Ispettore Hex…",
            .converterSheetTitle: "Convertitore, Hash e Ispettore Hex",
            .hashesAndConvertersTab: "Hash e convertitori",
            .hexInspectorTab: "Ispettore Hex / Byte",
            .insertHashIntoDoc: "Inserisci nel documento"
        ],

        // MARK: - 5. Français (FR)
        "fr": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "Par défaut du système (macOS)",
            .interfaceLanguage: "Langue de l’interface",
            .openDocuments: "Documents ouverts",
            .diskBrowser: "Explorateur de disque",
            .functionNavigator: "Navigateur de fonctions",
            .noFunctionsFound: "Aucune fonction ou repère trouvé",
            .clippings: "Extraits",
            .diagnostics: "Diagnostic du script",
            .scratchpad: "Bloc-notes",
            .newDocument: "Nouveau document",
            .openFile: "Ouvrir un fichier…",
            .mountFolder: "Monter un dossier projet…",
            .chooseAnotherFolder: "Choisir un autre dossier…",
            .save: "Enregistrer",
            .saveAs: "Enregistrer sous…",
            .close: "Fermer",
            .done: "Terminé",
            .cancel: "Annuler",
            .apply: "Appliquer",
            .delete: "Supprimer",
            .copy: "Copier",
            .go: "Aller",
            .clear: "Effacer",
            .refresh: "Actualiser",
            .quickNewPowerShell: "Nouveau script PowerShell rapide",
            .openRemoteSftpMenu: "Ouvrir à distance via SFTP / SSH…",
            .openRecent: "Ouvrir l’élément récent",
            .noRecentDocuments: "Aucun document récent",
            .clearRecentMenu: "Effacer le menu",
            .closeActiveTab: "Fermer l’onglet actif",
            .closeDocument: "Fermer le document",
            .renameTab: "Renommer l’onglet…",
            .openInSecondarySplit: "Ouvrir dans le volet scindé secondaire",
            .quickActions: "Actions rapides",
            .duplicateLine: "Dupliquer la ligne",
            .deleteLine: "Supprimer la ligne",
            .selectCurrentLine: "Sélectionner la ligne actuelle",
            .toggleLineComment: "Basculer le commentaire de ligne",
            .indentSelection: "Indenter la sélection",
            .outdentSelection: "Désindenter la sélection",
            .columnBlockEditMenu: "Édition de bloc / colonne rectangulaire…",
            .menuSearch: "Recherche",
            .findReplace: "Rechercher et remplacer",
            .findReplaceSheetTitle: "Rechercher et remplacer PCRE avancé",
            .multiFileSearchMenu: "Recherche multifichier dans le dossier…",
            .regexPlaygroundMenu: "Atelier d’expressions régulières…",
            .tabDocumentSearch: "Document actif",
            .tabMultiFileSearch: "Recherche multifichier",
            .tabRegexPlayground: "Atelier Regex",
            .findLabel: "Rechercher :",
            .replaceLabel: "Remplacer :",
            .findPlaceholder: "Expression régulière ou texte littéral…",
            .replacePlaceholder: "Remplacement ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Sensible à la casse",
            .optEntireWords: "Mots entiers",
            .optMultiLine: "Multiligne (^$)",
            .optDotMatchesAll: "Le point inclut les sauts",
            .optWrapAround: "Recherche circulaire",
            .optSelectionOnly: "Sélection uniquement",
            .findNext: "Rechercher le suivant",
            .findPrevious: "Rechercher le précédent",
            .replaceOne: "Remplacer",
            .replaceAll: "Tout remplacer",
            .extractMatchesToNewDoc: "Extraire les occurrences dans un document",
            .folderLabel: "Dossier :",
            .noFolderMounted: "Aucun dossier projet monté",
            .searchFiles: "Rechercher dans les fichiers",
            .previewReplace: "Aperçu du remplacement…",
            .applySelectedCount: "Appliquer la sélection (%d)",
            .replaceAllNow: "Tout remplacer maintenant",
            .sampleInputText: "Texte d’exemple",
            .liveReplacementOutput: "Aperçu en direct (%d occurrences • %lld µs)",
            .matchesInDocumentFormat: "%d occurrences dans le document actif",
            .matchesAcrossFilesFormat: "%d occurrences dans %d fichiers",
            .playgroundMatchesFormat: "%d occurrences d’essai (%lld µs)",
            .goToLine: "Aller à la ligne",
            .jumpToFunctionOutline: "Aller à la fonction / au plan",
            .toggleBookmark: "Basculer le signet de ligne",
            .nextBookmark: "Signet suivant",
            .previousBookmark: "Signet précédent",
            .clearBookmarks: "Effacer les signets du document",
            .menuText: "Texte",
            .textFactory: "Usine à texte",
            .openTextFactoryMenu: "Ouvrir le pipeline BBEdit Text Factory…",
            .textFactoryPipelineTitle: "Pipeline BBEdit Text Factory",
            .presets: "Préréglages",
            .builtInAndSavedPresets: "Préréglages intégrés et enregistrés",
            .savePipelineAsPreset: "Enregistrer le pipeline comme préréglage…",
            .deleteCustomPreset: "Supprimer un préréglage personnalisé",
            .presetNameLabel: "Nom du préréglage :",
            .savePreset: "Enregistrer le préréglage",
            .scopeLabel: "Portée :",
            .scopeSelection: "Sélection uniquement",
            .scopeActiveDocument: "Document actif",
            .scopeAllOpenDocuments: "Tous les documents ouverts",
            .scopeMountedFolder: "Dossier monté (lot)",
            .addOperation: "Ajouter une opération",
            .runPipeline: "Exécuter le pipeline",
            .textFactoryEmptyHint: "Ajoutez une ou plusieurs opérations Text Factory pour créer un pipeline réutilisable.",
            .moveStepUp: "Monter l’étape",
            .moveStepDown: "Descendre l’étape",
            .changeCase: "Modifier la casse",
            .sortLines: "Trier les lignes",
            .sortAscending: "Tri croissant (A → Z)",
            .sortDescending: "Tri décroissant (Z → A)",
            .sortNumerically: "Tri numérique",
            .reverseLineOrder: "Inverser l’ordre des lignes",
            .processDuplicateLines: "Traiter les lignes en double",
            .prefixSuffixLines: "Préfixe et suffixe de lignes",
            .quoteSingleLines: "Entourer les lignes d’apostrophes ('…')",
            .bulletLines: "Ajouter des puces aux lignes (- …)",
            .customPrefixSuffixMenu: "Préfixe / suffixe personnalisé dans Text Factory…",
            .processLinesContaining: "Traiter les lignes contenant…",
            .removeBlankLines: "Supprimer les lignes vides",
            .configurePatternMenu: "Configurer le motif dans Text Factory…",
            .stripTrailingWhitespace: "Supprimer les espaces de fin de ligne",
            .zapGremlinsMenu: "Supprimer les Gremlins (octets nuls et de contrôle)",
            .tabsAndIndentation: "Tabulations et indentation",
            .detabMenu: "Detab (Tabulations → Espaces)",
            .entabMenu: "Entab (Espaces → Tabulations)",
            .wrapAndLineNumbers: "Retour à la ligne et numérotation",
            .hardWrap80Menu: "Césure fixe à la colonne 80",
            .unwrapParagraphsMenu: "Fusionner les sauts de paragraphe",
            .addZeroPaddedLineNumbers: "Ajouter des numéros de ligne",
            .removeLineNumbersMenu: "Supprimer les numéros de ligne existants",
            .quotesAndCanonize: "Guillemets et table de remplacement",
            .straightenQuotesMenu: "Redresser les guillemets typographiques (“ ” → \")",
            .educateQuotesMenu: "Convertir en guillemets typographiques (\" → “ ”)",
            .canonizePowerShellAliases: "Développer les alias abrégés PowerShell",
            .convertLineEndings: "Convertir les fins de ligne",
            .encodeDecodeMenu: "Encoder / Décoder",
            .base64Encode: "Encoder en Base64",
            .base64Decode: "Décoder le Base64",
            .urlEncode: "Encoder l’URL (%)",
            .urlDecode: "Décoder l’URL (%)",
            .formatPrettifyDocument: "Formater / embellir le document",
            .softWrap: "Retour à la ligne",
            .showInvisibles: "Afficher les invisibles",
            .lineNumbers: "Numéros de ligne",
            .pageGuide: "Guides de page (80 / 120)",
            .highlightCurrentLine: "Surligner la ligne actuelle du curseur",
            .splitSingle: "Volet unique",
            .splitVertical: "Scission verticale",
            .splitHorizontal: "Scission horizontale",
            .foldAllRegions: "Replier toutes les régions",
            .unfoldAllRegions: "Déplier toutes les régions",
            .toggleDataGrid: "Basculer la grille de données CSV / JSON",
            .openDataGridBtn: "Ouvrir la grille (⌃⇧G)",
            .switchToCodeBtn: "Vue code (⌃⇧G)",
            .toggleLivePreview: "Basculer l’aperçu Markdown / HTML",
            .livePreviewBtn: "Aperçu en direct (⌃⌘P)",
            .hidePreviewBtn: "Masquer l’aperçu (⌃⌘P)",
            .syntaxAndFileType: "Syntaxe et type de fichier",
            .zoomIn: "Agrandir",
            .zoomOut: "Réduire",
            .actualSize100: "Taille réelle (100 %)",
            .cursorLnColFormat: "Lig %d, Col %d",
            .selectionStatsFormat: "Sél. : %d car. (%d lig)",
            .documentStatsFormat: "%d lignes • %d mots • %d caractères",
            .fastViewport: "Vue rapide",
            .liveTailActive: "Live Tail",
            .liveTailIdle: "Tail",
            .outputPill: "Sortie",
            .linterOff: "Linter désact.",
            .cleanScript: "0 problème",
            .issuesCountFormat: "%d problèmes",
            .updateBadge: "Mise à jour",
            .menuTools: "Outils",
            .runPowerShellScript: "Exécuter PowerShell / le script actif",
            .stopRunningScript: "Arrêter le script en cours",
            .runSelectionOrLine: "Exécuter la sélection ou la ligne",
            .evaluateWorksheetInline: "Évaluer en ligne (BBEdit Worksheet)",
            .showOutputDrawer: "Afficher le panneau de sortie PowerShell",
            .hideOutputDrawer: "Masquer le panneau de sortie PowerShell",
            .psShowCommandMenu: "Générateur Show-Command PowerShell…",
            .runPesterMenu: "Exécuter les tests unitaires Pester…",
            .psQuickHelpMenu: "Aide rapide des cmdlets PowerShell…",
            .gitWorkbenchMenu: "Atelier Git",
            .gitCompareWithHead: "Comparer le fichier actif avec Git HEAD",
            .gitStageActiveFile: "Indexer le fichier actif (git add)",
            .gitRevertActiveFile: "Rétablir le fichier actif depuis HEAD…",
            .gitRefreshStatus: "Actualiser l’état Git",
            .commandPalette: "Palette de commandes",
            .compareDiff: "Comparer les documents (Diff)",
            .clippingsAndSnippetsMenu: "Extraits et modèles…",
            .toggleLiveTailMenu: "Basculer le suivi de journal en direct (Tail)",
            .reloadFromDisk: "Recharger depuis le disque",
            .keepMyEdits: "Conserver mes modifications",
            .externalDiskModifiedFormat: "« %@ » a été modifié sur le disque hors de GravityEdit alors que vous avez des modifications non enregistrées.",
            .psDiagnosticsMenu: "Diagnostic PSScriptAnalyzer…",
            .quickFixAll: "Tout corriger",
            .switchToScratchpadMenu: "Basculer vers le bloc-notes permanent",
            .copyGravityCliCommand: "Copier la commande d’installation CLI 'gravity'",
            .githubRepositoryMenu: "Dépôt GitHub GravityEdit",
            .runnerDrawerTitle: "Sortie PowerShell et Worksheet",
            .streamAll: "Tout",
            .streamOut: "Sortie",
            .streamWarn: "Avert.",
            .streamErrors: "Erreurs",
            .executingScript: "Exécution du script…",
            .runnerEmptyHint: "Appuyez sur ⌘R pour exécuter le script actif, F8 pour la sélection/ligne ou ⌃Entrée pour évaluer en mode BBEdit Worksheet.",
            .mountFolderEmptyHint: "Montez un dossier projet pour parcourir les scripts et lancer des recherches multifichiers.",
            .emptyFolderNoFiles: "Ce dossier ne contient aucun fichier visible.",
            .filterFunctionsPlaceholder: "Filtrer les fonctions et repères…",
            .showInSidebarOutline: "Afficher dans le plan latéral",
            .manageAndCreateClippings: "Gérer et créer des extraits…",
            .cleanScriptDetail: "PSScriptAnalyzer n’a détecté aucun avertissement ni délimiteur non équilibré.",
            .docNameOptionalLabel: "Nom du document (optionnel) :",
            .charEncodingLabel: "Encodage des caractères :",
            .lineEndingsLabel: "Fins de ligne :",
            .populateStarterTemplate: "Insérer le modèle de départ",
            .createFileFormat: "Créer %@",
            .diffSheetTitle: "Comparer les documents (Diff Myers)",
            .leftLabel: "Gauche :",
            .rightLabel: "Droite :",
            .swap: "Inverser",
            .diffIdenticalMessage: "Les documents sont identiques octet par octet (fins de ligne normalisées).",
            .clippingsSheetTitle: "Bibliothèque d’extraits PowerShell et BBEdit",
            .browseLibrary: "Parcourir la bibliothèque",
            .newCustomClipping: "Nouvel extrait personnalisé",
            .clippingNameLabel: "Nom de l’extrait :",
            .triggerPrefixLabel: "Préfixe déclencheur (ex. my-func) :",
            .descriptionLabel: "Description :",
            .saveCustomClipping: "Enregistrer l’extrait personnalisé",
            .searchClippingsPlaceholder: "Rechercher par nom, préfixe ou catégorie…",
            .insertAtCursor: "Insérer au curseur",
            .lintingPausedMessage: "L’analyse en direct PSScriptAnalyzer est actuellement suspendue.",
            .enableLiveLinting: "Activer l’analyse en direct",
            .commandPalettePlaceholder: "Saisissez une commande ou action… (↑↓ choisir, Entrée lancer, Échap fermer)",
            .columnBlockSheetTitle: "Édition de bloc / colonne rectangulaire",
            .columnBlockTip: "Astuce : maintenez Option (⌥) + glisser dans l’éditeur pour la sélection rectangulaire",
            .rectCoordinatesSection: "Coordonnées rectangulaires (base 1 incluse)",
            .operationSection: "Opération",
            .actionLabel: "Action :",
            .currentSlicePreviewSection: "Aperçu de la tranche rectangulaire",
            .copyRectangularBlock: "Copier le bloc rectangulaire",
            .applyBlockEdit: "Appliquer l’édition de bloc",
            .showCommandTitle: "Générateur de paramètres Show-Command",
            .showCommandSubtitle: "Inspectez les attributs param() et générez une commande typée",
            .showCommandEmptyTitle: "Aucun bloc param(...) ni fonction trouvé dans le document actif.",
            .showCommandEmptyHint: "Ajoutez un bloc `param(...)` ou `function Verb-Noun { param(...) }` pour renseigner les paramètres.",
            .synthesizedCommand: "Commande générée",
            .insertIntoScript: "Insérer dans le script",
            .runNow: "Exécuter maintenant",
            .mandatoryBadge: "Obligatoire",
            .quickHelpTitle: "Aide rapide PowerShell (F1)",
            .queryLivePwsh: "Interroger pwsh local",
            .searchCmdletPlaceholder: "Rechercher une cmdlet ou un alias…",
            .synopsisHeader: "SYNOPSIS",
            .syntaxHeader: "SYNTAXE",
            .parametersHeader: "PARAMÈTRES",
            .examplesHeader: "EXEMPLES",
            .pesterRunnerTitle: "Exécuteur de tests unitaires Pester",
            .pesterRunnerSubtitle: "Découvrez et exécutez les blocs Describe / Context / It",
            .runningEllipsis: "Exécution…",
            .rerunTests: "Relancer les tests",
            .sftpSheetTitle: "Ouvrir depuis un serveur SFTP / SSH",
            .sftpSheetSubtitle: "Utilise l’agent SSH système, ~/.ssh/config et vos clés — enregistrement direct avec ⌘S",
            .savedBookmarks: "Signets enregistrés",
            .sftpNoBookmarksHint: "Aucun serveur enregistré. Renseignez l’hôte et l’utilisateur puis cliquez sur +.",
            .hostLabel: "Hôte :",
            .portLabel: "Port :",
            .userLabel: "Utilisateur :",
            .bookmarkLabel: "Signet :",
            .sshKeyLabel: "Clé SSH :",
            .passwordLabel: "Mot de passe :",
            .connectingEllipsis: "Connexion…",
            .browseAction: "Parcourir",
            .sftpEmptyBrowseHint: "Saisissez l’hôte et l’utilisateur puis cliquez sur Parcourir pour lister les fichiers distants.",
            .openDirectoryAction: "Ouvrir rép.",
            .editAction: "Modifier",
            .filterRowsPlaceholder: "Filtrer les lignes…",
            .addRowAction: "Ajouter une ligne",
            .codeViewAction: "Vue code",
            .tabGeneral: "Général",
            .tabEditor: "Éditeur",
            .tabAppearance: "Apparence",
            .tabUpdates: "Mises à jour",
            .toggleLiveScriptAnalyzer: "Activer l’analyse PowerShell en direct avec PSScriptAnalyzer",
            .toggleRestoreSession: "Restaurer les onglets ouverts, la vue scindée et le dossier au lancement",
            .toggleAutoReloadClean: "Recharger automatiquement les fichiers propres modifiés sur le disque",
            .cliHelperSection: "Outil en ligne de commande (`gravity`)",
            .copySymlinkCommand: "Copier la commande symlink",
            .aboutSection: "À propos de GravityEdit pour macOS",
            .versionLabel: "Version",
            .bundleIdentifierLabel: "Identifiant du paquet",
            .fontSizeFormat: "Taille de police (%.1f pt)",
            .tabWidthLabel: "Largeur de tabulation (espaces) :",
            .spaces2: "2 espaces",
            .spaces4Standard: "4 espaces (standard PowerShell)",
            .spaces8: "8 espaces",
            .workspaceThemeLabel: "Thème de l’espace de travail :",
            .liquidGlassHigCaption: "Conformément aux Apple Human Interface Guidelines, la translucidité Liquid Glass est appliquée à la barre latérale, à la barre d’outils, aux onglets et aux panneaux flottants, tout en gardant le canevas de code net et contrasté.",
            .autoCheckUpdates: "Rechercher automatiquement les mises à jour",
            .autoDownloadUpdates: "Télécharger automatiquement les mises à jour en arrière-plan",
            .feedAndVerificationSection: "Flux et vérification cryptographique",
            .settings: "Réglages…",
            .checkForUpdates: "Rechercher des mises à jour…",
            .updateAvailable: "Mise à jour disponible",
            .upToDate: "GravityEdit est à jour",
            .installAndRelaunch: "Installer et relancer",
            .softwareUpdateTitle: "Mise à jour logicielle GravityEdit",
            .checkingUpdatesMessage: "Recherche de mises à jour macOS sur petrosvassiliou/GravityEdit…",
            .updateErrorTitle: "Erreur lors de la recherche de mises à jour",
            .viewGitHubReleases: "Voir les versions sur GitHub",
            .checkAgain: "Vérifier à nouveau",
            .saveChangesPromptFormat: "Voulez-vous enregistrer les modifications apportées à « %@ » ?",
            .saveChangesInformative: "Vos modifications seront perdues si vous ne les enregistrez pas.",
            .dontSave: "Ne pas enregistrer",
            .unsavedDocsQuitFormat: "Vous avez %d document(s) non enregistré(s).",
            .saveAllAndQuit: "Tout enregistrer et quitter",
            .quitWithoutSaving: "Quitter sans enregistrer",
            .revertGitPromptFormat: "Rétablir « %@ » vers Git HEAD / le dernier état enregistré ?",
            .revertGitInformative: "Toutes les modifications non enregistrées de ce fichier seront annulées.",
            .revertChanges: "Rétablir les modifications",
            .newFromTemplateMenu: "Nouveau depuis un modèle…",
            .moveLineUp: "Déplacer la ligne vers le haut",
            .moveLineDown: "Déplacer la ligne vers le bas",
            .joinLines: "Joindre les lignes",
            .lineOperationsMenu: "Opérations sur les lignes",
            .blankOperationsMenu: "Opérations sur les blancs",
            .removeEmptyLinesStrict: "Supprimer les lignes vides",
            .trimLeadingWhitespace: "Supprimer les espaces en début de ligne",
            .trimLeadingAndTrailing: "Supprimer les espaces en début et fin de ligne",
            .eolToSpace: "Fin de ligne en espace",
            .removeUnnecessaryBlankAndEol: "Supprimer les blancs et retours superflus",
            .sortNaturalAscending: "Tri naturel des lignes (A → Z, 1 → 10)",
            .sortNaturalDescending: "Tri naturel des lignes (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Signets",
            .bookmarkMatchingLines: "Marquer les lignes correspondantes",
            .copyBookmarkedLines: "Copier les lignes marquées",
            .cutBookmarkedLines: "Couper les lignes marquées",
            .deleteBookmarkedLines: "Supprimer les lignes marquées",
            .keepOnlyBookmarkedLines: "Supprimer les lignes non marquées",
            .invertBookmarks: "Inverser les signets",
            .powerShellToolsMenu: "Outils PowerShell",
            .toggleWordWrapToolbar: "Retour automatique à la ligne",
            .toggleShowSymbolsToolbar: "Afficher espaces et fins de ligne",
            .inlineFindBarMenu: "Barre rapide rechercher et remplacer",
            .advancedFindSheetMenu: "Recherche avancée, multi-fichiers et Regex…",
            .styleTokensMenu: "Surligner toutes les occurrences",
            .markStyleFormat: "Marquer avec le style %d",
            .clearStyleFormat: "Effacer le style %d",
            .clearAllStyles: "Effacer tous les styles",
            .tabOpenTabsSearch: "Onglets ouverts",
            .searchOpenTabsBtn: "Rechercher dans les onglets ouverts",
            .replaceOpenTabsBtn: "Remplacer dans les onglets ouverts",
            .matchesAcrossOpenTabsFormat: "%d résultats dans %d onglets ouverts",
            .menuMacro: "Macro",
            .startRecordingMacro: "Démarrer l’enregistrement",
            .stopRecordingMacro: "Arrêter l’enregistrement",
            .playRecordedMacro: "Lire la macro",
            .runMacroMultipleTimes: "Exécuter une macro plusieurs fois…",
            .saveCurrentMacroMenu: "Enregistrer la macro actuelle…",
            .macroSheetTitle: "Enregistreur et exécution de macros",
            .macroRepeatCountLabel: "Répétitions :",
            .macroRunUntilEof: "Exécuter jusqu’à la fin du fichier",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Carte du document",
            .readOnlyMode: "Lecture seule",
            .readOnlyLockedToast: "Document en lecture seule — désactivez Lecture seule pour modifier",
            .pinTab: "Épingler l’onglet",
            .unpinTab: "Désépingler l’onglet",
            .closeOtherTabs: "Fermer les autres onglets",
            .tabColorMenu: "Couleur de l’onglet",
            .tabColorNone: "Aucune couleur",
            .converterHashHexMenu: "Convertisseur, Hash et Inspecteur Hex…",
            .converterSheetTitle: "Convertisseur, Hash et Inspecteur Hex",
            .hashesAndConvertersTab: "Hashs et convertisseurs",
            .hexInspectorTab: "Inspecteur Hex / Octets",
            .insertHashIntoDoc: "Insérer dans le document"
        ],

        // MARK: - 6. Ελληνικά (GR / el)
        "el": [
            .appTitle: "GravityEdit",
            .systemDefaultLanguage: "Προεπιλογή συστήματος (macOS)",
            .interfaceLanguage: "Γλώσσα περιβάλλοντος",
            .openDocuments: "Ανοιχτά έγγραφα",
            .diskBrowser: "Περιήγηση δίσκου",
            .functionNavigator: "Πλοηγός συναρτήσεων",
            .noFunctionsFound: "Δεν βρέθηκαν συναρτήσεις ή σημεία αναφοράς",
            .clippings: "Αποσπάσματα",
            .diagnostics: "Διαγνωστικά σεναρίου",
            .scratchpad: "Σημειωματάριο",
            .newDocument: "Νέο έγγραφο",
            .openFile: "Άνοιγμα αρχείου…",
            .mountFolder: "Προσάρτηση φακέλου έργου…",
            .chooseAnotherFolder: "Επιλογή άλλου φακέλου…",
            .save: "Αποθήκευση",
            .saveAs: "Αποθήκευση ως…",
            .close: "Κλείσιμο",
            .done: "Τέλος",
            .cancel: "Ακύρωση",
            .apply: "Εφαρμογή",
            .delete: "Διαγραφή",
            .copy: "Αντιγραφή",
            .go: "Μετάβαση",
            .clear: "Εκκαθάριση",
            .refresh: "Ανανέωση",
            .quickNewPowerShell: "Γρήγορο νέο σενάριο PowerShell",
            .openRemoteSftpMenu: "Άνοιγμα απομακρυσμένου μέσω SFTP / SSH…",
            .openRecent: "Άνοιγμα πρόσφατων",
            .noRecentDocuments: "Δεν υπάρχουν πρόσφατα έγγραφα",
            .clearRecentMenu: "Εκκαθάριση πρόσφατων",
            .closeActiveTab: "Κλείσιμο ενεργής καρτέλας",
            .closeDocument: "Κλείσιμο εγγράφου",
            .renameTab: "Μετονομασία καρτέλας…",
            .openInSecondarySplit: "Άνοιγμα στο δευτερεύον πλαίσιο διαίρεσης",
            .quickActions: "Γρήγορες ενέργειες",
            .duplicateLine: "Διπλασιασμός γραμμής",
            .deleteLine: "Διαγραφή γραμμής",
            .selectCurrentLine: "Επιλογή τρέχουσας γραμμής",
            .toggleLineComment: "Εναλλαγή σχολίου γραμμής",
            .indentSelection: "Αύξηση εσοχής",
            .outdentSelection: "Μείωση εσοχής",
            .columnBlockEditMenu: "Επεξεργασία στήλης / ορθογώνιου μπλοκ…",
            .menuSearch: "Αναζήτηση",
            .findReplace: "Εύρεση και αντικατάσταση",
            .findReplaceSheetTitle: "Εύρεση και αντικατάσταση PCRE",
            .multiFileSearchMenu: "Αναζήτηση πολλαπλών αρχείων σε φάκελο…",
            .regexPlaygroundMenu: "Ζωντανό εργαστήριο κανονικών εκφράσεων…",
            .tabDocumentSearch: "Ενεργό έγγραφο",
            .tabMultiFileSearch: "Πολλαπλά αρχεία",
            .tabRegexPlayground: "Εργαστήριο Regex",
            .findLabel: "Εύρεση:",
            .replaceLabel: "Αντικατάσταση:",
            .findPlaceholder: "Κανονική έκφραση ή απλό κείμενο…",
            .replacePlaceholder: "Αντικατάσταση ($1, $2, \\n, \\t)…",
            .optGrepRegex: "Grep / Regex",
            .optCaseSensitive: "Διάκριση πεζών-κεφαλαίων",
            .optEntireWords: "Ολόκληρες λέξεις",
            .optMultiLine: "Πολλαπλές γραμμές (^$)",
            .optDotMatchesAll: "Η τελεία ταιριάζει με όλα",
            .optWrapAround: "Κυκλική αναζήτηση",
            .optSelectionOnly: "Μόνο στην επιλογή",
            .findNext: "Εύρεση επόμενου",
            .findPrevious: "Εύρεση προηγούμενου",
            .replaceOne: "Αντικατάσταση",
            .replaceAll: "Αντικατάσταση όλων",
            .extractMatchesToNewDoc: "Εξαγωγή αποτελεσμάτων σε νέο έγγραφο",
            .folderLabel: "Φάκελος:",
            .noFolderMounted: "Δεν έχει προσαρτηθεί φάκελος έργου",
            .searchFiles: "Αναζήτηση αρχείων",
            .previewReplace: "Προεπισκόπηση αντικατάστασης…",
            .applySelectedCount: "Εφαρμογή επιλεγμένων (%d)",
            .replaceAllNow: "Αντικατάσταση όλων τώρα",
            .sampleInputText: "Δείγμα κειμένου εισόδου",
            .liveReplacementOutput: "Ζωντανή προεπισκόπηση (%d αποτελέσματα • %lld µs)",
            .matchesInDocumentFormat: "%d αποτελέσματα στο ενεργό έγγραφο",
            .matchesAcrossFilesFormat: "%d αποτελέσματα σε %d αρχεία",
            .playgroundMatchesFormat: "%d αποτελέσματα δοκιμής (%lld µs)",
            .goToLine: "Μετάβαση στη γραμμή",
            .jumpToFunctionOutline: "Μετάβαση σε συνάρτηση / διάρθρωση",
            .toggleBookmark: "Εναλλαγή σελιδοδείκτη γραμμής",
            .nextBookmark: "Επόμενος σελιδοδείκτης",
            .previousBookmark: "Προηγούμενος σελιδοδείκτης",
            .clearBookmarks: "Εκκαθάριση σελιδοδεικτών εγγράφου",
            .menuText: "Κείμενο",
            .textFactory: "Εργοστάσιο κειμένου",
            .openTextFactoryMenu: "Άνοιγμα ροής BBEdit Text Factory…",
            .textFactoryPipelineTitle: "Ροή εργασιών BBEdit Text Factory",
            .presets: "Προεπιλογές",
            .builtInAndSavedPresets: "Ενσωματωμένες & αποθηκευμένες προεπιλογές",
            .savePipelineAsPreset: "Αποθήκευση τρέχουσας ροής ως προεπιλογή…",
            .deleteCustomPreset: "Διαγραφή προσαρμοσμένης προεπιλογής",
            .presetNameLabel: "Όνομα προεπιλογής:",
            .savePreset: "Αποθήκευση προεπιλογής",
            .scopeLabel: "Εμβέλεια:",
            .scopeSelection: "Μόνο επιλογή",
            .scopeActiveDocument: "Ενεργό έγγραφο",
            .scopeAllOpenDocuments: "Όλα τα ανοιχτά έγγραφα",
            .scopeMountedFolder: "Προσαρτημένος φάκελος (μαζικά)",
            .addOperation: "Προσθήκη ενέργειας",
            .runPipeline: "Εκτέλεση ροής",
            .textFactoryEmptyHint: "Προσθέστε μία ή περισσότερες ενέργειες Text Factory για να δημιουργήσετε επαναχρησιμοποιήσιμη ροή.",
            .moveStepUp: "Μετακίνηση βήματος πάνω",
            .moveStepDown: "Μετακίνηση βήματος κάτω",
            .changeCase: "Αλλαγή πεζών / κεφαλαίων",
            .sortLines: "Ταξινόμηση γραμμών",
            .sortAscending: "Αύξουσα ταξινόμηση (A → Z)",
            .sortDescending: "Φθίνουσα ταξινόμηση (Z → A)",
            .sortNumerically: "Αριθμητική ταξινόμηση",
            .reverseLineOrder: "Αντιστροφή σειράς γραμμών",
            .processDuplicateLines: "Επεξεργασία διπλότυπων γραμμών",
            .prefixSuffixLines: "Πρόθεμα & επίθεμα γραμμών",
            .quoteSingleLines: "Εισαγωγικά σε γραμμές ('…')",
            .bulletLines: "Κουκκίδες σε γραμμές (- …)",
            .customPrefixSuffixMenu: "Προσαρμοσμένο πρόθεμα / επίθεμα στο Text Factory…",
            .processLinesContaining: "Επεξεργασία γραμμών που περιέχουν…",
            .removeBlankLines: "Αφαίρεση κενών γραμμών",
            .configurePatternMenu: "Ρύθμιση μοτίβου στο Text Factory…",
            .stripTrailingWhitespace: "Αφαίρεση κενών στο τέλος γραμμών",
            .zapGremlinsMenu: "Καθαρισμός Gremlins (μηδενικά & αόρατα bytes)",
            .tabsAndIndentation: "Στηλοθέτες & εσοχές",
            .detabMenu: "Detab (Στηλοθέτες → Κενά)",
            .entabMenu: "Entab (Κενά → Στηλοθέτες)",
            .wrapAndLineNumbers: "Αναδίπλωση & αρίθμηση γραμμών",
            .hardWrap80Menu: "Σταθερή αναδίπλωση στη στήλη 80",
            .unwrapParagraphsMenu: "Ενοποίηση αλλαγών γραμμής παραγράφου",
            .addZeroPaddedLineNumbers: "Προσθήκη αριθμών γραμμών",
            .removeLineNumbersMenu: "Αφαίρεση υπαρχόντων αριθμών γραμμών",
            .quotesAndCanonize: "Εισαγωγικά & πίνακας αντικατάστασης",
            .straightenQuotesMenu: "Μετατροπή τυπογραφικών εισαγωγικών σε απλά (“ ” → \")",
            .educateQuotesMenu: "Μετατροπή σε τυπογραφικά εισαγωγικά (\" → “ ”)",
            .canonizePowerShellAliases: "Ανάπτυξη συντομογραφιών (aliases) PowerShell",
            .convertLineEndings: "Μετατροπή αλλαγών γραμμής",
            .encodeDecodeMenu: "Κωδικοποίηση / Αποκωδικοποίηση",
            .base64Encode: "Κωδικοποίηση Base64",
            .base64Decode: "Αποκωδικοποίηση Base64",
            .urlEncode: "Κωδικοποίηση URL (%)",
            .urlDecode: "Αποκωδικοποίηση URL (%)",
            .formatPrettifyDocument: "Μορφοποίηση / στοίχιση εγγράφου",
            .softWrap: "Αναδίπλωση γραμμών",
            .showInvisibles: "Εμφάνιση αόρατων χαρακτήρων",
            .lineNumbers: "Αριθμοί γραμμών",
            .pageGuide: "Οδηγοί σελίδας (80 / 120)",
            .highlightCurrentLine: "Επισήμανση τρέχουσας γραμμής δρομέα",
            .splitSingle: "Μονή προβολή",
            .splitVertical: "Κάθετος διαχωρισμός",
            .splitHorizontal: "Οριζόντιος διαχωρισμός",
            .foldAllRegions: "Σύμπτυξη όλων των περιοχών",
            .unfoldAllRegions: "Ανάπτυξη όλων των περιοχών",
            .toggleDataGrid: "Εναλλαγή πίνακα δεδομένων CSV / JSON",
            .openDataGridBtn: "Άνοιγμα πίνακα (⌃⇧G)",
            .switchToCodeBtn: "Προβολή κώδικα (⌃⇧G)",
            .toggleLivePreview: "Εναλλαγή ζωντανής προεπισκόπησης Markdown / HTML",
            .livePreviewBtn: "Προεπισκόπηση (⌃⌘P)",
            .hidePreviewBtn: "Απόκρυψη προεπισκόπησης (⌃⌘P)",
            .syntaxAndFileType: "Σύνταξη & τύπος αρχείου",
            .zoomIn: "Μεγέθυνση",
            .zoomOut: "Σμίκρυνση",
            .actualSize100: "Πραγματικό μέγεθος (100%)",
            .cursorLnColFormat: "Γρ %d, Στ %d",
            .selectionStatsFormat: "Επιλ.: %d χαρ. (%d γρ)",
            .documentStatsFormat: "%d γραμμές • %d λέξεις • %d χαρακτήρες",
            .fastViewport: "Γρήγορη προβολή",
            .liveTailActive: "Ζωντανό Tail",
            .liveTailIdle: "Tail",
            .outputPill: "Έξοδος",
            .linterOff: "Έλεγχος ανενεργός",
            .cleanScript: "0 ζητήματα",
            .issuesCountFormat: "%d ζητήματα",
            .updateBadge: "Ενημέρωση",
            .menuTools: "Εργαλεία",
            .runPowerShellScript: "Εκτέλεση PowerShell / ενεργού σεναρίου",
            .stopRunningScript: "Διακοπή εκτέλεσης σεναρίου",
            .runSelectionOrLine: "Εκτέλεση επιλογής ή τρέχουσας γραμμής",
            .evaluateWorksheetInline: "Ενσωματωμένη αποτίμηση (BBEdit Worksheet)",
            .showOutputDrawer: "Εμφάνιση πίνακα εξόδου PowerShell",
            .hideOutputDrawer: "Απόκρυψη πίνακα εξόδου PowerShell",
            .psShowCommandMenu: "Δημιουργός εντολών PowerShell Show-Command…",
            .runPesterMenu: "Εκτέλεση δοκιμών Pester…",
            .psQuickHelpMenu: "Γρήγορη βοήθεια εντολών PowerShell…",
            .gitWorkbenchMenu: "Εργαλεία Git",
            .gitCompareWithHead: "Σύγκριση ενεργού αρχείου με Git HEAD",
            .gitStageActiveFile: "Προσθήκη ενεργού αρχείου στο Git (git add)",
            .gitRevertActiveFile: "Επαναφορά ενεργού αρχείου στο HEAD…",
            .gitRefreshStatus: "Ανανέωση κατάστασης Git",
            .commandPalette: "Παλέτα εντολών",
            .compareDiff: "Σύγκριση εγγράφων (Diff)",
            .clippingsAndSnippetsMenu: "Αποσπάσματα & πρότυπα κώδικα…",
            .toggleLiveTailMenu: "Εναλλαγή ζωντανής παρακολούθησης αρχείου (Tail)",
            .reloadFromDisk: "Επαναφόρτωση από τον δίσκο",
            .keepMyEdits: "Διατήρηση των αλλαγών μου",
            .externalDiskModifiedFormat: "Το «%@» τροποποιήθηκε στον δίσκο εκτός του GravityEdit ενώ έχετε μη αποθηκευμένες αλλαγές.",
            .psDiagnosticsMenu: "Διαγνωστικά PSScriptAnalyzer…",
            .quickFixAll: "Διόρθωση όλων",
            .switchToScratchpadMenu: "Μετάβαση στο μόνιμο σημειωματάριο",
            .copyGravityCliCommand: "Αντιγραφή εντολής εγκατάστασης CLI 'gravity'",
            .githubRepositoryMenu: "Αποθετήριο GitHub του GravityEdit",
            .runnerDrawerTitle: "Έξοδος PowerShell & Worksheet",
            .streamAll: "Όλα",
            .streamOut: "Έξοδος",
            .streamWarn: "Προειδ.",
            .streamErrors: "Σφάλματα",
            .executingScript: "Εκτέλεση σεναρίου…",
            .runnerEmptyHint: "Πατήστε ⌘R για εκτέλεση του σεναρίου, F8 για την επιλογή/γραμμή ή ⌃Return για αποτίμηση BBEdit Worksheet.",
            .mountFolderEmptyHint: "Προσαρτήστε έναν φάκελο έργου για περιήγηση αρχείων και αναζήτηση πολλαπλών αρχείων.",
            .emptyFolderNoFiles: "Αυτός ο φάκελος δεν περιέχει ορατά αρχεία.",
            .filterFunctionsPlaceholder: "Φιλτράρισμα συναρτήσεων & σημείων…",
            .showInSidebarOutline: "Εμφάνιση στην πλευρική διάρθρωση",
            .manageAndCreateClippings: "Διαχείριση & δημιουργία αποσπασμάτων…",
            .cleanScriptDetail: "Το PSScriptAnalyzer δεν εντόπισε προειδοποιήσεις ή ανοιχτά άγκιστρα.",
            .docNameOptionalLabel: "Όνομα εγγράφου (προαιρετικό):",
            .charEncodingLabel: "Κωδικοποίηση χαρακτήρων:",
            .lineEndingsLabel: "Αλλαγές γραμμής:",
            .populateStarterTemplate: "Συμπλήρωση αρχικού προτύπου κώδικα",
            .createFileFormat: "Δημιουργία %@",
            .diffSheetTitle: "Σύγκριση εγγράφων (Myers Diff)",
            .leftLabel: "Αριστερά:",
            .rightLabel: "Δεξιά:",
            .swap: "Εναλλαγή",
            .diffIdenticalMessage: "Τα έγγραφα είναι πανομοιότυπα byte προς byte (κανονικοποιημένες αλλαγές γραμμής).",
            .clippingsSheetTitle: "Βιβλιοθήκη αποσπασμάτων PowerShell & BBEdit",
            .browseLibrary: "Περιήγηση βιβλιοθήκης",
            .newCustomClipping: "Νέο προσαρμοσμένο απόσπασμα",
            .clippingNameLabel: "Όνομα αποσπάσματος:",
            .triggerPrefixLabel: "Πρόθεμα συντόμευσης (π.χ. my-func):",
            .descriptionLabel: "Περιγραφή:",
            .saveCustomClipping: "Αποθήκευση αποσπάσματος",
            .searchClippingsPlaceholder: "Αναζήτηση αποσπασμάτων ανά όνομα, πρόθεμα ή κατηγορία…",
            .insertAtCursor: "Εισαγωγή στον δρομέα",
            .lintingPausedMessage: "Ο ζωντανός έλεγχος PSScriptAnalyzer είναι σε παύση.",
            .enableLiveLinting: "Ενεργοποίηση ζωντανού ελέγχου",
            .commandPalettePlaceholder: "Πληκτρολογήστε εντολή ή ενέργεια… (↑↓ επιλογή, Return εκτέλεση, Esc κλείσιμο)",
            .columnBlockSheetTitle: "Επεξεργασία στήλης / ορθογώνιου μπλοκ",
            .columnBlockTip: "Συμβουλή: Κρατήστε πατημένο το Option (⌥) + σύρσιμο στον επεξεργαστή για επιλογή στήλης",
            .rectCoordinatesSection: "Ορθογώνιες συντεταγμένες (από 1 έως και)",
            .operationSection: "Ενέργεια",
            .actionLabel: "Ενέργεια:",
            .currentSlicePreviewSection: "Προεπισκόπηση ορθογώνιας περιοχής",
            .copyRectangularBlock: "Αντιγραφή ορθογώνιου μπλοκ",
            .applyBlockEdit: "Εφαρμογή επεξεργασίας μπλοκ",
            .showCommandTitle: "Δημιουργός παραμέτρων PowerShell Show-Command",
            .showCommandSubtitle: "Επιθεώρηση ιδιοτήτων param() και σύνθεση τυποποιημένης εντολής",
            .showCommandEmptyTitle: "Δεν βρέθηκαν μπλοκ param(...) ή συναρτήσεις στο ενεργό έγγραφο.",
            .showCommandEmptyHint: "Προσθέστε ένα μπλοκ `param(...)` ή `function Verb-Noun { param(...) }` για διαδραστική συμπλήρωση.",
            .synthesizedCommand: "Παραγόμενη εντολή",
            .insertIntoScript: "Εισαγωγή στο σενάριο",
            .runNow: "Εκτέλεση τώρα",
            .mandatoryBadge: "Υποχρεωτικό",
            .quickHelpTitle: "Γρήγορη βοήθεια PowerShell (F1)",
            .queryLivePwsh: "Ερώτημα στο τοπικό pwsh",
            .searchCmdletPlaceholder: "Αναζήτηση cmdlet ή συντόμευσης…",
            .synopsisHeader: "ΣΥΝΟΨΗ",
            .syntaxHeader: "ΣΥΝΤΑΞΗ",
            .parametersHeader: "ΠΑΡΑΜΕΤΡΟΙ",
            .examplesHeader: "ΠΑΡΑΔΕΙΓΜΑΤΑ",
            .pesterRunnerTitle: "Εκτέλεση δοκιμών μονάδας Pester",
            .pesterRunnerSubtitle: "Ανακάλυψη και εκτέλεση ελέγχων Describe / Context / It",
            .runningEllipsis: "Εκτελείται…",
            .rerunTests: "Επανάληψη δοκιμών",
            .sftpSheetTitle: "Άνοιγμα από διακομιστή SFTP / SSH",
            .sftpSheetSubtitle: "Χρήση SSH Agent συστήματος, ~/.ssh/config & κλειδιών — άμεση αποθήκευση με ⌘S",
            .savedBookmarks: "Αποθηκευμένοι σελιδοδείκτες",
            .sftpNoBookmarksHint: "Δεν υπάρχουν αποθηκευμένοι διακομιστές. Συμπληρώστε διακομιστή & χρήστη και πατήστε +.",
            .hostLabel: "Διακομιστής:",
            .portLabel: "Θύρα:",
            .userLabel: "Χρήστης:",
            .bookmarkLabel: "Σελιδοδείκτης:",
            .sshKeyLabel: "Κλειδί SSH:",
            .passwordLabel: "Κωδικός:",
            .connectingEllipsis: "Σύνδεση…",
            .browseAction: "Περιήγηση",
            .sftpEmptyBrowseHint: "Εισαγάγετε διακομιστή & χρήστη και πατήστε Περιήγηση για εμφάνιση απομακρυσμένων αρχείων.",
            .openDirectoryAction: "Άνοιγμα φακ.",
            .editAction: "Επεξεργασία",
            .filterRowsPlaceholder: "Φιλτράρισμα γραμμών…",
            .addRowAction: "Προσθήκη γραμμής",
            .codeViewAction: "Προβολή κώδικα",
            .tabGeneral: "Γενικά",
            .tabEditor: "Επεξεργαστής",
            .tabAppearance: "Εμφάνιση",
            .tabUpdates: "Ενημερώσεις",
            .toggleLiveScriptAnalyzer: "Ενεργοποίηση ζωντανού ελέγχου PowerShell με PSScriptAnalyzer",
            .toggleRestoreSession: "Επαναφορά ανοιχτών καρτελών, διαίρεσης και φακέλου κατά την εκκίνηση",
            .toggleAutoReloadClean: "Αυτόματη επαναφόρτωση αρχείων χωρίς αλλαγές όταν τροποποιούνται εξωτερικά",
            .cliHelperSection: "Εργαλείο γραμμής εντολών (`gravity`)",
            .copySymlinkCommand: "Αντιγραφή εντολής συνδέσμου",
            .aboutSection: "Σχετικά με το GravityEdit για macOS",
            .versionLabel: "Έκδοση",
            .bundleIdentifierLabel: "Αναγνωριστικό πακέτου",
            .fontSizeFormat: "Μέγεθος γραμματοσειράς (%.1f pt)",
            .tabWidthLabel: "Πλάτος στηλοθέτη (κενά):",
            .spaces2: "2 κενά",
            .spaces4Standard: "4 κενά (πρότυπο PowerShell)",
            .spaces8: "8 κενά",
            .workspaceThemeLabel: "Θέμα χώρου εργασίας:",
            .liquidGlassHigCaption: "Σύμφωνα με τις οδηγίες Apple Human Interface Guidelines, η διαφάνεια Liquid Glass εφαρμόζεται στην πλευρική στήλη, τη γραμμή εργαλείων, τις καρτέλες και τα αιωρούμενα παράθυρα, διατηρώντας τον καμβά κώδικα ευκρινή.",
            .autoCheckUpdates: "Αυτόματος έλεγχος για ενημερώσεις",
            .autoDownloadUpdates: "Αυτόματη λήψη ενημερώσεων στο παρασκήνιο",
            .feedAndVerificationSection: "Ροή ενημερώσεων & κρυπτογραφική επαλήθευση",
            .settings: "Ρυθμίσεις…",
            .checkForUpdates: "Έλεγχος για ενημερώσεις…",
            .updateAvailable: "Διαθέσιμη ενημέρωση",
            .upToDate: "Το GravityEdit είναι ενημερωμένο",
            .installAndRelaunch: "Εγκατάσταση & επανεκκίνηση",
            .softwareUpdateTitle: "Ενημέρωση λογισμικού GravityEdit",
            .checkingUpdatesMessage: "Έλεγχος για ενημερώσεις macOS στο petrosvassiliou/GravityEdit…",
            .updateErrorTitle: "Παρουσιάστηκε σφάλμα κατά τον έλεγχο ενημερώσεων",
            .viewGitHubReleases: "Προβολή εκδόσεων στο GitHub",
            .checkAgain: "Νέος έλεγχος",
            .saveChangesPromptFormat: "Θέλετε να αποθηκεύσετε τις αλλαγές στο «%@»;",
            .saveChangesInformative: "Οι αλλαγές σας θα χαθούν αν δεν τις αποθηκεύσετε.",
            .dontSave: "Μη αποθήκευση",
            .unsavedDocsQuitFormat: "Έχετε %d μη αποθηκευμένα έγγραφα.",
            .saveAllAndQuit: "Αποθήκευση όλων & έξοδος",
            .quitWithoutSaving: "Έξοδος χωρίς αποθήκευση",
            .revertGitPromptFormat: "Επαναφορά του «%@» στο Git HEAD / τελευταία αποθήκευση;",
            .revertGitInformative: "Όλες οι μη αποθηκευμένες αλλαγές σε αυτό το αρχείο θα απορριφθούν.",
            .revertChanges: "Επαναφορά αλλαγών",
            .newFromTemplateMenu: "Νέο από πρότυπο…",
            .moveLineUp: "Μετακίνηση γραμμής πάνω",
            .moveLineDown: "Μετακίνηση γραμμής κάτω",
            .joinLines: "Ένωση γραμμών",
            .lineOperationsMenu: "Ενέργειες γραμμών",
            .blankOperationsMenu: "Ενέργειες κενών διαστημάτων",
            .removeEmptyLinesStrict: "Αφαίρεση κενών γραμμών",
            .trimLeadingWhitespace: "Περικοπή αρχικών κενών",
            .trimLeadingAndTrailing: "Περικοπή αρχικών και τελικών κενών",
            .eolToSpace: "Αλλαγή γραμμής σε κενό",
            .removeUnnecessaryBlankAndEol: "Αφαίρεση περιττών κενών και αλλαγών γραμμής",
            .sortNaturalAscending: "Φυσική ταξινόμηση γραμμών (A → Z, 1 → 10)",
            .sortNaturalDescending: "Φυσική ταξινόμηση γραμμών (Z → A, 10 → 1)",
            .bookmarkLinesMenu: "Σελιδοδείκτες",
            .bookmarkMatchingLines: "Προσθήκη σελιδοδείκτη στις γραμμές αποτελεσμάτων",
            .copyBookmarkedLines: "Αντιγραφή γραμμών με σελιδοδείκτη",
            .cutBookmarkedLines: "Αποκοπή γραμμών με σελιδοδείκτη",
            .deleteBookmarkedLines: "Διαγραφή γραμμών με σελιδοδείκτη",
            .keepOnlyBookmarkedLines: "Αφαίρεση γραμμών χωρίς σελιδοδείκτη",
            .invertBookmarks: "Αντιστροφή σελιδοδεικτών",
            .powerShellToolsMenu: "Εργαλεία PowerShell",
            .toggleWordWrapToolbar: "Αναδίπλωση λέξεων",
            .toggleShowSymbolsToolbar: "Εμφάνιση κενών & τελών γραμμής",
            .inlineFindBarMenu: "Γρήγορη γραμμή εύρεσης & αντικατάστασης",
            .advancedFindSheetMenu: "Σύνθετη εύρεση, πολλαπλά αρχεία & Regex…",
            .styleTokensMenu: "Επισήμανση όλων των εμφανίσεων",
            .markStyleFormat: "Επισήμανση με στυλ %d",
            .clearStyleFormat: "Εκκαθάριση στυλ %d",
            .clearAllStyles: "Εκκαθάριση όλων των στυλ",
            .tabOpenTabsSearch: "Ανοιχτές καρτέλες",
            .searchOpenTabsBtn: "Εύρεση στις ανοιχτές καρτέλες",
            .replaceOpenTabsBtn: "Αντικατάσταση στις ανοιχτές καρτέλες",
            .matchesAcrossOpenTabsFormat: "%d αποτελέσματα σε %d ανοιχτές καρτέλες",
            .menuMacro: "Μακροεντολή",
            .startRecordingMacro: "Έναρξη εγγραφής",
            .stopRecordingMacro: "Διακοπή εγγραφής",
            .playRecordedMacro: "Αναπαραγωγή",
            .runMacroMultipleTimes: "Πολλαπλή εκτέλεση μακροεντολής…",
            .saveCurrentMacroMenu: "Αποθήκευση εγγεγραμμένης μακροεντολής…",
            .macroSheetTitle: "Εγγραφή & πολλαπλή εκτέλεση μακροεντολών",
            .macroRepeatCountLabel: "Επαναλήψεις:",
            .macroRunUntilEof: "Εκτέλεση μέχρι το τέλος αρχείου",
            .macroRecordingBadge: "REC",
            .documentMapMenu: "Χάρτης εγγράφου",
            .readOnlyMode: "Μόνο για ανάγνωση",
            .readOnlyLockedToast: "Το έγγραφο είναι μόνο για ανάγνωση — ξεκλειδώστε το για επεξεργασία",
            .pinTab: "Καρφίτσωμα καρτέλας",
            .unpinTab: "Ξεκαρφίτσωμα καρτέλας",
            .closeOtherTabs: "Κλείσιμο άλλων καρτελών",
            .tabColorMenu: "Χρώμα καρτέλας",
            .tabColorNone: "Χωρίς χρώμα",
            .converterHashHexMenu: "Μετατροπέας, Hash & Επιθεωρητής Hex…",
            .converterSheetTitle: "Μετατροπέας, Hash & Επιθεωρητής Hex",
            .hashesAndConvertersTab: "Hash & μετατροπείς",
            .hexInspectorTab: "Επιθεωρητής Hex / Byte",
            .insertHashIntoDoc: "Εισαγωγή στο έγγραφο"
        ]
    ]
}

// MARK: - Localized Model Display Extensions

public extension AppearanceThemeMode {
    func localizedDisplayName(in language: AppLanguage) -> String {
        switch (self, language.resolvedCode) {
        case (.system, "de"): return "Systemautomatik"
        case (.light, "de"): return "Tageslicht Klar"
        case (.dark, "de"): return "Tahoe Mitternacht"
        case (.oledPitchBlack, "de"): return "Tiefschwarz Pro (OLED)"
        case (.system, "es"): return "Automático del sistema"
        case (.light, "es"): return "Claro diurno"
        case (.dark, "es"): return "Medianoche Tahoe"
        case (.oledPitchBlack, "es"): return "Negro puro Pro (OLED)"
        case (.system, "it"): return "Automatico di sistema"
        case (.light, "it"): return "Chiaro nitido"
        case (.dark, "it"): return "Mezzanotte Tahoe"
        case (.oledPitchBlack, "it"): return "Nero assoluto Pro (OLED)"
        case (.system, "fr"): return "Automatique système"
        case (.light, "fr"): return "Clair lumineux"
        case (.dark, "fr"): return "Minuit Tahoe"
        case (.oledPitchBlack, "fr"): return "Noir absolu Pro (OLED)"
        case (.system, "el"): return "Αυτόματο συστήματος"
        case (.light, "el"): return "Φωτεινό καθαρό"
        case (.dark, "el"): return "Σκούρο Tahoe"
        case (.oledPitchBlack, "el"): return "Απόλυτο μαύρο Pro (OLED)"
        default: return displayName
        }
    }
}

public extension SplitViewMode {
    func localizedLabel(in language: AppLanguage) -> String {
        switch self {
        case .none: return LocalizationCatalog.tr(.splitSingle, language: language)
        case .vertical: return LocalizationCatalog.tr(.splitVertical, language: language)
        case .horizontal: return LocalizationCatalog.tr(.splitHorizontal, language: language)
        }
    }
}

public extension TextOperationType {
    func localizedTitle(in language: AppLanguage) -> String {
        switch self {
        case .zapGremlins: return LocalizationCatalog.tr(.zapGremlinsMenu, language: language)
        case .processDuplicateLines: return LocalizationCatalog.tr(.processDuplicateLines, language: language)
        case .sortLines: return LocalizationCatalog.tr(.sortLines, language: language)
        case .prefixSuffixLines: return LocalizationCatalog.tr(.prefixSuffixLines, language: language)
        case .changeCase: return LocalizationCatalog.tr(.changeCase, language: language)
        case .stripTrailingWhitespace: return LocalizationCatalog.tr(.stripTrailingWhitespace, language: language)
        case .entabDetab: return LocalizationCatalog.tr(.tabsAndIndentation, language: language)
        case .hardWrapUnwrap: return LocalizationCatalog.tr(.wrapAndLineNumbers, language: language)
        case .addRemoveLineNumbers: return LocalizationCatalog.tr(.addZeroPaddedLineNumbers, language: language)
        case .educateStraightenQuotes: return LocalizationCatalog.tr(.quotesAndCanonize, language: language)
        case .canonizeReplaceTable: return LocalizationCatalog.tr(.canonizePowerShellAliases, language: language)
        case .processLinesContaining: return LocalizationCatalog.tr(.processLinesContaining, language: language)
        case .convertLineEndings: return LocalizationCatalog.tr(.convertLineEndings, language: language)
        case .formatPrettify: return LocalizationCatalog.tr(.formatPrettifyDocument, language: language)
        }
    }
}

public extension ColumnEditAction {
    func localizedTitle(in language: AppLanguage) -> String {
        switch (self, language.resolvedCode) {
        case (.insertAtColumn, "de"): return "Text an Spalte einfügen"
        case (.replaceBlock, "de"): return "Rechteckblock ersetzen"
        case (.deleteBlock, "de"): return "Rechteckblock löschen"
        case (.numberColumn, "de"): return "Fortlaufende Nummern an Spalte einfügen"
        case (.insertAtColumn, "es"): return "Insertar texto en columna"
        case (.replaceBlock, "es"): return "Reemplazar bloque rectangular"
        case (.deleteBlock, "es"): return "Eliminar bloque rectangular"
        case (.numberColumn, "es"): return "Insertar numeración secuencial en columna"
        case (.insertAtColumn, "it"): return "Inserisci testo alla colonna"
        case (.replaceBlock, "it"): return "Sostituisci blocco rettangolare"
        case (.deleteBlock, "it"): return "Elimina blocco rettangolare"
        case (.numberColumn, "it"): return "Inserisci numerazione progressiva alla colonna"
        case (.insertAtColumn, "fr"): return "Insérer du texte à la colonne"
        case (.replaceBlock, "fr"): return "Remplacer le bloc rectangulaire"
        case (.deleteBlock, "fr"): return "Supprimer le bloc rectangulaire"
        case (.numberColumn, "fr"): return "Insérer des numéros séquentiels à la colonne"
        case (.insertAtColumn, "el"): return "Εισαγωγή κειμένου στη στήλη"
        case (.replaceBlock, "el"): return "Αντικατάσταση ορθογώνιου μπλοκ"
        case (.deleteBlock, "el"): return "Διαγραφή ορθογώνιου μπλοκ"
        case (.numberColumn, "el"): return "Εισαγωγή αύξουσας αρίθμησης στη στήλη"
        default: return rawValue
        }
    }
}
