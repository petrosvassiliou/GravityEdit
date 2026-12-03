import AppKit
import GravityEditCore
import SwiftUI

// MARK: - 1. New Document Sheet

public struct NewDocumentSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var baseName: String = ""
    @State private var selectedLanguage: SyntaxLanguage = .plainText
    @State private var selectedEncoding: DocumentEncoding = .utf8
    @State private var selectedLineEnding: LineEnding = .lf
    @State private var includeStarterTemplate: Bool = false

    private var previewFileName: String {
        let untitledIndex = vm.documents.filter { !$0.isScratchpad }.count + 1
        let trimmed = baseName.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawStem = trimmed.isEmpty ? "Untitled-\(untitledIndex)" : (trimmed as NSString).deletingPathExtension
        let stem = rawStem.isEmpty ? "Untitled-\(untitledIndex)" : rawStem
        return "\(stem).\(selectedLanguage.primaryExtension)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(vm.tr(.newDocument), systemImage: "doc.badge.plus")
                    .font(.headline)
                Spacer()
                Text(previewFileName)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            Form {
                TextField(vm.tr(.docNameOptionalLabel), text: $baseName)
                Picker("\(vm.tr(.syntaxAndFileType)):", selection: $selectedLanguage) {
                    ForEach(SyntaxLanguage.allCases) { lang in
                        Label("\(lang.displayName) (.\(lang.primaryExtension))", systemImage: lang.sfSymbolName)
                            .tag(lang)
                    }
                }
                .onChange(of: selectedLanguage) { _, newLang in
                    let trimmed = baseName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty && !(trimmed as NSString).pathExtension.isEmpty {
                        baseName = EditorDocument.titleSynchronizedWithLanguage(
                            currentTitle: trimmed,
                            language: newLang
                        )
                    }
                    if newLang == .plainText {
                        includeStarterTemplate = false
                    } else if baseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        includeStarterTemplate = true
                    }
                }
                Picker(vm.tr(.charEncodingLabel), selection: $selectedEncoding) {
                    ForEach(DocumentEncoding.allCases) { enc in
                        Text(enc.displayName).tag(enc)
                    }
                }
                Picker(vm.tr(.lineEndingsLabel), selection: $selectedLineEnding) {
                    ForEach(LineEnding.allCases) { le in
                        Text(le.displayName).tag(le)
                    }
                }
                .pickerStyle(.segmented)
                Toggle(vm.tr(.populateStarterTemplate), isOn: $includeStarterTemplate)
                    .disabled(selectedLanguage == .plainText)
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button(vm.tr(.cancel)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
                Button(vm.trf(.createFileFormat, previewFileName)) {
                    vm.createNewDocument(
                        baseName: baseName,
                        language: selectedLanguage,
                        encoding: selectedEncoding,
                        lineEnding: selectedLineEnding,
                        includeStarterTemplate: includeStarterTemplate
                    )
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 500)
    }
}

// MARK: - 2. PCRE Find & Replace + Multi-File Search + Regex Playground Sheet

public struct FindReplaceSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var activeTab: FindSheetTab = .document
    @FocusState private var findFieldFocused: Bool
    @State private var playgroundSample: String = """
    2026-11-18 09:14:22 [ERROR] Node=SRV-AD01 Code=403 Message="Token expired"
    2026-11-18 09:14:25 [INFO]  Node=SRV-FS02 Code=200 Message="Replication healthy"
    2026-11-18 09:15:01 [ERROR] Node=SRV-SQL1 Code=504 Message="Gateway timeout"
    """

    private var footerSummaryText: String {
        switch activeTab {
        case .document:
            return vm.trf(.matchesInDocumentFormat, vm.documentMatches.count)
        case .openTabs:
            let total = vm.openTabSearchGroups.reduce(0) { $0 + $1.totalMatches }
            return vm.trf(.matchesAcrossOpenTabsFormat, total, vm.openTabSearchGroups.count)
        case .directory:
            let total = vm.multiFileMatches.reduce(0) { $0 + $1.totalMatches }
            return vm.trf(.matchesAcrossFilesFormat, total, vm.multiFileMatches.count)
        case .playground:
            let eval = FindReplaceEngine.evaluatePlayground(sampleText: playgroundSample, options: vm.searchOptions)
            return vm.trf(.playgroundMatchesFormat, eval.matches.count, eval.executionTimeMicros)
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(vm.tr(.findReplaceSheetTitle), systemImage: "magnifyingglass")
                    .font(.headline)
                Spacer()
                Picker("", selection: $activeTab) {
                    ForEach(FindSheetTab.allCases) { tab in
                        Text(tab.localizedTitle(in: vm.appLanguage)).tag(tab)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 520)
            }

            // Native GroupBox for Query & Replacement Controls
            GroupBox {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Text(vm.tr(.findLabel))
                            .frame(width: 84, alignment: .trailing)
                            .font(.caption.weight(.semibold))
                        TextField(vm.tr(.findPlaceholder), text: $vm.searchOptions.query)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(.body, design: .monospaced))
                            .focused($findFieldFocused)
                            .onSubmit { vm.findNextMatch(forward: true) }
                            .onChange(of: vm.searchOptions.query) { _, _ in vm.evaluateDocumentSearch() }
                    }
                    HStack(spacing: 8) {
                        Text(vm.tr(.replaceLabel))
                            .frame(width: 84, alignment: .trailing)
                            .font(.caption.weight(.semibold))
                        TextField(vm.tr(.replacePlaceholder), text: $vm.searchOptions.replacement)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(.body, design: .monospaced))
                    }

                    HStack(spacing: 12) {
                        Toggle(vm.tr(.optGrepRegex), isOn: $vm.searchOptions.grepRegex)
                        Toggle(vm.tr(.optCaseSensitive), isOn: $vm.searchOptions.caseSensitive)
                        Toggle(vm.tr(.optEntireWords), isOn: $vm.searchOptions.matchEntireWords)
                        Toggle(vm.tr(.optMultiLine), isOn: $vm.searchOptions.multiLine)
                        Toggle(vm.tr(.optDotMatchesAll), isOn: $vm.searchOptions.dotMatchesAll)
                        Toggle(vm.tr(.optWrapAround), isOn: $vm.searchOptions.wrapAround)
                        Toggle(vm.tr(.optSelectionOnly), isOn: $vm.searchOptions.searchInSelectionOnly)
                        Spacer()
                    }
                    .toggleStyle(.checkbox)
                    .controlSize(.small)
                    .onChange(of: vm.searchOptions) { _, _ in vm.evaluateDocumentSearch() }
                }
                .padding(6)
            }

            if let err = vm.searchErrorMessage {
                Label(err, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Group {
                switch activeTab {
                case .document:
                    documentSearchTab
                case .openTabs:
                    openTabsSearchTab
                case .directory:
                    multiFileSearchTab
                case .playground:
                    regexPlaygroundTab
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                Text(footerSummaryText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 840, height: 540)
        .onAppear {
            activeTab = vm.findSheetInitialTab
            vm.evaluateDocumentSearch()
            if activeTab == .openTabs {
                vm.runOpenTabsSearch()
            }
            findFieldFocused = true
        }
        .onChange(of: vm.findSheetInitialTab) { _, newTab in
            activeTab = newTab
            if newTab == .openTabs {
                vm.runOpenTabsSearch()
            }
        }
        .onChange(of: activeTab) { _, newTab in
            if newTab == .openTabs {
                vm.runOpenTabsSearch()
            }
        }
    }

    private var documentSearchTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Button(vm.tr(.findPrevious)) { vm.findNextMatch(forward: false) }
                    .buttonStyle(.bordered)
                Button(vm.tr(.findNext)) { vm.findNextMatch(forward: true) }
                    .buttonStyle(.borderedProminent)
                Button(vm.tr(.replaceOne)) { vm.replaceCurrentMatch() }
                    .buttonStyle(.bordered)
                Button(vm.tr(.replaceAll)) { vm.replaceAllInDocument() }
                    .buttonStyle(.bordered)
                Spacer()
                Button {
                    vm.bookmarkMatchingLinesInDocument()
                } label: {
                    Label(vm.tr(.bookmarkMatchingLines), systemImage: "bookmark.fill")
                }
                .buttonStyle(.bordered)

                Menu {
                    Button(vm.tr(.copyBookmarkedLines)) { vm.copyBookmarkedLinesInDocument() }
                    Button(vm.tr(.cutBookmarkedLines)) { vm.cutBookmarkedLinesInDocument() }
                    Button(vm.tr(.deleteBookmarkedLines), role: .destructive) { vm.deleteBookmarkedLinesInDocument() }
                    Button(vm.tr(.keepOnlyBookmarkedLines)) { vm.keepOnlyBookmarkedLinesInDocument() }
                    Divider()
                    Button(vm.tr(.invertBookmarks)) { vm.invertBookmarksInFocusedDocument() }
                    Button(vm.tr(.clearBookmarks)) { vm.clearBookmarksInFocusedDocument() }
                } label: {
                    Label(vm.tr(.bookmarkLinesMenu), systemImage: "bookmark.circle")
                }
                .fixedSize()

                Button(vm.tr(.extractMatchesToNewDoc)) {
                    vm.extractMatchesToNewDocument()
                }
                .buttonStyle(.bordered)
            }

            List(vm.documentMatches) { match in
                Button {
                    vm.jumpToSearchMatch(match)
                } label: {
                    HStack(spacing: 10) {
                        Text("Ln \(match.lineNumber):\(match.columnNumber)")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 78, alignment: .leading)
                        Text(match.linePreview)
                            .font(.system(size: 12, design: .monospaced))
                            .lineLimit(1)
                        Spacer()
                        if !match.captureGroups.isEmpty {
                            Text("\(match.captureGroups.count) grp")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
    }

    private var openTabsSearchTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Button(vm.tr(.searchOpenTabsBtn)) {
                    vm.runOpenTabsSearch()
                }
                .buttonStyle(.borderedProminent)

                Button(vm.tr(.replaceOpenTabsBtn)) {
                    vm.runOpenTabsReplaceAll()
                }
                .buttonStyle(.bordered)
                .disabled(vm.searchOptions.query.isEmpty)

                Spacer()
                Text("\(vm.documents.count) \(vm.tr(.openDocuments))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            List {
                ForEach(vm.openTabSearchGroups) { group in
                    Section {
                        ForEach(group.matches) { match in
                            Button {
                                vm.jumpToOpenTabMatch(documentId: group.documentId, match: match)
                            } label: {
                                HStack(spacing: 10) {
                                    Text("Ln \(match.lineNumber):\(match.columnNumber)")
                                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(Color.accentColor)
                                        .frame(width: 78, alignment: .leading)
                                    Text(match.linePreview)
                                        .font(.system(size: 12, design: .monospaced))
                                        .lineLimit(1)
                                    Spacer()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Image(systemName: group.isReadOnly ? "lock.fill" : "doc.text")
                                .font(.caption)
                            Text(group.documentTitle)
                                .font(.caption.weight(.semibold))
                            Text("(\(group.totalMatches))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
    }

    private var multiFileSearchTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(vm.tr(.folderLabel))
                    .font(.caption.weight(.semibold))
                Text(vm.mountedFolderURL?.path ?? vm.tr(.noFolderMounted))
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Button(vm.tr(.mountFolder)) { vm.mountProjectFolderWithPanel() }
                    .buttonStyle(.bordered)
                TextField("*.ps1;*.swift", text: $vm.searchOptions.fileFilter)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 140)
                Button(vm.tr(.searchFiles)) {
                    vm.showMultiFileReplacePreview = false
                    vm.runMultiFileSearch()
                }
                .buttonStyle(.borderedProminent)

                Button(vm.tr(.previewReplace)) {
                    vm.previewMultiFileReplace()
                }
                .buttonStyle(.bordered)
                .disabled(vm.searchOptions.query.isEmpty || vm.mountedFolderURL == nil)

                if vm.showMultiFileReplacePreview {
                    Button(vm.trf(.applySelectedCount, vm.multiFileReplacePreviews.filter(\.isSelected).count)) {
                        vm.commitPreviewedMultiFileReplace()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!vm.multiFileReplacePreviews.contains(where: \.isSelected))
                } else {
                    Button(vm.tr(.replaceAllNow)) { vm.runMultiFileReplaceAll() }
                        .buttonStyle(.bordered)
                        .disabled(vm.multiFileMatches.isEmpty)
                }
            }

            if vm.showMultiFileReplacePreview {
                List(vm.multiFileReplacePreviews) { preview in
                    Section {
                        ForEach(preview.lineChanges) { change in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Ln \(change.lineNumber)  −  \(change.beforeLine)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.red)
                                    .lineLimit(1)
                                Text("Ln \(change.lineNumber)  +  \(change.afterLine)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.green)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 2)
                        }
                    } header: {
                        HStack(spacing: 8) {
                            Toggle(
                                "",
                                isOn: Binding(
                                    get: { preview.isSelected },
                                    set: { _ in vm.toggleMultiFilePreviewSelection(path: preview.fileURL.path) }
                                )
                            )
                            .labelsHidden()
                            .toggleStyle(.checkbox)
                            Text("\(preview.relativePath) (\(preview.replacementCount) replacement\(preview.replacementCount == 1 ? "" : "s"))")
                                .font(.caption.weight(.semibold))
                            Spacer()
                        }
                    }
                }
                .listStyle(.inset)
            } else {
                List(vm.multiFileMatches) { fileResult in
                    Section("\(fileResult.relativePath) (\(fileResult.totalMatches))") {
                        ForEach(fileResult.matches) { m in
                            Button {
                                vm.openFile(at: fileResult.fileURL)
                                vm.jumpToLine(m.lineNumber)
                                dismiss()
                            } label: {
                                HStack(spacing: 8) {
                                    Text("Ln \(m.lineNumber)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(Color.accentColor)
                                        .frame(width: 56, alignment: .leading)
                                    Text(m.linePreview)
                                        .font(.system(size: 11.5, design: .monospaced))
                                        .lineLimit(1)
                                    Spacer()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .listStyle(.inset)
            }
        }
    }

    private var regexPlaygroundTab: some View {
        let eval = FindReplaceEngine.evaluatePlayground(sampleText: playgroundSample, options: vm.searchOptions)
        return HSplitView {
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.tr(.sampleInputText))
                    .font(.caption.weight(.semibold))
                TextEditor(text: $playgroundSample)
                    .font(.system(size: 12, design: .monospaced))
                    .border(Color(nsColor: .separatorColor), width: 1)
            }
            .padding(.trailing, 6)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(vm.trf(.liveReplacementOutput, eval.matches.count, eval.executionTimeMicros))
                        .font(.caption.weight(.semibold))
                    Spacer()
                }
                ScrollView {
                    Text(eval.replacementPreview)
                        .font(.system(size: 12, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                }
                .background(Color(nsColor: .textBackgroundColor))
                .border(Color(nsColor: .separatorColor), width: 1)
            }
            .padding(.leading, 6)
        }
    }
}

// MARK: - 3. BBEdit 14-Operation Text Factory Pipeline Sheet

public struct TextFactorySheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedStepId: String? = nil
    @State private var presetNameDraft: String = ""
    @State private var showSavePresetBar: Bool = false

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Label(vm.tr(.textFactoryPipelineTitle), systemImage: "wand.and.stars")
                    .font(.headline)
                Spacer()

                Menu {
                    Section(vm.tr(.builtInAndSavedPresets)) {
                        ForEach(vm.allTextFactoryPresets) { preset in
                            Button {
                                vm.loadTextFactoryPreset(preset)
                                selectedStepId = vm.textFactorySteps.first?.id
                            } label: {
                                Text("\(preset.name) (\(preset.steps.count))")
                            }
                        }
                    }
                    Divider()
                    Button(vm.tr(.savePipelineAsPreset)) {
                        showSavePresetBar = true
                    }
                    if !vm.customTextFactoryPresets.isEmpty {
                        Menu(vm.tr(.deleteCustomPreset)) {
                            ForEach(vm.customTextFactoryPresets) { p in
                                Button(p.name, role: .destructive) {
                                    vm.deleteTextFactoryPreset(id: p.id)
                                }
                            }
                        }
                    }
                } label: {
                    Label(vm.tr(.presets), systemImage: "tray.full")
                }

                Picker(vm.tr(.scopeLabel), selection: $vm.textFactoryScope) {
                    ForEach(TextFactoryScope.allCases) { scope in
                        Text(scope.localizedTitle(in: vm.appLanguage)).tag(scope)
                    }
                }
                .frame(width: 240)

                Menu {
                    ForEach(TextOperationType.allCases) { op in
                        Button {
                            let step = TextFactoryStep(operationType: op)
                            vm.textFactorySteps.append(step)
                            selectedStepId = step.id
                        } label: {
                            Label(op.localizedTitle(in: vm.appLanguage), systemImage: op.sfSymbol)
                        }
                    }
                } label: {
                    Label(vm.tr(.addOperation), systemImage: "plus")
                }
            }

            if showSavePresetBar {
                GroupBox {
                    HStack(spacing: 8) {
                        Text(vm.tr(.presetNameLabel))
                            .font(.caption.weight(.semibold))
                        TextField("Clean Logs", text: $presetNameDraft)
                            .textFieldStyle(.roundedBorder)
                            .controlSize(.small)
                            .frame(width: 240)
                        Button(vm.tr(.savePreset)) {
                            vm.saveCurrentPipelineAsPreset(name: presetNameDraft)
                            presetNameDraft = ""
                            showSavePresetBar = false
                        }
                        .disabled(presetNameDraft.trimmingCharacters(in: .whitespaces).isEmpty)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        Button(vm.tr(.cancel)) {
                            showSavePresetBar = false
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        Spacer()
                    }
                    .padding(4)
                }
            }

            HSplitView {
                // Left: Ordered Pipeline Steps
                List(selection: $selectedStepId) {
                    ForEach($vm.textFactorySteps) { $step in
                        HStack(spacing: 8) {
                            Toggle("", isOn: $step.enabled)
                                .labelsHidden()
                                .toggleStyle(.checkbox)
                            Image(systemName: step.operationType.sfSymbol)
                                .foregroundStyle(Color.accentColor)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(step.operationType.localizedTitle(in: vm.appLanguage))
                                    .font(.system(size: 12.5, weight: .medium))
                                Text(step.configurationSummary)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button {
                                vm.moveTextFactoryStep(id: step.id, delta: -1)
                            } label: {
                                Image(systemName: "chevron.up")
                            }
                            .buttonStyle(.borderless)
                            .controlSize(.mini)
                            .help(vm.tr(.moveStepUp))

                            Button {
                                vm.moveTextFactoryStep(id: step.id, delta: 1)
                            } label: {
                                Image(systemName: "chevron.down")
                            }
                            .buttonStyle(.borderless)
                            .controlSize(.mini)
                            .help(vm.tr(.moveStepDown))

                            Button {
                                vm.textFactorySteps.removeAll { $0.id == step.id }
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                            .controlSize(.mini)
                        }
                        .tag(step.id)
                    }
                    .onMove { indices, newOffset in
                        vm.textFactorySteps.move(fromOffsets: indices, toOffset: newOffset)
                    }
                }
                .listStyle(.inset)
                .frame(minWidth: 280, idealWidth: 320)

                // Right: Step Configuration Inspector
                VStack(alignment: .leading, spacing: 12) {
                    if let selId = selectedStepId,
                       let idx = vm.textFactorySteps.firstIndex(where: { $0.id == selId }) {
                        stepConfigurationForm(step: $vm.textFactorySteps[idx])
                    } else if !vm.textFactorySteps.isEmpty {
                        stepConfigurationForm(step: $vm.textFactorySteps[0])
                    } else {
                        ContentUnavailableView(
                            vm.tr(.textFactory),
                            systemImage: "wand.and.stars",
                            description: Text(vm.tr(.textFactoryEmptyHint))
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(minWidth: 340, maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 390)
            .border(Color(nsColor: .separatorColor), width: 1)

            HStack {
                Text("\(vm.tr(.scopeLabel)) \(vm.textFactoryScope.localizedTitle(in: vm.appLanguage))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(vm.tr(.cancel)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
                Button(vm.tr(.runPipeline)) {
                    vm.runFullTextFactoryPipeline()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 820, height: 530)
        .onAppear {
            selectedStepId = vm.textFactorySteps.first?.id
            if let doc = vm.focusedDocument, doc.safeSelectionEnd > doc.safeSelectionStart {
                vm.textFactoryScope = .selection
            } else if vm.textFactoryScope == .selection {
                vm.textFactoryScope = .activeDocument
            }
        }
    }

    @ViewBuilder
    private func stepConfigurationForm(step: Binding<TextFactoryStep>) -> some View {
        Form {
            Section(step.wrappedValue.operationType.localizedTitle(in: vm.appLanguage)) {
                Text(step.wrappedValue.operationType.defaultSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                switch step.wrappedValue.operationType {
                case .zapGremlins:
                    Picker("Action:", selection: step.zapAction) {
                        ForEach(ZapGremlinsAction.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    if step.wrappedValue.zapAction == .replaceWithChar {
                        TextField("Replacement Character:", text: step.zapReplacementChar)
                    }
                    Toggle("Control Characters", isOn: step.zapControlChars)
                    Toggle("Null Bytes (\\0)", isOn: step.zapNullBytes)
                    Toggle("Non-ASCII (> 0x7F)", isOn: step.zapNonAscii)

                case .processDuplicateLines:
                    Picker("Mode:", selection: step.duplicateMode) {
                        ForEach(DuplicateLineMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Case Sensitive", isOn: step.duplicateCaseSensitive)
                    Toggle("Ignore Leading Whitespace", isOn: step.duplicateIgnoreLeadingWhitespace)

                case .sortLines:
                    Picker("Direction:", selection: step.sortDirection) {
                        ForEach(SortDirection.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Case Sensitive", isOn: step.sortCaseSensitive)
                    Toggle("Numeric Value Sort", isOn: step.sortNumeric)
                    TextField("Optional Regex Key Pattern:", text: step.sortRegexPattern)
                    if !step.wrappedValue.sortRegexPattern.isEmpty {
                        Stepper("Regex Capture Group: \(step.wrappedValue.sortRegexGroupIndex)", value: step.sortRegexGroupIndex, in: 0...9)
                    }

                case .prefixSuffixLines:
                    Picker("Action:", selection: step.prefixSuffixAction) {
                        ForEach(PrefixSuffixAction.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Line Prefix:", text: step.linePrefix)
                    TextField("Line Suffix:", text: step.lineSuffix)
                    Toggle("Skip Blank Lines", isOn: step.skipBlankLines)

                case .changeCase:
                    Picker("Case Mode:", selection: step.caseMode) {
                        ForEach(CaseTransformMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }

                case .stripTrailingWhitespace:
                    Text("Removes trailing spaces and tabs from every line while preserving indentation.")
                        .font(.caption)

                case .entabDetab:
                    Picker("Conversion:", selection: step.tabConversionMode) {
                        ForEach(TabConversionMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Stepper("Spaces per Tab: \(step.wrappedValue.tabWidth)", value: step.tabWidth, in: 1...16)

                case .hardWrapUnwrap:
                    Picker("Mode:", selection: step.wrapMode) {
                        ForEach(WrapTransformMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Stepper("Wrap Column: \(step.wrappedValue.wrapColumnWidth)", value: step.wrapColumnWidth, in: 30...200, step: 4)
                    Toggle("Preserve Paragraphs", isOn: step.wrapPreserveParagraphs)

                case .addRemoveLineNumbers:
                    Picker("Action:", selection: step.lineNumberAction) {
                        ForEach(LineNumberAction.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Stepper("Start Number: \(step.wrappedValue.lineNumberStart)", value: step.lineNumberStart, in: 0...10000)
                    Stepper("Increment Step: \(step.wrappedValue.lineNumberIncrement)", value: step.lineNumberIncrement, in: 1...100)
                    Stepper("Zero Pad Width: \(step.wrappedValue.lineNumberZeroPadWidth)", value: step.lineNumberZeroPadWidth, in: 0...8)
                    TextField("Separator:", text: step.lineNumberSeparator)

                case .educateStraightenQuotes:
                    Picker("Quote Transform:", selection: step.quoteMode) {
                        ForEach(QuoteTransformMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }

                case .canonizeReplaceTable:
                    Toggle("Case Sensitive", isOn: step.canonizeCaseSensitive)
                    Toggle("Match Whole Words", isOn: step.canonizeWholeWords)
                    TextEditor(text: step.canonizeTableRaw)
                        .font(.system(size: 11.5, design: .monospaced))
                        .frame(height: 110)

                case .processLinesContaining:
                    Picker("Action:", selection: step.matchingLinesAction) {
                        ForEach(MatchingLinesAction.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Search / Regex Pattern:", text: step.matchingPattern)
                    Toggle("Use Regular Expression", isOn: step.matchingUseRegex)
                    Toggle("Case Sensitive", isOn: step.matchingCaseSensitive)

                case .convertLineEndings:
                    Picker("Target Line Ending:", selection: step.targetLineEnding) {
                        ForEach(LineEnding.allCases) { Text($0.displayName).tag($0) }
                    }
                    .pickerStyle(.segmented)

                case .formatPrettify:
                    Picker("Format Target:", selection: step.formatTarget) {
                        ForEach(FormatTarget.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Stepper("Indent Spaces: \(step.wrappedValue.formatIndentSpaces)", value: step.formatIndentSpaces, in: 2...8, step: 2)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - 4. Side-by-Side Myers Diff Sheet with Directional Hunk Merging

public struct DiffToolSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Label(vm.tr(.diffSheetTitle), systemImage: "arrow.left.arrow.right.square")
                    .font(.headline)
                Spacer()
                if let diff = vm.currentDiffResult {
                    HStack(spacing: 8) {
                        Text("+\(diff.addedCount)")
                            .foregroundStyle(.green)
                        Text("−\(diff.removedCount)")
                            .foregroundStyle(.red)
                        Text("~\(diff.modifiedCount)")
                            .foregroundStyle(.orange)
                    }
                    .font(.caption.monospacedDigit().weight(.bold))
                }
            }

            HStack(spacing: 10) {
                Picker(vm.tr(.leftLabel), selection: $vm.diffLeftDocumentId) {
                    ForEach(vm.documents) { doc in Text(doc.title).tag(doc.id) }
                }
                .onChange(of: vm.diffLeftDocumentId) { _, _ in vm.recomputeDiff() }

                Button {
                    vm.swapDiffDocuments()
                } label: {
                    Label(vm.tr(.swap), systemImage: "arrow.left.arrow.right")
                }
                .buttonStyle(.bordered)

                Picker(vm.tr(.rightLabel), selection: $vm.diffRightDocumentId) {
                    ForEach(vm.documents) { doc in Text(doc.title).tag(doc.id) }
                }
                .onChange(of: vm.diffRightDocumentId) { _, _ in vm.recomputeDiff() }
            }

            if let diff = vm.currentDiffResult {
                if diff.isIdentical {
                    ContentUnavailableView(
                        vm.tr(.diffIdenticalMessage),
                        systemImage: "checkmark.seal.fill"
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(diff.rows) { row in
                        HStack(spacing: 6) {
                            Text(row.leftLineNumber.map(String.init) ?? "")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 34, alignment: .trailing)

                            Text(attributedDiffLine(row.leftText ?? "", spans: row.leftCharHighlights, isLeft: true))
                                .font(.system(size: 11.5, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(3)
                                .background(diffRowTint(row.changeType, isLeft: true))

                            if row.changeType != .equal {
                                HStack(spacing: 3) {
                                    Button("←") {
                                        vm.mergeDiffRow(rowIndex: row.rowIndex, rightToLeft: true)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                    .help("Copy Right line to Left document")

                                    Button("→") {
                                        vm.mergeDiffRow(rowIndex: row.rowIndex, rightToLeft: false)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                    .help("Copy Left line to Right document")
                                }
                            } else {
                                Spacer().frame(width: 48)
                            }

                            Text(row.rightLineNumber.map(String.init) ?? "")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 34, alignment: .trailing)

                            Text(attributedDiffLine(row.rightText ?? "", spans: row.rightCharHighlights, isLeft: false))
                                .font(.system(size: 11.5, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(3)
                                .background(diffRowTint(row.changeType, isLeft: false))
                        }
                    }
                    .listStyle(.inset)
                    .border(Color(nsColor: .separatorColor), width: 1)
                }
            }

            HStack {
                Spacer()
                Button(vm.tr(.done)) { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 920, height: 560)
    }

    private func attributedDiffLine(_ text: String, spans: [CharDiffSpan], isLeft: Bool) -> AttributedString {
        var attr = AttributedString(text)
        guard !spans.isEmpty else { return attr }
        let highlightColor = isLeft ? Color.red.opacity(0.32) : Color.green.opacity(0.32)
        for span in spans {
            guard span.start >= 0, span.end > span.start, span.end <= text.utf16.count else { continue }
            let startIdx = String.Index(utf16Offset: span.start, in: text)
            let endIdx = String.Index(utf16Offset: span.end, in: text)
            if let attrStart = AttributedString.Index(startIdx, within: attr),
               let attrEnd = AttributedString.Index(endIdx, within: attr),
               attrStart < attrEnd {
                attr[attrStart..<attrEnd].backgroundColor = highlightColor
            }
        }
        return attr
    }

    private func diffRowTint(_ type: DiffChangeType, isLeft: Bool) -> Color {
        switch type {
        case .equal: return .clear
        case .delete: return isLeft ? Color.red.opacity(0.16) : Color.secondary.opacity(0.05)
        case .insert: return isLeft ? Color.secondary.opacity(0.05) : Color.green.opacity(0.16)
        case .modify: return Color.orange.opacity(0.15)
        }
    }
}

// MARK: - 5. Clippings & Snippets Sheet

public struct ClippingsSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var filterQuery: String = ""
    @State private var selectedClipping: Clipping? = nil
    @State private var isCreatingCustom: Bool = false
    @State private var newName: String = ""
    @State private var newPrefix: String = ""
    @State private var newDesc: String = ""
    @State private var newBody: String = "#SELECTION##INSERTION#"

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(vm.tr(.clippingsSheetTitle), systemImage: "text.badge.plus")
                    .font(.headline)
                Spacer()
                Button {
                    isCreatingCustom.toggle()
                } label: {
                    Label(isCreatingCustom ? vm.tr(.browseLibrary) : vm.tr(.newCustomClipping), systemImage: isCreatingCustom ? "list.bullet" : "plus")
                }
                .buttonStyle(.bordered)
            }

            if isCreatingCustom {
                Form {
                    TextField(vm.tr(.clippingNameLabel), text: $newName)
                    TextField(vm.tr(.triggerPrefixLabel), text: $newPrefix)
                    TextField(vm.tr(.descriptionLabel), text: $newDesc)
                    Section("#SELECTION#, #INSERTION#, #SELSTART#…#SELEND#, #DATE#, #TIME#, #FILENAME#, #USERNAME#") {
                        TextEditor(text: $newBody)
                            .font(.system(size: 12, design: .monospaced))
                            .frame(height: 180)
                    }
                    HStack {
                        Spacer()
                        Button(vm.tr(.saveCustomClipping)) {
                            guard !newName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            vm.addCustomClipping(
                                name: newName,
                                prefix: newPrefix.trimmingCharacters(in: .whitespaces).isEmpty ? "custom" : newPrefix.trimmingCharacters(in: .whitespaces),
                                description: newDesc,
                                body: newBody,
                                language: vm.focusedDocument?.language ?? .powershell
                            )
                            isCreatingCustom = false
                            newName = ""; newPrefix = ""; newDesc = ""; newBody = "#SELECTION##INSERTION#"
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .buttonStyle(.borderedProminent)
                    }
                }
                .formStyle(.grouped)
            } else {
                let items = ClippingsManager.filterClippings(vm.allClippings, searchQuery: filterQuery)
                TextField(vm.tr(.searchClippingsPlaceholder), text: $filterQuery)
                    .textFieldStyle(.roundedBorder)

                HSplitView {
                    List(items, selection: Binding(
                        get: { selectedClipping?.id },
                        set: { id in selectedClipping = items.first { $0.id == id } }
                    )) { clip in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(clip.name).font(.system(size: 12.5, weight: .medium))
                                Text(clip.category.displayName).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(clip.triggerPrefix)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        .tag(clip.id)
                    }
                    .listStyle(.inset)
                    .frame(minWidth: 260)

                    VStack(alignment: .leading, spacing: 8) {
                        if let clip = selectedClipping ?? items.first {
                            HStack {
                                Text(clip.name).font(.headline)
                                Spacer()
                                if !clip.isBuiltIn {
                                    Button(vm.tr(.delete), role: .destructive) {
                                        vm.deleteCustomClipping(id: clip.id)
                                        selectedClipping = nil
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                            Text(clip.description).font(.caption).foregroundStyle(.secondary)
                            ScrollView {
                                Text(clip.templateBody)
                                    .font(.system(size: 11.5, design: .monospaced))
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                            }
                            .background(Color(nsColor: .textBackgroundColor))
                            .border(Color(nsColor: .separatorColor), width: 1)

                            HStack {
                                Spacer()
                                Button(vm.tr(.insertAtCursor)) {
                                    vm.insertClipping(clip)
                                    dismiss()
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                    .padding(12)
                    .frame(minWidth: 340, maxWidth: .infinity)
                }
                .frame(height: 360)
                .border(Color(nsColor: .separatorColor), width: 1)
            }

            HStack {
                Spacer()
                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 760, height: 500)
    }
}

// MARK: - 6. PSScriptAnalyzer Diagnostics Sheet

public struct DiagnosticsSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    private func badgeColor(for severity: DiagnosticSeverity) -> Color {
        switch severity {
        case .error: return .red
        case .warning: return .orange
        case .info: return .cyan
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(vm.tr(.diagnostics), systemImage: "checkmark.shield")
                    .font(.headline)
                Spacer()
                if vm.focusedDiagnostics.contains(where: { $0.quickFixTarget != nil }) {
                    Button(vm.tr(.quickFixAll)) {
                        vm.applyAllQuickFixes()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            if !vm.liveScriptAnalyzer {
                ContentUnavailableView {
                    Label(vm.tr(.diagnostics), systemImage: "pause.circle")
                } description: {
                    Text(vm.tr(.lintingPausedMessage))
                } actions: {
                    Button(vm.tr(.enableLiveLinting)) {
                        vm.liveScriptAnalyzer = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if vm.focusedDiagnostics.isEmpty {
                ContentUnavailableView(
                    vm.tr(.cleanScript),
                    systemImage: "checkmark.seal.fill",
                    description: Text(vm.tr(.cleanScriptDetail))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.focusedDiagnostics) { diag in
                    let sevColor = badgeColor(for: diag.severity)
                    HStack(alignment: .center, spacing: 12) {
                        Text(diag.severity.badge)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(sevColor)
                            .frame(width: 42, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(diag.ruleId)  •  \(vm.trf(.cursorLnColFormat, diag.lineNumber, diag.column))")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            Text(diag.message)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(vm.tr(.goToLine)) {
                            vm.jumpToDiagnostic(diag)
                            dismiss()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)

                        if let fixLabel = diag.quickFixLabel {
                            Button(fixLabel) {
                                vm.applyQuickFix(diag)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                    .padding(.vertical, 3)
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
            }

            HStack {
                Spacer()
                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(20)
        .frame(width: 720, height: 440)
    }
}

// MARK: - 7. Native macOS Command Palette Sheet (⇧⌘P)

public struct CommandPaletteOverlayView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @ObservedObject var updateManager: SparkleUpdateManager
    @Environment(\.dismiss) private var dismiss

    @State private var query: String = ""
    @State private var selectedItemId: String? = nil
    @FocusState private var searchFocused: Bool

    public var body: some View {
        let allItems = vm.buildCommandPaletteItems(updateManager: updateManager)
        let filtered = query.trimmingCharacters(in: .whitespaces).isEmpty
            ? allItems
            : allItems.filter {
                $0.title.localizedCaseInsensitiveContains(query) ||
                $0.subtitle.localizedCaseInsensitiveContains(query)
            }
        let activeId = selectedItemId ?? filtered.first?.id

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label(vm.tr(.commandPalette), systemImage: "command.square")
                    .font(.headline)
                Spacer()
                Button(vm.tr(.close)) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            TextField(vm.tr(.commandPalettePlaceholder), text: $query)
                .textFieldStyle(.roundedBorder)
                .focused($searchFocused)
                .onChange(of: query) { _, _ in
                    selectedItemId = filtered.first?.id
                }
                .onKeyPress(.downArrow) {
                    guard !filtered.isEmpty else { return .handled }
                    let currentIdx = filtered.firstIndex(where: { $0.id == activeId }) ?? 0
                    let nextIdx = (currentIdx + 1) % filtered.count
                    selectedItemId = filtered[nextIdx].id
                    return .handled
                }
                .onKeyPress(.upArrow) {
                    guard !filtered.isEmpty else { return .handled }
                    let currentIdx = filtered.firstIndex(where: { $0.id == activeId }) ?? 0
                    let prevIdx = (currentIdx - 1 + filtered.count) % filtered.count
                    selectedItemId = filtered[prevIdx].id
                    return .handled
                }
                .onSubmit {
                    if let target = filtered.first(where: { $0.id == activeId }) ?? filtered.first {
                        dismiss()
                        target.action()
                    }
                }

            List(filtered, selection: $selectedItemId) { item in
                HStack(spacing: 10) {
                    Image(systemName: item.sfSymbol)
                        .frame(width: 20)
                        .foregroundStyle(Color.accentColor)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .medium))
                        Text(item.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if !item.shortcutHint.isEmpty {
                        Text(item.shortcutHint)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }
                .tag(item.id)
                .contentShape(Rectangle())
                .onTapGesture {
                    dismiss()
                    item.action()
                }
            }
            .listStyle(.inset)
        }
        .padding(16)
        .frame(width: 580, height: 420)
        .onAppear {
            selectedItemId = filtered.first?.id
            searchFocused = true
        }
    }
}

// MARK: - 8. Native macOS Software Update Sheet (Sparkle 2 + SHA-256 Self-Updater)

public struct SoftwareUpdateSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @ObservedObject var updateManager: SparkleUpdateManager
    @Environment(\.dismiss) private var dismiss

    private var isBusy: Bool {
        if updateManager.isInstallingUpdate { return true }
        if case .checking = updateManager.state { return true }
        if case .downloading = updateManager.state { return true }
        return false
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox {
                HStack(spacing: 14) {
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .frame(width: 48, height: 48)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(vm.tr(.softwareUpdateTitle))
                            .font(.headline)
                        Text("\(vm.tr(.versionLabel)): v\(MacAutoUpdateEngine.currentAppVersion) (Build \(MacAutoUpdateEngine.currentBuildNumber)) • Sparkle 2 + SHA-256")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(6)
            }

            // Lifecycle Status Section
            Group {
                switch updateManager.state {
                case .idle:
                    Label(vm.tr(.checkForUpdates), systemImage: "arrow.triangle.2.circlepath")
                        .font(.callout)

                case .checking:
                    HStack(spacing: 10) {
                        ProgressView().controlSize(.small)
                        Text(vm.tr(.checkingUpdatesMessage))
                            .font(.callout)
                    }

                case .upToDate(let ver, _):
                    VStack(alignment: .leading, spacing: 6) {
                        Label("\(vm.tr(.upToDate)) (v\(ver))", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.callout.weight(.semibold))
                        if let rel = updateManager.latestReleaseInfo, !rel.releaseNotes.isEmpty {
                            releaseNotesBox(rel.releaseNotes)
                        }
                    }

                case .updateAvailable(let release):
                    VStack(alignment: .leading, spacing: 8) {
                        Label("\(vm.tr(.updateAvailable)): v\(release.versionString)", systemImage: "arrow.down.circle.fill")
                            .font(.headline)
                            .foregroundStyle(Color.accentColor)
                        releaseNotesBox(release.releaseNotes)
                    }

                case .downloading(let progress, let statusText):
                    VStack(alignment: .leading, spacing: 8) {
                        Text(statusText)
                            .font(.callout.weight(.medium))
                        ProgressView(value: progress, total: 1.0)
                            .progressViewStyle(.linear)
                        if let sha = updateManager.verifiedSHA256Digest {
                            Text("SHA-256: \(sha)")
                                .font(.system(size: 10.5, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }

                case .readyToRelaunch(let stagedURL, let version):
                    VStack(alignment: .leading, spacing: 8) {
                        Label("GravityEdit v\(version)", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                            .font(.headline)
                        if let sha = updateManager.verifiedSHA256Digest {
                            Text("SHA-256: \(sha)")
                                .font(.system(size: 10.5, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        if updateManager.isInstallingUpdate {
                            HStack(spacing: 8) {
                                ProgressView().controlSize(.small)
                                Text(vm.tr(.installAndRelaunch))
                                    .font(.callout)
                            }
                        } else {
                            Button(vm.tr(.installAndRelaunch)) {
                                updateManager.performAtomicSwapAndRelaunch(stagedBundleURL: stagedURL)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }

                case .failed(let message):
                    VStack(alignment: .leading, spacing: 6) {
                        Label(vm.tr(.updateErrorTitle), systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                            .font(.callout.weight(.semibold))
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Toggle(vm.tr(.autoCheckUpdates), isOn: $updateManager.automaticallyChecksForUpdates)
                Toggle(vm.tr(.autoDownloadUpdates), isOn: $updateManager.automaticallyDownloadsUpdates)
            }
            .toggleStyle(.checkbox)
            .controlSize(.small)

            HStack {
                Button(vm.tr(.viewGitHubReleases)) {
                    NSWorkspace.shared.open(MacAutoUpdateEngine.releasesPageURL)
                }
                .buttonStyle(.bordered)

                Spacer()

                Button(vm.tr(.checkAgain)) {
                    Task { await updateManager.checkForUpdates(userInitiated: true) }
                }
                .disabled(isBusy)
                .buttonStyle(.bordered)

                if case .updateAvailable = updateManager.state {
                    Button(vm.tr(.close)) { dismiss() }
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.bordered)
                    Button(vm.tr(.installAndRelaunch)) {
                        Task { await updateManager.downloadAndInstallInApp() }
                    }
                    .disabled(isBusy)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                } else if case .readyToRelaunch(let stagedURL, _) = updateManager.state {
                    Button(vm.tr(.close)) { dismiss() }
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.bordered)
                    Button(vm.tr(.installAndRelaunch)) {
                        updateManager.performAtomicSwapAndRelaunch(stagedBundleURL: stagedURL)
                    }
                    .disabled(isBusy)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                } else {
                    Button(vm.tr(.done)) { dismiss() }
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(20)
        .frame(width: 600, height: 450)
    }

    private func releaseNotesBox(_ notes: String) -> some View {
        ScrollView {
            Text((try? AttributedString(markdown: notes)) ?? AttributedString(notes))
                .font(.system(size: 12))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
        }
        .frame(maxHeight: 165)
        .background(Color(nsColor: .textBackgroundColor))
        .border(Color(nsColor: .separatorColor), width: 1)
    }
}

// MARK: - 9. BBEdit Column / Rectangular Block Edit Sheet

public struct ColumnBlockEditSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var action: ColumnEditAction = .insertAtColumn
    @State private var insertPayload: String = ""
    @State private var startNumber: Int = 1
    @State private var stepNumber: Int = 1
    @State private var zeroPadWidth: Int = 0

    private var maxDocLines: Int {
        max(1, vm.focusedDocument?.lineCount ?? 1)
    }

    private var extractedPreview: String {
        guard let doc = vm.focusedDocument else { return "" }
        return TextTransformEngine.extractColumnBlock(doc.content, spec: vm.columnBlockSpec)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(vm.tr(.columnBlockSheetTitle), systemImage: "rectangle.split.3x3")
                    .font(.headline)
                Spacer()
                Text(vm.tr(.columnBlockTip))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Form {
                Section(vm.tr(.rectCoordinatesSection)) {
                    HStack(spacing: 16) {
                        Stepper("Ln 1: \(vm.columnBlockSpec.startLine)", value: $vm.columnBlockSpec.startLine, in: 1...maxDocLines)
                        Stepper("Ln 2: \(vm.columnBlockSpec.endLine)", value: $vm.columnBlockSpec.endLine, in: vm.columnBlockSpec.startLine...maxDocLines)
                    }
                    HStack(spacing: 16) {
                        Stepper("Col 1: \(vm.columnBlockSpec.startColumn)", value: $vm.columnBlockSpec.startColumn, in: 1...500)
                        Stepper("Col 2: \(vm.columnBlockSpec.endColumn)", value: $vm.columnBlockSpec.endColumn, in: vm.columnBlockSpec.startColumn...500)
                    }
                }

                Section(vm.tr(.operationSection)) {
                    Picker(vm.tr(.actionLabel), selection: $action) {
                        ForEach(ColumnEditAction.allCases) { act in
                            Text(act.localizedTitle(in: vm.appLanguage)).tag(act)
                        }
                    }

                    if action == .insertAtColumn || action == .replaceBlock {
                        TextField("…", text: $insertPayload)
                            .font(.system(.body, design: .monospaced))
                    } else if action == .numberColumn {
                        HStack(spacing: 16) {
                            Stepper("#: \(startNumber)", value: $startNumber, in: 0...100_000)
                            Stepper("+: \(stepNumber)", value: $stepNumber, in: 1...1_000)
                            Stepper("0: \(zeroPadWidth)", value: $zeroPadWidth, in: 0...8)
                        }
                        TextField(": ", text: $insertPayload)
                            .font(.system(.body, design: .monospaced))
                    }
                }

                Section(vm.tr(.currentSlicePreviewSection)) {
                    ScrollView {
                        Text(extractedPreview.isEmpty ? "—" : extractedPreview)
                            .font(.system(size: 11.5, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(6)
                    }
                    .frame(height: 84)
                }
            }
            .formStyle(.grouped)

            HStack {
                Button(vm.tr(.copyRectangularBlock)) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(extractedPreview, forType: .string)
                }
                .buttonStyle(.bordered)

                Spacer()
                Button(vm.tr(.cancel)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
                Button(vm.tr(.applyBlockEdit)) {
                    vm.applyColumnBlockOperation(
                        action: action,
                        insertText: insertPayload,
                        startNumber: startNumber,
                        stepNumber: stepNumber,
                        zeroPadWidth: zeroPadWidth
                    )
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 640, height: 480)
    }
}
