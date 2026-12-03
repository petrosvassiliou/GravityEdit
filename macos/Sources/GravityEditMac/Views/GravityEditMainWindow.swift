import AppKit
import GravityEditCore
import SwiftUI

public struct GravityEditMainWindow: View {
    @ObservedObject var vm: WorkspaceViewModel
    @ObservedObject var updateManager: SparkleUpdateManager

    @State private var outlineFilterQuery: String = ""
    @State private var goToLineInput: String = ""
    @State private var lastTabClickId: String = ""
    @State private var lastTabClickTime: TimeInterval = 0
    @FocusState private var renameFieldFocused: Bool
    @FocusState private var goToLineFocused: Bool

    public init(vm: WorkspaceViewModel, updateManager: SparkleUpdateManager) {
        self.vm = vm
        self.updateManager = updateManager
    }

    private var preferredColorScheme: ColorScheme? {
        switch vm.themeMode {
        case .system: return nil
        case .light: return .light
        case .dark, .oledPitchBlack: return .dark
        }
    }

    private var sidebarDocumentSelection: Binding<String?> {
        Binding(
            get: { vm.focusedDocumentId },
            set: { newId in
                if let newId {
                    vm.selectTab(newId)
                }
            }
        )
    }

    private var splitModeBinding: Binding<SplitViewMode> {
        Binding(
            get: { vm.splitMode },
            set: { newMode in
                vm.splitMode = newMode
                vm.refreshActiveAnalysisImmediate()
            }
        )
    }

    public var body: some View {
        ZStack {
            NavigationSplitView(columnVisibility: $vm.sidebarVisibility) {
                sidebarContent
                    .navigationSplitViewColumnWidth(min: 230, ideal: 268, max: 360)
            } detail: {
                VStack(spacing: 0) {
                    nativeDocumentTabBar
                    Divider()
                    if let doc = vm.focusedDocument, vm.externallyModifiedDocumentIds.contains(doc.id) {
                        externalDiskConflictBanner(for: doc)
                        Divider()
                    }
                    if vm.showInlineFindBar {
                        InlineFindReplaceBarView(vm: vm)
                        Divider()
                    }
                    editorSplitWorkspace
                    if vm.showRunnerDrawer {
                        Divider()
                        scriptRunnerBottomDrawer
                    }
                    Divider()
                    nativeBottomStatusBar
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle(vm.focusedDocument?.title ?? "GravityEdit")
                .navigationSubtitle(navigationSubtitleText)
                .modifier(OptionalNavigationDocumentModifier(fileURL: vm.focusedDocument?.fileURL))
                .toolbarBackgroundVisibility(.visible, for: .windowToolbar)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        toolbarFunctionNavigatorMenu
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Picker(vm.splitMode.localizedLabel(in: vm.appLanguage), selection: splitModeBinding) {
                            ForEach(SplitViewMode.allCases) { mode in
                                Image(systemName: mode.sfSymbol)
                                    .help(mode.localizedLabel(in: vm.appLanguage))
                                    .tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .help(vm.splitMode.localizedLabel(in: vm.appLanguage))
                    }
                    ToolbarItemGroup(placement: .primaryAction) {
                        toolbarWorkbenchButtons
                    }
                }
            }

            // Native macOS Transient Status Banner
            if let toast = vm.statusBannerMessage {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text(toast)
                            .font(.callout.weight(.medium))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 8, y: 3)
                    .padding(.bottom, 38)
                }
                .allowsHitTesting(false)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(25)
            }
        }
        .preferredColorScheme(preferredColorScheme)
        .sheet(isPresented: $vm.showCommandPalette) {
            CommandPaletteOverlayView(vm: vm, updateManager: updateManager)
        }
        .sheet(isPresented: $vm.showNewDocumentSheet) {
            NewDocumentSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showFindReplaceSheet) {
            FindReplaceSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showTextFactorySheet) {
            TextFactorySheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showDiffSheet) {
            DiffToolSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showClippingsSheet) {
            ClippingsSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showDiagnosticsSheet) {
            DiagnosticsSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showColumnEditSheet) {
            ColumnBlockEditSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showParameterFormSheet) {
            ParameterFormSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showQuickHelpSheet) {
            QuickHelpSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showPesterRunnerSheet) {
            PesterRunnerSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showSftpBrowserSheet) {
            SFTPBrowserSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showMacroSheet) {
            MacroManagerSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showConverterHexSheet) {
            ConverterHashHexSheetView(vm: vm)
        }
        .sheet(isPresented: $updateManager.isUpdateSheetPresented) {
            SoftwareUpdateSheetView(vm: vm, updateManager: updateManager)
        }
    }

    private var navigationSubtitleText: String {
        guard let doc = vm.focusedDocument else { return "" }
        if let remote = doc.remoteLocation {
            return remote.displayBadge
        }
        if let url = doc.fileURL {
            return url.deletingLastPathComponent().path.replacingOccurrences(of: NSHomeDirectory(), with: "~")
        }
        return "\(doc.language.displayName) • \(doc.encoding.displayName)"
    }

    // MARK: - Native macOS Sidebar (NSSegmentedControl + Sidebar List + ContentUnavailableView)

    private var isPowerShellContextActive: Bool {
        vm.focusedDocument?.language == .powershell || vm.isScriptRunning
    }

    private var visibleSidebarSections: [SidebarSection] {
        SidebarSection.allCases.filter { section in
            if section == .diagnostics {
                return vm.focusedDocument?.language == .powershell || vm.sidebarSection == .diagnostics
            }
            return true
        }
    }

    private var sidebarContent: some View {
        VStack(spacing: 0) {
            Picker(vm.tr(.openDocuments), selection: $vm.sidebarSection) {
                ForEach(visibleSidebarSections) { section in
                    Image(systemName: section.sfSymbol)
                        .help(sidebarSectionTitle(section))
                        .tag(section)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)

            Divider()

            Group {
                switch vm.sidebarSection {
                case .openDocuments:
                    sidebarOpenDocumentsList
                case .diskBrowser:
                    sidebarDiskBrowserTree
                case .functionOutline:
                    sidebarFunctionOutline
                case .clippings:
                    sidebarClippingsQuickList
                case .diagnostics:
                    sidebarDiagnosticsList
                }
            }
        }
    }

    private func sidebarSectionTitle(_ section: SidebarSection) -> String {
        switch section {
        case .openDocuments: return vm.tr(.openDocuments)
        case .diskBrowser: return vm.tr(.diskBrowser)
        case .functionOutline: return vm.tr(.functionNavigator)
        case .clippings: return vm.tr(.clippings)
        case .diagnostics: return vm.tr(.diagnostics)
        }
    }

    private var sidebarOpenDocumentsList: some View {
        List(selection: sidebarDocumentSelection) {
            Section(vm.tr(.openDocuments)) {
                ForEach(vm.documents) { doc in
                    HStack(spacing: 8) {
                        Image(systemName: doc.isScratchpad ? "note.text" : doc.language.sfSymbolName)
                            .foregroundStyle(.secondary)
                            .frame(width: 16)
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 5) {
                                Text(doc.title)
                                    .lineLimit(1)
                                if doc.isDirty {
                                    Circle()
                                        .fill(Color.orange)
                                        .frame(width: 6, height: 6)
                                }
                            }
                            Text("\(doc.language.displayName) • \(doc.lineCount) ln")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !doc.isScratchpad {
                            Button {
                                vm.closeDocument(id: doc.id)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 9, weight: .semibold))
                            }
                            .buttonStyle(.borderless)
                            .help(vm.tr(.closeDocument))
                        }
                    }
                    .tag(doc.id)
                    .contextMenu {
                        Button(vm.tr(.save)) { _ = vm.saveDocument(id: doc.id) }
                        Button(vm.tr(.saveAs)) { _ = vm.saveDocumentAs(id: doc.id) }
                        Button(doc.isReadOnly ? "\(vm.tr(.readOnlyMode)) ✓" : vm.tr(.readOnlyMode)) {
                            vm.toggleReadOnly(documentId: doc.id)
                        }
                        if !doc.isScratchpad {
                            Button(doc.isPinned ? vm.tr(.unpinTab) : vm.tr(.pinTab)) {
                                vm.togglePinTab(documentId: doc.id)
                            }
                            Menu(vm.tr(.tabColorMenu)) {
                                ForEach(TabColorTag.allCases) { tag in
                                    Button(tag.localizedLabel(in: vm.appLanguage)) {
                                        vm.setTabColorTag(documentId: doc.id, tag: tag)
                                    }
                                }
                            }
                            Button(vm.tr(.renameTab)) { vm.beginRenamingDocument(id: doc.id) }
                            Divider()
                            Button(vm.tr(.closeOtherTabs)) { vm.closeOtherDocuments(keepingId: doc.id) }
                            if !doc.isPinned {
                                Button(vm.tr(.closeDocument), role: .destructive) { vm.closeDocument(id: doc.id) }
                            }
                        }
                    }
                }
            }

            Section(vm.tr(.quickActions)) {
                Button {
                    vm.createInstantUntitledTab()
                } label: {
                    Label(vm.tr(.newDocument), systemImage: "doc.badge.plus")
                }
                .buttonStyle(.borderless)

                Button {
                    vm.showNewDocumentSheet = true
                } label: {
                    Label(vm.tr(.newFromTemplateMenu), systemImage: "doc.text.fill.viewfinder")
                }
                .buttonStyle(.borderless)

                Button {
                    vm.openDocumentWithPanel()
                } label: {
                    Label(vm.tr(.openFile), systemImage: "folder")
                }
                .buttonStyle(.borderless)

                Button {
                    vm.mountProjectFolderWithPanel()
                } label: {
                    Label(vm.tr(.mountFolder), systemImage: "folder.badge.gearshape")
                }
                .buttonStyle(.borderless)
            }
        }
        .listStyle(.sidebar)
    }

    private var sidebarDiskBrowserTree: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(vm.mountedFolderURL?.lastPathComponent ?? vm.tr(.diskBrowser))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                if vm.mountedFolderURL != nil {
                    Button {
                        vm.reloadDiskBrowserTree()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.borderless)
                    .controlSize(.small)
                    .help(vm.tr(.refresh))
                }
                Button {
                    vm.mountProjectFolderWithPanel()
                } label: {
                    Image(systemName: "folder.badge.plus")
                }
                .buttonStyle(.borderless)
                .controlSize(.small)
                .help(vm.tr(.mountFolder))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            Divider()

            if vm.diskBrowserNodes.isEmpty {
                ContentUnavailableView {
                    Label(
                        vm.tr(.diskBrowser),
                        systemImage: vm.mountedFolderURL == nil ? "folder.badge.gearshape" : "folder"
                    )
                } description: {
                    Text(vm.mountedFolderURL == nil ? vm.tr(.mountFolderEmptyHint) : vm.tr(.emptyFolderNoFiles))
                } actions: {
                    Button(vm.mountedFolderURL == nil ? vm.tr(.mountFolder) : vm.tr(.chooseAnotherFolder)) {
                        vm.mountProjectFolderWithPanel()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.diskBrowserNodes, children: \.children) { node in
                    if node.isDirectory {
                        Label(node.name, systemImage: "folder.fill")
                            .font(.system(size: 12))
                            .lineLimit(1)
                    } else {
                        Button {
                            vm.openFile(at: node.url)
                        } label: {
                            Label(node.name, systemImage: SyntaxLanguage.fromFileName(node.name).sfSymbolName)
                                .font(.system(size: 12))
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.sidebar)
            }
        }
    }

    private var sidebarFunctionOutline: some View {
        let filtered = outlineFilterQuery.trimmingCharacters(in: .whitespaces).isEmpty
            ? vm.focusedSymbols
            : vm.focusedSymbols.filter {
                $0.name.localizedCaseInsensitiveContains(outlineFilterQuery) ||
                $0.signature.localizedCaseInsensitiveContains(outlineFilterQuery) ||
                $0.kind.badge.localizedCaseInsensitiveContains(outlineFilterQuery)
            }

        return VStack(spacing: 0) {
            HStack(spacing: 6) {
                TextField(vm.tr(.filterFunctionsPlaceholder), text: $outlineFilterQuery)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.small)
                if !outlineFilterQuery.isEmpty {
                    Button {
                        outlineFilterQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .controlSize(.small)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

            Divider()

            if filtered.isEmpty {
                ContentUnavailableView(
                    vm.tr(.noFunctionsFound),
                    systemImage: "function"
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filtered) { sym in
                    Button {
                        vm.jumpToSymbol(sym)
                    } label: {
                        HStack(spacing: 8) {
                            Text(sym.kind.badge)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(symbolBadgeColor(sym.kind))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(
                                    symbolBadgeColor(sym.kind).opacity(0.14),
                                    in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                                )
                            VStack(alignment: .leading, spacing: 1) {
                                Text(sym.name)
                                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                                    .lineLimit(1)
                                Text(sym.signature)
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Text("Ln \(sym.lineNumber)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.sidebar)
            }
        }
    }

    private var sidebarClippingsQuickList: some View {
        List {
            Section {
                Button {
                    vm.showClippingsSheet = true
                } label: {
                    Label(vm.tr(.manageAndCreateClippings), systemImage: "slider.horizontal.3")
                }
                .buttonStyle(.borderless)
                .controlSize(.small)
            }
            Section(vm.tr(.clippings)) {
                ForEach(vm.allClippings) { clip in
                    Button {
                        vm.insertClipping(clip)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(clip.name)
                                    .font(.system(size: 12, weight: .medium))
                                    .lineLimit(1)
                                Spacer()
                                Text(clip.triggerPrefix)
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Text(clip.description)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.sidebar)
    }

    private var sidebarDiagnosticsList: some View {
        VStack(spacing: 0) {
            if vm.focusedDiagnostics.contains(where: { $0.quickFixTarget != nil }) {
                HStack {
                    Spacer()
                    Button {
                        vm.applyAllQuickFixes()
                    } label: {
                        Label(vm.tr(.quickFixAll), systemImage: "wand.and.stars")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                Divider()
            }

            if vm.focusedDiagnostics.isEmpty {
                ContentUnavailableView(
                    vm.tr(.cleanScript),
                    systemImage: "checkmark.shield.fill",
                    description: Text(vm.tr(.cleanScriptDetail))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.focusedDiagnostics) { diag in
                    VStack(alignment: .leading, spacing: 4) {
                        Button {
                            vm.jumpToDiagnostic(diag)
                        } label: {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: diagnosticIcon(diag.severity))
                                    .foregroundStyle(diagnosticColor(diag.severity))
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(diag.ruleId)
                                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        Spacer()
                                        Text("Ln \(diag.lineNumber):\(diag.column)")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                    Text(diag.message)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if let fixLabel = diag.quickFixLabel {
                            Button(fixLabel) {
                                vm.applyQuickFix(diag)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .listStyle(.sidebar)
            }
        }
    }

    // MARK: - Native macOS Window Toolbar Controls

    private var toolbarFunctionNavigatorMenu: some View {
        Menu {
            if vm.focusedSymbols.isEmpty {
                Text(vm.tr(.noFunctionsFound))
            } else {
                ForEach(vm.focusedSymbols) { sym in
                    Button {
                        vm.jumpToSymbol(sym)
                    } label: {
                        Text("[\(sym.kind.badge)]  \(sym.signature)   — Ln \(sym.lineNumber)")
                    }
                }
                Divider()
                Button(vm.tr(.showInSidebarOutline)) {
                    vm.revealSidebar(section: .functionOutline)
                }
            }
        } label: {
            Label("\(vm.focusedSymbols.count)", systemImage: "function")
        }
        .help("\(vm.tr(.functionNavigator)) (\(vm.focusedSymbols.count))")
    }

    @ViewBuilder
    private var toolbarWorkbenchButtons: some View {
        Button {
            vm.createInstantUntitledTab()
        } label: {
            Label(vm.tr(.newDocument), systemImage: "doc.badge.plus")
        }
        .help("\(vm.tr(.newDocument)) (⌘N)")

        Button {
            vm.openDocumentWithPanel()
        } label: {
            Label(vm.tr(.openFile), systemImage: "folder")
        }
        .help("\(vm.tr(.openFile)) (⌘O)")

        Button {
            _ = vm.saveFocusedDocument()
        } label: {
            Label(vm.tr(.save), systemImage: "square.and.arrow.down")
        }
        .help("\(vm.tr(.save)) (⌘S)")

        Button {
            if vm.showInlineFindBar {
                vm.closeInlineFindBar()
            } else {
                vm.openInlineFindBar(withReplace: false)
            }
        } label: {
            Label(vm.tr(.findReplace), systemImage: "magnifyingglass")
                .foregroundStyle(vm.showInlineFindBar ? Color.accentColor : Color.primary)
        }
        .help("\(vm.tr(.inlineFindBarMenu)) (⌘F • ⌥⌘F \(vm.tr(.advancedFindSheetMenu)))")

        Button {
            vm.softWrap.toggle()
        } label: {
            Label(vm.tr(.toggleWordWrapToolbar), systemImage: "text.word.spacing")
                .foregroundStyle(vm.softWrap ? Color.accentColor : Color.primary)
        }
        .help("\(vm.tr(.softWrap)) (⌥Z)")

        Button {
            vm.showInvisibles.toggle()
        } label: {
            Label(vm.tr(.toggleShowSymbolsToolbar), systemImage: "paragraphsign")
                .foregroundStyle(vm.showInvisibles ? Color.accentColor : Color.primary)
        }
        .help(vm.tr(.toggleShowSymbolsToolbar))

        Button {
            vm.showDocumentMap.toggle()
        } label: {
            Label(vm.tr(.documentMapMenu), systemImage: "sidebar.squares.right")
                .foregroundStyle(vm.showDocumentMap ? Color.accentColor : Color.primary)
        }
        .help("\(vm.tr(.documentMapMenu)) (⌃⇧M)")

        Button {
            vm.showMacroSheet = true
        } label: {
            Label(vm.tr(.menuMacro), systemImage: vm.isRecordingMacro ? "record.circle.fill" : "play.square.stack")
                .foregroundStyle(vm.isRecordingMacro ? Color.red : Color.primary)
        }
        .help(vm.tr(.macroSheetTitle))

        Button {
            vm.showTextFactorySheet = true
        } label: {
            Label(vm.tr(.textFactory), systemImage: "wand.and.stars")
        }
        .help("\(vm.tr(.textFactory)) (⇧⌘T)")

        Button {
            vm.openDiffTool()
        } label: {
            Label(vm.tr(.compareDiff), systemImage: "arrow.left.arrow.right.square")
        }
        .help("\(vm.tr(.compareDiff)) (⌃⌘D)")

        if isPowerShellContextActive {
            Button {
                if vm.isScriptRunning {
                    vm.cancelRunningScript()
                } else {
                    vm.runActiveScript()
                }
            } label: {
                Label(
                    vm.isScriptRunning ? vm.tr(.stopRunningScript) : vm.tr(.runPowerShellScript),
                    systemImage: vm.isScriptRunning ? "stop.fill" : "play.fill"
                )
                .foregroundStyle(vm.isScriptRunning ? Color.red : Color.green)
            }
            .help(vm.isScriptRunning ? vm.tr(.stopRunningScript) : "\(vm.tr(.runPowerShellScript)) (⌘R)")

            Button {
                vm.showDiagnosticsSheet = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: vm.focusedDiagnostics.isEmpty ? "checkmark.shield" : "exclamationmark.shield.fill")
                        .foregroundStyle(vm.focusedDiagnostics.isEmpty ? Color.green : Color.orange)
                    if !vm.focusedDiagnostics.isEmpty {
                        Text("\(vm.focusedDiagnostics.count)")
                            .font(.caption2.monospacedDigit().weight(.bold))
                    }
                }
            }
            .help(vm.tr(.diagnostics))
        }

        Button {
            vm.showCommandPalette.toggle()
        } label: {
            Label(vm.tr(.commandPalette), systemImage: "command.square")
        }
        .help("\(vm.tr(.commandPalette)) (⇧⌘P)")
    }

    // MARK: - Native macOS Document Tab Bar (Safari / Xcode / BBEdit Flush Tab Strip)

    private var nativeDocumentTabBar: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(vm.documents) { doc in
                        nativeDocumentTabItem(for: doc)
                        Divider()
                            .frame(height: 20)
                    }
                }
            }

            Divider()
                .frame(height: 20)

            Button {
                vm.createInstantUntitledTab()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .medium))
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.accessoryBar)
            .padding(.horizontal, 4)
            .help("\(vm.tr(.newDocument)) (⌘N)")
        }
        .frame(height: 31)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    private func nativeDocumentTabItem(for doc: EditorDocument) -> some View {
        let isFocused = (doc.id == vm.focusedDocumentId)
        let isRenaming = (vm.renamingDocumentId == doc.id)

        return HStack(spacing: 6) {
            if let tagColor = doc.tabColorTag.swiftUIColor {
                Circle()
                    .fill(tagColor)
                    .frame(width: 7, height: 7)
            }
            if doc.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.accentColor)
            }
            Image(systemName: doc.remoteLocation != nil ? "network" : (doc.isScratchpad ? "note.text" : doc.language.sfSymbolName))
                .font(.system(size: 11))
                .foregroundStyle(isFocused ? Color.accentColor : Color.secondary)

            if isRenaming {
                HStack(spacing: 2) {
                    TextField("Filename", text: $vm.renameDraftStem)
                        .textFieldStyle(.roundedBorder)
                        .controlSize(.small)
                        .font(.system(size: 12))
                        .frame(minWidth: 80, maxWidth: 160)
                        .focused($renameFieldFocused)
                        .onSubmit { vm.commitRenamingDocument() }
                        .onExitCommand { vm.cancelRenamingDocument() }
                        .onAppear { renameFieldFocused = true }
                    let ext = (doc.title as NSString).pathExtension
                    if !ext.isEmpty {
                        Text(".\(ext)")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                Text(doc.title)
                    .font(.system(size: 12, weight: isFocused ? .medium : .regular))
                    .foregroundStyle(isFocused ? .primary : .secondary)
                    .lineLimit(1)
            }

            if doc.isReadOnly {
                Image(systemName: "lock.fill")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.orange)
                    .help(vm.tr(.readOnlyMode))
            }

            if doc.isDirty {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 6, height: 6)
            }

            if !doc.isScratchpad && !doc.isPinned {
                Button {
                    vm.closeDocument(id: doc.id)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 15, height: 15)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("\(vm.tr(.closeActiveTab)) (⌘W)")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 31)
        .background(isFocused ? Color(nsColor: .controlBackgroundColor) : Color.clear)
        .overlay(alignment: .top) {
            if let tagColor = doc.tabColorTag.swiftUIColor {
                Rectangle()
                    .fill(tagColor.opacity(0.85))
                    .frame(height: 2)
            }
        }
        .overlay(alignment: .bottom) {
            if isFocused {
                Rectangle()
                    .fill(Color.accentColor)
                    .frame(height: 2)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            let now = ProcessInfo.processInfo.systemUptime
            let isDoubleClick = (lastTabClickId == doc.id) && ((now - lastTabClickTime) <= NSEvent.doubleClickInterval)
            lastTabClickId = doc.id
            lastTabClickTime = now
            if vm.focusedDocumentId != doc.id {
                vm.selectTab(doc.id)
            }
            if isDoubleClick && !doc.isScratchpad {
                vm.beginRenamingDocument(id: doc.id)
            }
        }
        .contextMenu {
            Button(vm.tr(.save)) { _ = vm.saveDocument(id: doc.id) }
            Button(vm.tr(.saveAs)) { _ = vm.saveDocumentAs(id: doc.id) }
            Button(doc.isReadOnly ? "\(vm.tr(.readOnlyMode)) ✓" : vm.tr(.readOnlyMode)) {
                vm.toggleReadOnly(documentId: doc.id)
            }
            if !doc.isScratchpad {
                Button(doc.isPinned ? vm.tr(.unpinTab) : vm.tr(.pinTab)) {
                    vm.togglePinTab(documentId: doc.id)
                }
                Menu(vm.tr(.tabColorMenu)) {
                    ForEach(TabColorTag.allCases) { tag in
                        Button(tag.localizedLabel(in: vm.appLanguage)) {
                            vm.setTabColorTag(documentId: doc.id, tag: tag)
                        }
                    }
                }
                Button(vm.tr(.renameTab)) { vm.beginRenamingDocument(id: doc.id) }
                Divider()
                Button(vm.tr(.openInSecondarySplit)) {
                    vm.secondaryDocumentId = doc.id
                    if vm.splitMode == .none { vm.splitMode = .vertical }
                    vm.refreshActiveAnalysisImmediate()
                }
                Divider()
                Button(vm.tr(.closeOtherTabs)) { vm.closeOtherDocuments(keepingId: doc.id) }
                if !doc.isPinned {
                    Button(vm.tr(.closeActiveTab), role: .destructive) { vm.closeDocument(id: doc.id) }
                }
            }
        }
    }

    // MARK: - Split-Capable Native AppKit NSTextView Code Editor Canvas

    @ViewBuilder
    private var editorSplitWorkspace: some View {
        let openIds = Set(vm.documents.map(\.id))
        switch vm.splitMode {
        case .none:
            if let doc = vm.primaryDocument {
                primaryEditorPane(doc: doc, openIds: openIds)
            }
        case .vertical:
            HSplitView {
                if let pDoc = vm.primaryDocument {
                    primaryEditorPane(doc: pDoc, openIds: openIds)
                        .frame(minWidth: 260)
                }
                if let sDoc = vm.secondaryDocument {
                    secondaryEditorPane(doc: sDoc, openIds: openIds)
                        .frame(minWidth: 260)
                }
            }
        case .horizontal:
            VSplitView {
                if let pDoc = vm.primaryDocument {
                    primaryEditorPane(doc: pDoc, openIds: openIds)
                        .frame(minHeight: 160)
                }
                if let sDoc = vm.secondaryDocument {
                    secondaryEditorPane(doc: sDoc, openIds: openIds)
                        .frame(minHeight: 160)
                }
            }
        }
    }

    private func primaryEditorPane(doc: EditorDocument, openIds: Set<String>) -> some View {
        let canGrid = StructuredDataGridEngine.canInspectAsGrid(document: doc)
        let isGridActive = vm.isGridModeActive(for: doc.id)
        let canPreview = MarkdownPreviewRenderer.canPreviewDocument(doc)

        return VStack(spacing: 0) {
            if vm.splitMode != .none {
                splitPaneHeaderBar(doc: doc, isSecondary: false, isFocused: !vm.isSecondaryPaneFocused)
                Divider()
            }
            if canGrid || canPreview || doc.remoteLocation != nil {
                contextualDocumentInspectorBar(doc: doc, canGrid: canGrid, isGridActive: isGridActive, canPreview: canPreview)
                Divider()
            }

            if isGridActive {
                StructuredDataGridView(
                    document: doc,
                    language: vm.appLanguage,
                    onUpdateContent: { updatedText in
                        vm.updateDocumentContent(
                            id: doc.id,
                            newContent: updatedText,
                            selectionRange: NSRange(location: 0, length: 0)
                        )
                    },
                    onExitGrid: {
                        vm.toggleDataGridMode()
                    }
                )
            } else if vm.showLiveMarkdownPreview && canPreview {
                HSplitView {
                    primaryCodeCanvas(doc: doc, openIds: openIds)
                        .frame(minWidth: 260)
                    LiveWebPreviewPane(
                        html: MarkdownPreviewRenderer.renderHTML(
                            from: doc.content,
                            language: doc.language,
                            fileName: doc.title,
                            isDarkTheme: vm.themeMode != .light,
                            isOledBlack: vm.themeMode == .oledPitchBlack
                        )
                    )
                    .frame(minWidth: 260)
                }
            } else {
                primaryCodeCanvas(doc: doc, openIds: openIds)
            }
        }
    }

    private func primaryCodeCanvas(doc: EditorDocument, openIds: Set<String>) -> some View {
        HStack(spacing: 0) {
            MacCodeEditorView(
                document: doc,
                openDocumentIds: openIds,
                astSymbols: vm.primarySymbols,
                foldRegions: vm.primaryFolds,
                diagnostics: vm.primaryDiagnostics,
                gutterChangesByLine: vm.primaryGutterChanges,
                themeMode: vm.themeMode,
                fontSize: vm.fontSize,
                tabWidth: vm.tabWidth,
                softWrap: vm.softWrap,
                showLineNumbers: vm.showLineNumbers,
                showInvisibles: vm.showInvisibles,
                showPageGuides: vm.showPageGuides,
                highlightCurrentLine: vm.highlightCurrentLine,
                scrollJumpRequest: vm.scrollJumpRequest,
                onContentChange: { text, range in
                    vm.updateDocumentContent(id: doc.id, newContent: text, selectionRange: range)
                },
                onSelectionChange: { range in
                    vm.updateDocumentSelection(id: doc.id, selectionRange: range)
                },
                onToggleFold: { line in
                    vm.toggleFold(documentId: doc.id, startLine: line)
                },
                onToggleBookmark: { oneBasedLine in
                    vm.toggleBookmark(documentId: doc.id, oneBasedLine: oneBasedLine)
                },
                onMultiRangesChange: { ranges in
                    vm.updateColumnSpecFromMultiRanges(documentId: doc.id, ranges: ranges)
                },
                onScrollViewportChange: { topFrac, spanFrac in
                    vm.primaryScrollTopFraction = topFrac
                    vm.primaryScrollViewportSpan = spanFrac
                },
                onFocusGained: {
                    if vm.isSecondaryPaneFocused {
                        vm.isSecondaryPaneFocused = false
                    }
                }
            )
            if vm.showDocumentMap {
                Divider()
                DocumentMapMinimapView(
                    document: doc,
                    matches: vm.focusedDocumentId == doc.id ? vm.documentMatches : [],
                    gutterChangesByLine: vm.primaryGutterChanges,
                    scrollTopFraction: vm.primaryScrollTopFraction,
                    scrollViewportSpan: vm.primaryScrollViewportSpan,
                    isDark: vm.themeMode != .light,
                    onJumpToFraction: { frac in
                        vm.jumpFocusedDocumentToFraction(frac, inSecondaryPane: false)
                    }
                )
            }
        }
    }

    private func contextualDocumentInspectorBar(
        doc: EditorDocument,
        canGrid: Bool,
        isGridActive: Bool,
        canPreview: Bool
    ) -> some View {
        HStack(spacing: 8) {
            if let remote = doc.remoteLocation {
                Image(systemName: "network")
                    .font(.caption)
                    .foregroundStyle(Color.accentColor)
                Text(remote.displayBadge)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if canGrid {
                if isGridActive {
                    Button {
                        vm.toggleDataGridMode()
                    } label: {
                        Label(vm.tr(.switchToCodeBtn), systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                } else {
                    Button {
                        vm.toggleDataGridMode()
                    } label: {
                        Label(vm.tr(.openDataGridBtn), systemImage: "tablecells")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            if canPreview {
                if vm.showLiveMarkdownPreview {
                    Button {
                        vm.toggleLiveMarkdownPreview()
                    } label: {
                        Label(vm.tr(.hidePreviewBtn), systemImage: "doc.richtext")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                } else {
                    Button {
                        vm.toggleLiveMarkdownPreview()
                    } label: {
                        Label(vm.tr(.livePreviewBtn), systemImage: "doc.richtext")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(.bar)
    }

    private func secondaryEditorPane(doc: EditorDocument, openIds: Set<String>) -> some View {
        VStack(spacing: 0) {
            splitPaneHeaderBar(doc: doc, isSecondary: true, isFocused: vm.isSecondaryPaneFocused)
            Divider()
            MacCodeEditorView(
                document: doc,
                openDocumentIds: openIds,
                astSymbols: vm.secondarySymbols,
                foldRegions: vm.secondaryFolds,
                diagnostics: vm.secondaryDiagnostics,
                gutterChangesByLine: vm.secondaryGutterChanges,
                themeMode: vm.themeMode,
                fontSize: vm.fontSize,
                tabWidth: vm.tabWidth,
                softWrap: vm.softWrap,
                showLineNumbers: vm.showLineNumbers,
                showInvisibles: vm.showInvisibles,
                showPageGuides: vm.showPageGuides,
                highlightCurrentLine: vm.highlightCurrentLine,
                scrollJumpRequest: vm.scrollJumpRequest,
                onContentChange: { text, range in
                    vm.updateDocumentContent(id: doc.id, newContent: text, selectionRange: range)
                },
                onSelectionChange: { range in
                    vm.updateDocumentSelection(id: doc.id, selectionRange: range)
                },
                onToggleFold: { line in
                    vm.toggleFold(documentId: doc.id, startLine: line)
                },
                onToggleBookmark: { oneBasedLine in
                    vm.toggleBookmark(documentId: doc.id, oneBasedLine: oneBasedLine)
                },
                onMultiRangesChange: { ranges in
                    vm.updateColumnSpecFromMultiRanges(documentId: doc.id, ranges: ranges)
                },
                onFocusGained: {
                    if !vm.isSecondaryPaneFocused {
                        vm.isSecondaryPaneFocused = true
                    }
                }
            )
        }
    }

    private func splitPaneHeaderBar(doc: EditorDocument, isSecondary: Bool, isFocused: Bool) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isFocused ? Color.accentColor : Color.secondary.opacity(0.35))
                .frame(width: 7, height: 7)
            Picker("", selection: isSecondary ? $vm.secondaryDocumentId : $vm.activeDocumentId) {
                ForEach(vm.documents) { d in
                    Text(d.title).tag(d.id)
                }
            }
            .labelsHidden()
            .controlSize(.small)
            .frame(maxWidth: 220)
            .onChange(of: vm.secondaryDocumentId) { _, _ in vm.refreshActiveAnalysisImmediate() }
            .onChange(of: vm.activeDocumentId) { _, _ in vm.refreshActiveAnalysisImmediate() }

            Spacer()
            let (ln, col) = doc.cursorLineAndColumn()
            Text(vm.trf(.cursorLnColFormat, ln, col))
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(.bar)
    }

    // MARK: - Native macOS Accessory Bottom Status Bar (Xcode / BBEdit Style)

    private var nativeBottomStatusBar: some View {
        let doc = vm.focusedDocument
        let (ln, col) = doc?.cursorLineAndColumn() ?? (1, 1)
        let sel = doc?.selectionStats() ?? SelectionStats(hasSelection: false, charCount: 0, wordCount: 0, lineCount: 0)
        let hasUpdate: Bool = {
            if case .updateAvailable = updateManager.state { return true }
            if case .readyToRelaunch = updateManager.state { return true }
            return false
        }()

        return HStack(spacing: 8) {
            // Bottom-Left Version Control (opens Software Update Center)
            Button {
                updateManager.openSoftwareUpdateCenter()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: hasUpdate ? "arrow.down.circle.fill" : "info.circle")
                        .foregroundStyle(hasUpdate ? Color.green : Color.secondary)
                    Text("v\(MacAutoUpdateEngine.currentAppVersion)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                    if hasUpdate {
                        Text(vm.tr(.updateBadge))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.green)
                    }
                }
            }
            .buttonStyle(.accessoryBar)
            .controlSize(.small)
            .help(vm.tr(.checkForUpdates))

            if let git = vm.gitStatusSummary {
                Divider().frame(height: 12)
                Menu {
                    Button(vm.tr(.gitCompareWithHead)) {
                        vm.compareFocusedFileWithGitHead()
                    }
                    Button(vm.tr(.gitStageActiveFile)) {
                        vm.stageFocusedFileInGit()
                    }
                    Divider()
                    Button(vm.tr(.gitRevertActiveFile), role: .destructive) {
                        vm.revertFocusedFileToBaseline()
                    }
                    Divider()
                    Button(vm.tr(.gitRefreshStatus)) {
                        vm.refreshGitContextIfNeeded(force: true)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.branch")
                            .foregroundStyle(git.modifiedFileCount > 0 ? Color.orange : Color.secondary)
                        Text(git.branchName)
                            .font(.system(size: 11, design: .monospaced))
                        if git.modifiedFileCount > 0 {
                            Text("(\(git.modifiedFileCount))")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.orange)
                        }
                    }
                }
                .menuStyle(.borderlessButton)
                .controlSize(.small)
                .fixedSize()
                .help("\(vm.tr(.gitWorkbenchMenu)): \(git.branchName)")
            }

            Divider().frame(height: 12)

            // Cursor Ln:Col & Native Popover
            Button {
                goToLineInput = "\(ln)"
                vm.showGoToLinePopover.toggle()
            } label: {
                Text(vm.trf(.cursorLnColFormat, ln, col))
                    .font(.system(size: 11, design: .monospaced))
            }
            .buttonStyle(.accessoryBar)
            .controlSize(.small)
            .onChange(of: vm.showGoToLinePopover) { _, isShown in
                if isShown {
                    goToLineInput = "\(ln)"
                }
            }
            .popover(isPresented: $vm.showGoToLinePopover, arrowEdge: .top) {
                HStack(spacing: 8) {
                    Text(vm.tr(.goToLine))
                        .font(.caption.weight(.semibold))
                    TextField("1..\(doc?.lineCount ?? 1)", text: $goToLineInput)
                        .textFieldStyle(.roundedBorder)
                        .controlSize(.small)
                        .frame(width: 80)
                        .focused($goToLineFocused)
                        .onAppear { goToLineFocused = true }
                        .onSubmit {
                            if let target = Int(goToLineInput.trimmingCharacters(in: .whitespaces)) {
                                vm.jumpToLine(target)
                            }
                            vm.showGoToLinePopover = false
                        }
                    Button(vm.tr(.go)) {
                        if let target = Int(goToLineInput.trimmingCharacters(in: .whitespaces)) {
                            vm.jumpToLine(target)
                        }
                        vm.showGoToLinePopover = false
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .padding(10)
            }

            // Selection / Document Counts
            if sel.hasSelection {
                Text(vm.trf(.selectionStatsFormat, sel.charCount, sel.lineCount))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(Color.accentColor)
            } else if let doc {
                Text(vm.trf(.documentStatsFormat, doc.lineCount, doc.wordCount, doc.charCount))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if vm.isRecordingMacro {
                Button {
                    vm.stopMacroRecording()
                } label: {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 7, height: 7)
                        Text("\(vm.tr(.macroRecordingBadge)) (\(vm.recordedMacroActions.count))")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.red)
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help(vm.tr(.stopRecordingMacro))
            }

            if let doc, doc.isReadOnly {
                Button {
                    vm.toggleReadOnly(documentId: doc.id)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.orange)
                        Text(vm.tr(.readOnlyMode))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.orange)
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help(vm.tr(.readOnlyMode))
            }

            // Bookmarks Jump Button
            if let doc, !doc.bookmarkedLines.isEmpty {
                Button {
                    vm.jumpToNextBookmark(forward: true)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "bookmark.fill")
                            .foregroundStyle(Color.accentColor)
                        Text("\(doc.bookmarkedLines.count)")
                            .font(.system(size: 11, design: .monospaced))
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help("\(vm.tr(.nextBookmark)) (F2)")
            }

            // Huge-File Fast Viewport Label
            if doc?.isLargeFileMode == true {
                Label(vm.tr(.fastViewport), systemImage: "bolt.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.orange)
            }

            // Live Log Tail Toggle
            if doc?.fileURL != nil {
                Button {
                    vm.toggleLiveTailOnFocusedDocument()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .foregroundStyle(doc?.isLiveTailing == true ? Color.green : Color.secondary)
                        Text(doc?.isLiveTailing == true ? vm.tr(.liveTailActive) : vm.tr(.liveTailIdle))
                            .font(.system(size: 11))
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help("\(vm.tr(.toggleLiveTailMenu)) (⌃⌘L)")
            }

            // Script Output Drawer Toggle (Context-aware for script languages or active output)
            if doc?.language == .powershell || doc?.language == .shellBash || doc?.language == .python || vm.showRunnerDrawer || vm.lastExecutionResult != nil {
                Button {
                    withAnimation(.snappy(duration: 0.18)) {
                        vm.showRunnerDrawer.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "terminal")
                            .foregroundStyle(vm.showRunnerDrawer ? Color.accentColor : Color.secondary)
                        Text(vm.tr(.outputPill))
                            .font(.system(size: 11))
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help("\(vm.tr(.showOutputDrawer)) (⌃⌘Y)")
            }

            // PSScriptAnalyzer Status
            if doc?.language == .powershell {
                Button {
                    vm.showDiagnosticsSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(!vm.liveScriptAnalyzer ? Color.secondary : (vm.focusedDiagnostics.isEmpty ? Color.green : Color.orange))
                            .frame(width: 6, height: 6)
                        Text(
                            !vm.liveScriptAnalyzer
                                ? vm.tr(.linterOff)
                                : (vm.focusedDiagnostics.isEmpty ? vm.tr(.cleanScript) : vm.trf(.issuesCountFormat, vm.focusedDiagnostics.count))
                        )
                        .font(.system(size: 11))
                    }
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
            }

            Divider().frame(height: 12)

            // Native 6-Language Switcher Menu (EN / DE / ES / IT / FR / GR)
            Menu {
                ForEach(AppLanguage.allCases) { lang in
                    Button {
                        vm.appLanguage = lang
                    } label: {
                        HStack {
                            Text(lang.localizedDisplayName(in: vm.appLanguage))
                            if lang == vm.appLanguage { Image(systemName: "checkmark") }
                        }
                    }
                }
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "globe")
                    Text(AppLanguage.fromCode(vm.appLanguage.resolvedCode).shortBadge)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                }
            }
            .menuStyle(.borderlessButton)
            .controlSize(.small)
            .fixedSize()
            .help(vm.tr(.interfaceLanguage))

            if let doc {
                Divider().frame(height: 12)

                // Syntax Language Menu
                Menu {
                    ForEach(SyntaxLanguage.allCases) { lang in
                        Button {
                            vm.setFocusedLanguage(lang)
                        } label: {
                            HStack {
                                Text("\(lang.displayName) (.\(lang.primaryExtension))")
                                if lang == doc.language { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    Text(doc.language.displayName)
                        .font(.system(size: 11))
                }
                .menuStyle(.borderlessButton)
                .controlSize(.small)
                .fixedSize()

                Divider().frame(height: 12)

                // Encoding Menu
                Menu {
                    ForEach(DocumentEncoding.allCases) { enc in
                        Button {
                            vm.setFocusedEncoding(enc)
                        } label: {
                            HStack {
                                Text(enc.displayName)
                                if enc == doc.encoding { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    Text(doc.encoding.displayName)
                        .font(.system(size: 11))
                }
                .menuStyle(.borderlessButton)
                .controlSize(.small)
                .fixedSize()

                Divider().frame(height: 12)

                // Line Ending Menu
                Menu {
                    ForEach(LineEnding.allCases) { le in
                        Button {
                            vm.setFocusedLineEnding(le)
                        } label: {
                            HStack {
                                Text(le.displayName)
                                if le == doc.lineEnding { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    Text(doc.lineEnding.badge)
                        .font(.system(size: 11, design: .monospaced))
                }
                .menuStyle(.borderlessButton)
                .controlSize(.small)
                .fixedSize()
            }

            Divider().frame(height: 12)

            // Native Accessory Bar Zoom Controls
            HStack(spacing: 2) {
                Button { vm.zoomOut() } label: { Image(systemName: "minus") }
                    .buttonStyle(.accessoryBar)
                    .controlSize(.small)
                    .help(vm.tr(.zoomOut))
                Button { vm.zoomReset() } label: {
                    Text("\(Int(round((vm.fontSize / 13.5) * 100)))%")
                        .font(.system(size: 11, design: .monospaced))
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help(vm.tr(.actualSize100))
                Button { vm.zoomIn() } label: { Image(systemName: "plus") }
                    .buttonStyle(.accessoryBar)
                    .controlSize(.small)
                    .help(vm.tr(.zoomIn))
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 26)
        .background(.bar)
    }

    private func diagnosticIcon(_ severity: DiagnosticSeverity) -> String {
        switch severity {
        case .error: return "xmark.octagon.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }

    private func diagnosticColor(_ severity: DiagnosticSeverity) -> Color {
        switch severity {
        case .error: return .red
        case .warning: return .orange
        case .info: return .cyan
        }
    }

    // MARK: - External Disk Modification Conflict Banner & PowerShell Runner Drawer

    private func externalDiskConflictBanner(for doc: EditorDocument) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.arrow.trianglehead.2.clockwise.rotate.90")
                .foregroundStyle(.orange)
            Text(vm.trf(.externalDiskModifiedFormat, doc.title))
                .font(.caption.weight(.medium))
            Spacer()
            Button(vm.tr(.reloadFromDisk)) {
                vm.reloadFocusedDocumentFromDisk()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            Button(vm.tr(.keepMyEdits)) {
                vm.dismissExternalModificationWarning(id: doc.id)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.10))
    }

    private var scriptRunnerBottomDrawer: some View {
        let allLines = vm.lastExecutionResult?.lines ?? []
        let filteredLines = vm.runnerStreamFilter == nil
            ? allLines
            : allLines.filter { $0.stream == vm.runnerStreamFilter }

        return VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: vm.isScriptRunning ? "rays" : "terminal.fill")
                    .foregroundStyle(vm.isScriptRunning ? .orange : Color.accentColor)
                Text(vm.tr(.runnerDrawerTitle))
                    .font(.system(size: 12, weight: .semibold))
                if let res = vm.lastExecutionResult {
                    Text("• \(res.engineDescription) • \(res.durationMs) ms • exit \(res.exitCode)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(res.succeeded ? Color.secondary : Color.red)
                        .lineLimit(1)
                }
                Spacer()

                Picker("", selection: $vm.runnerStreamFilter) {
                    Text(vm.tr(.streamAll)).tag(ScriptOutputStreamKind?.none)
                    Text(vm.tr(.streamOut)).tag(ScriptOutputStreamKind?.some(.stdout))
                    Text(vm.tr(.streamWarn)).tag(ScriptOutputStreamKind?.some(.warning))
                    Text(vm.tr(.streamErrors)).tag(ScriptOutputStreamKind?.some(.stderr))
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.small)
                .frame(width: 225)

                if vm.isScriptRunning {
                    Button(vm.tr(.stopRunningScript)) {
                        vm.cancelRunningScript()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                } else {
                    Button("\(vm.tr(.runNow)) (⌘R)") {
                        vm.runActiveScript()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)

                    Button("F8") {
                        vm.runSelectionOrCurrentLine()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("⌃↩") {
                        vm.evaluateWorksheetInline()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }

                Button {
                    vm.clearRunnerOutput()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help(vm.tr(.clear))

                Button {
                    vm.showRunnerDrawer = false
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.accessoryBar)
                .controlSize(.small)
                .help(vm.tr(.hideOutputDrawer))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(.bar)

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 3) {
                    if vm.isScriptRunning {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text(vm.tr(.executingScript))
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        .padding(8)
                    } else if filteredLines.isEmpty {
                        Text(vm.tr(.runnerEmptyHint))
                            .font(.system(size: 11.5, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .padding(10)
                    } else {
                        ForEach(filteredLines) { item in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(streamBadge(item.stream))
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(streamColor(item.stream))
                                    .frame(width: 44, alignment: .leading)
                                Text(item.text)
                                    .font(.system(size: 11.5, design: .monospaced))
                                    .foregroundStyle(item.stream == .stderr ? Color.red : Color.primary)
                                    .textSelection(.enabled)
                                Spacer()
                                if let loc = item.location {
                                    Button("Ln \(loc.lineNumber):\(loc.columnNumber) ↗") {
                                        vm.jumpToExecutionOutputLine(item)
                                    }
                                    .font(.caption2.monospacedDigit().weight(.semibold))
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 2)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(height: 165)
            .background(Color(nsColor: .textBackgroundColor))
        }
    }

    private func streamBadge(_ stream: ScriptOutputStreamKind) -> String {
        switch stream {
        case .stdout: return "OUT"
        case .warning: return "WARN"
        case .verbose: return "VERB"
        case .stderr: return "ERR"
        case .info: return "INFO"
        }
    }

    private func streamColor(_ stream: ScriptOutputStreamKind) -> Color {
        switch stream {
        case .stdout: return .secondary
        case .warning: return .orange
        case .verbose: return .cyan
        case .stderr: return .red
        case .info: return .blue
        }
    }
}

private struct OptionalNavigationDocumentModifier: ViewModifier {
    let fileURL: URL?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let fileURL {
            content.navigationDocument(fileURL)
        } else {
            content
        }
    }
}
