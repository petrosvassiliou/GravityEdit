import AppKit
import GravityEditCore
import SwiftUI
import WebKit

// MARK: - 1. PowerShell Show-Command Parameter Form Sheet (⇧⌘I)

public struct ParameterFormSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSpecIndex: Int = 0
    @State private var fieldValues: [String: String] = [:]
    @State private var switchStates: [String: Bool] = [:]

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    private var activeSpec: ParameterFormSpec? {
        guard !vm.parameterFormSpecs.isEmpty else { return nil }
        let idx = min(max(0, selectedSpecIndex), vm.parameterFormSpecs.count - 1)
        return vm.parameterFormSpecs[idx]
    }

    private var generatedCommand: String {
        guard let spec = activeSpec else { return "" }
        return PowerShellToolingEngine.buildInvocationCommand(
            spec: spec,
            values: fieldValues,
            switchStates: switchStates
        )
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "slider.horizontal.below.rectangle")
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.tr(.showCommandTitle))
                        .font(.headline)
                    Text(vm.tr(.showCommandSubtitle))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(vm.tr(.done)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
            .padding(16)
            .background(.bar)

            Divider()

            if vm.parameterFormSpecs.isEmpty {
                ContentUnavailableView(
                    vm.tr(.showCommandEmptyTitle),
                    systemImage: "curlybraces.square",
                    description: Text(vm.tr(.showCommandEmptyHint))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(24)
            } else if let spec = activeSpec {
                VStack(alignment: .leading, spacing: 12) {
                    Form {
                        if vm.parameterFormSpecs.count > 1 {
                            Picker("Command:", selection: $selectedSpecIndex) {
                                ForEach(Array(vm.parameterFormSpecs.enumerated()), id: \.offset) { idx, item in
                                    Text(item.isFunction ? "fn \(item.commandName)" : "script \(item.commandName)")
                                        .tag(idx)
                                }
                            }
                            .onChange(of: selectedSpecIndex) { _, _ in
                                seedDefaults(for: activeSpec)
                            }
                        }

                        if let synopsis = spec.synopsis, !synopsis.isEmpty {
                            Section(vm.tr(.synopsisHeader)) {
                                Text(synopsis)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Section(vm.tr(.parametersHeader)) {
                            if spec.parameters.isEmpty {
                                Text("“\(spec.commandName)” takes no declared parameters.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(spec.parameters) { param in
                                    parameterRow(param)
                                }
                            }
                        }
                    }
                    .formStyle(.grouped)

                    GroupBox(vm.tr(.synthesizedCommand)) {
                        Text(generatedCommand)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .textSelection(.enabled)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(nsColor: .textBackgroundColor))
                    }

                    HStack(spacing: 10) {
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(generatedCommand, forType: .string)
                        } label: {
                            Label(vm.tr(.copy), systemImage: "doc.on.doc")
                        }
                        .buttonStyle(.bordered)

                        Spacer()

                        Button {
                            vm.applyGeneratedParameterCommand(generatedCommand, executeImmediately: false)
                        } label: {
                            Label(vm.tr(.insertIntoScript), systemImage: "text.insert")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            vm.applyGeneratedParameterCommand(generatedCommand, executeImmediately: true)
                        } label: {
                            Label(vm.tr(.runNow), systemImage: "play.fill")
                        }
                        .keyboardShortcut(.defaultAction)
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(16)
                .onAppear {
                    seedDefaults(for: spec)
                }
            }
        }
        .frame(width: 620, height: 520)
    }

    @ViewBuilder
    private func parameterRow(_ param: ParameterFieldSpec) -> some View {
        let labelTitle = param.isMandatory ? "-\(param.name) * [\(param.typeName)]" : "-\(param.name) [\(param.typeName)]"
        if param.isSwitch {
            Toggle(
                labelTitle,
                isOn: Binding(
                    get: { switchStates[param.name] ?? false },
                    set: { switchStates[param.name] = $0 }
                )
            )
            .help(param.helpMessage ?? "")
        } else if !param.validateSetOptions.isEmpty {
            Picker(
                labelTitle,
                selection: Binding(
                    get: { fieldValues[param.name] ?? (param.defaultValue ?? param.validateSetOptions.first ?? "") },
                    set: { fieldValues[param.name] = $0 }
                )
            ) {
                Text("(Omit)").tag("")
                ForEach(param.validateSetOptions, id: \.self) { opt in
                    Text(opt).tag(opt)
                }
            }
            .help(param.helpMessage ?? "")
        } else {
            LabeledContent(labelTitle) {
                TextField(
                    param.defaultValue.map { "Default: \($0)" } ?? "Enter \(param.typeName)…",
                    text: Binding(
                        get: { fieldValues[param.name] ?? "" },
                        set: { fieldValues[param.name] = $0 }
                    )
                )
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12, design: .monospaced))
            }
            .help(param.helpMessage ?? "")
        }
    }

    private func seedDefaults(for spec: ParameterFormSpec?) {
        fieldValues = [:]
        switchStates = [:]
        guard let spec else { return }
        for p in spec.parameters {
            if p.isSwitch {
                switchStates[p.name] = false
            } else if let def = p.defaultValue {
                fieldValues[p.name] = def
            } else if let firstOpt = p.validateSetOptions.first, p.isMandatory {
                fieldValues[p.name] = firstOpt
            }
        }
    }
}

// MARK: - 2. F1 PowerShell Cmdlet & Comment-Based Quick Help Sheet

public struct QuickHelpSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchInput: String = ""

    private let catalog = PowerShellToolingEngine.allOfflineHelpTopics()

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    private var filteredCatalog: [CmdletHelpTopic] {
        let q = searchInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return catalog }
        return catalog.filter {
            $0.name.localizedCaseInsensitiveContains(q) || $0.synopsis.localizedCaseInsensitiveContains(q)
        }
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
                Text(vm.tr(.quickHelpTitle))
                    .font(.headline)
                Spacer()
                Button(vm.tr(.queryLivePwsh)) {
                    vm.searchQuickHelp(query: searchInput.isEmpty ? vm.activeHelpTopic.name : searchInput, preferLivePwsh: true)
                }
                .controlSize(.small)
                .buttonStyle(.bordered)
                Button(vm.tr(.done)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
            .padding(14)
            .background(.bar)

            Divider()

            HSplitView {
                // Left Cmdlet Catalog
                VStack(spacing: 6) {
                    TextField(vm.tr(.searchCmdletPlaceholder), text: $searchInput)
                        .textFieldStyle(.roundedBorder)
                        .controlSize(.small)
                        .onSubmit {
                            vm.searchQuickHelp(query: searchInput, preferLivePwsh: false)
                        }
                        .padding(.horizontal, 10)
                        .padding(.top, 8)

                    List(
                        filteredCatalog,
                        selection: Binding(
                            get: { vm.activeHelpTopic.id },
                            set: { newId in
                                if let found = filteredCatalog.first(where: { $0.id == newId }) {
                                    searchInput = found.name
                                    vm.activeHelpTopic = found
                                }
                            }
                        )
                    ) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            Text(item.moduleName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .tag(item.id)
                    }
                    .listStyle(.sidebar)
                }
                .frame(minWidth: 205, maxWidth: 240)

                // Right Topic Inspector
                ScrollView {
                    let topic = vm.activeHelpTopic
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(topic.name)
                                .font(.system(size: 20, weight: .bold, design: .monospaced))
                            Spacer()
                            Text(topic.sourceBadge)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        Text("Module: \(topic.moduleName)")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        GroupBox(vm.tr(.synopsisHeader)) {
                            Text(topic.synopsis)
                                .font(.body)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(4)
                        }

                        if !topic.syntax.isEmpty {
                            GroupBox(vm.tr(.syntaxHeader)) {
                                VStack(alignment: .leading, spacing: 6) {
                                    ForEach(topic.syntax, id: \.self) { syn in
                                        Text(syn)
                                            .font(.system(size: 11.5, design: .monospaced))
                                            .textSelection(.enabled)
                                            .padding(8)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color(nsColor: .textBackgroundColor))
                                    }
                                }
                                .padding(2)
                            }
                        }

                        if !topic.parameters.isEmpty {
                            GroupBox(vm.tr(.parametersHeader)) {
                                VStack(alignment: .leading, spacing: 6) {
                                    ForEach(topic.parameters) { p in
                                        VStack(alignment: .leading, spacing: 2) {
                                            HStack {
                                                Text("-\(p.name) <\(p.typeName)>")
                                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                                if p.isMandatory {
                                                    Text(vm.tr(.mandatoryBadge))
                                                        .font(.caption2.weight(.bold))
                                                        .foregroundStyle(.orange)
                                                }
                                            }
                                            Text(p.description)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.vertical, 2)
                                    }
                                }
                                .padding(4)
                            }
                        }

                        if !topic.examples.isEmpty {
                            GroupBox(vm.tr(.examplesHeader)) {
                                VStack(alignment: .leading, spacing: 6) {
                                    ForEach(topic.examples, id: \.self) { ex in
                                        HStack {
                                            Text(ex)
                                                .font(.system(size: 11.5, design: .monospaced))
                                                .textSelection(.enabled)
                                            Spacer()
                                            Button(vm.tr(.copy)) {
                                                NSPasteboard.general.clearContents()
                                                NSPasteboard.general.setString(ex, forType: .string)
                                            }
                                            .controlSize(.mini)
                                            .buttonStyle(.bordered)
                                        }
                                        .padding(6)
                                        .background(Color(nsColor: .textBackgroundColor))
                                    }
                                }
                                .padding(2)
                            }
                        }
                    }
                    .padding(18)
                }
            }
        }
        .frame(width: 720, height: 500)
        .onAppear {
            searchInput = vm.quickHelpQuery
        }
    }
}

// MARK: - 3. Pester Unit Test Runner Sheet (⌃⇧T)

public struct PesterRunnerSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title3)
                    .foregroundStyle(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.tr(.pesterRunnerTitle))
                        .font(.headline)
                    if let suite = vm.lastPesterSuiteResult {
                        Text("\(suite.engineDescription) • ✓ \(suite.passedCount)  ✕ \(suite.failedCount) • \(suite.totalDurationMs) ms")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(suite.failedCount == 0 ? Color.secondary : Color.red)
                    } else {
                        Text(vm.tr(.pesterRunnerSubtitle))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button {
                    vm.runFocusedPesterSuite()
                } label: {
                    Label(vm.isRunningPester ? vm.tr(.runningEllipsis) : vm.tr(.rerunTests), systemImage: "arrow.clockwise")
                }
                .disabled(vm.isRunningPester)
                .buttonStyle(.borderedProminent)

                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
            .padding(14)
            .background(.bar)

            Divider()

            if vm.isRunningPester {
                VStack(spacing: 10) {
                    ProgressView()
                    Text(vm.tr(.runningEllipsis))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let suite = vm.lastPesterSuiteResult {
                if suite.results.isEmpty {
                    ContentUnavailableView(
                        suite.rawOutput,
                        systemImage: "doc.text.magnifyingglass",
                        description: Text("Describe 'Math' { It 'adds numbers' { (2 + 2) | Should -Be 4 } }")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(suite.results) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: item.passed ? "checkmark.circle.fill" : "xmark.octagon.fill")
                                    .foregroundStyle(item.passed ? Color.green : Color.red)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(item.itName)
                                        .font(.system(size: 12.5, weight: .semibold))
                                    Text([item.describeBlock, item.contextBlock].compactMap { $0 }.joined(separator: " › "))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(item.durationMs) ms")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                Button("Ln \(item.lineNumber) ↗") {
                                    dismiss()
                                    vm.jumpToLine(item.lineNumber)
                                }
                                .controlSize(.mini)
                                .buttonStyle(.bordered)
                            }
                            if let fail = item.failureMessage, !fail.isEmpty {
                                Text(fail)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.red)
                                    .padding(.leading, 24)
                            }
                        }
                        .padding(.vertical, 3)
                    }
                    .listStyle(.inset(alternatesRowBackgrounds: true))
                }
            } else {
                Spacer()
            }
        }
        .frame(width: 640, height: 460)
    }
}

// MARK: - 4. BBEdit-Style Remote SFTP / SSH Browser Sheet (⌥⌘K)

public struct SFTPBrowserSheetView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var profileName: String = "Prod Server"
    @State private var host: String = ""
    @State private var portText: String = "22"
    @State private var username: String = NSUserName()
    @State private var currentRemotePath: String = "/"
    @State private var keyFilePath: String = "~/.ssh/id_ed25519"
    @State private var sessionPassword: String = ""
    @State private var entries: [SFTPRemoteEntry] = []
    @State private var isLoadingDir: Bool = false

    public init(vm: WorkspaceViewModel) {
        self.vm = vm
    }

    private var activeProfileDraft: SFTPConnectionProfile {
        SFTPConnectionProfile(
            name: profileName.trimmingCharacters(in: .whitespaces).isEmpty ? host : profileName,
            host: host.trimmingCharacters(in: .whitespacesAndNewlines),
            port: Int(portText) ?? 22,
            username: username.trimmingCharacters(in: .whitespacesAndNewlines),
            initialPath: currentRemotePath,
            keyFilePath: keyFilePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : keyFilePath
        )
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "network")
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.tr(.sftpSheetTitle))
                        .font(.headline)
                    Text(vm.tr(.sftpSheetSubtitle))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(vm.tr(.close)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
            }
            .padding(14)
            .background(.bar)

            Divider()

            HSplitView {
                // Saved SFTP Bookmarks Sidebar
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(vm.tr(.savedBookmarks))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button {
                            guard !host.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            vm.saveSftpProfile(activeProfileDraft)
                        } label: {
                            Image(systemName: "plus")
                        }
                        .buttonStyle(.borderless)
                        .controlSize(.small)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)

                    Divider()

                    if vm.sftpProfiles.isEmpty {
                        Text(vm.tr(.sftpNoBookmarksHint))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(12)
                        Spacer()
                    } else {
                        List {
                            ForEach(vm.sftpProfiles) { prof in
                                HStack {
                                    Button {
                                        loadProfile(prof)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(prof.name)
                                                .font(.system(size: 12, weight: .medium))
                                            Text("\(prof.username)@\(prof.host):\(prof.port)")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    Spacer()
                                    Button {
                                        vm.deleteSftpProfile(id: prof.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundStyle(.secondary)
                                    }
                                    .buttonStyle(.borderless)
                                    .controlSize(.mini)
                                }
                            }
                        }
                        .listStyle(.sidebar)
                    }
                }
                .frame(minWidth: 195, maxWidth: 230)

                // Connection GroupBox + Remote Directory Listing
                VStack(alignment: .leading, spacing: 10) {
                    GroupBox {
                        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
                            GridRow {
                                Text(vm.tr(.hostLabel))
                                    .font(.caption.weight(.semibold))
                                TextField("server.example.com", text: $host)
                                    .textFieldStyle(.roundedBorder)
                                Text(vm.tr(.portLabel))
                                    .font(.caption.weight(.semibold))
                                TextField("22", text: $portText)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 64)
                            }
                            GridRow {
                                Text(vm.tr(.userLabel))
                                    .font(.caption.weight(.semibold))
                                TextField("deploy", text: $username)
                                    .textFieldStyle(.roundedBorder)
                                Text(vm.tr(.bookmarkLabel))
                                    .font(.caption.weight(.semibold))
                                TextField("Prod", text: $profileName)
                                    .textFieldStyle(.roundedBorder)
                            }
                            GridRow {
                                Text(vm.tr(.sshKeyLabel))
                                    .font(.caption.weight(.semibold))
                                TextField("~/.ssh/id_ed25519", text: $keyFilePath)
                                    .textFieldStyle(.roundedBorder)
                                Text(vm.tr(.passwordLabel))
                                    .font(.caption.weight(.semibold))
                                SecureField("••••••", text: $sessionPassword)
                                    .textFieldStyle(.roundedBorder)
                            }
                        }
                        .padding(4)
                    }

                    HStack(spacing: 8) {
                        Button {
                            let parent = RemoteSFTPEngine.parentRemotePath(of: currentRemotePath)
                            currentRemotePath = parent
                            fetchDirectory(path: parent)
                        } label: {
                            Image(systemName: "arrow.up")
                        }
                        .disabled(currentRemotePath == "/" || isLoadingDir)
                        .buttonStyle(.bordered)

                        TextField("/var/www", text: $currentRemotePath)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12, design: .monospaced))
                            .onSubmit {
                                fetchDirectory(path: currentRemotePath)
                            }

                        Button {
                            fetchDirectory(path: currentRemotePath)
                        } label: {
                            Label(isLoadingDir ? vm.tr(.connectingEllipsis) : vm.tr(.browseAction), systemImage: "arrow.clockwise")
                        }
                        .disabled(host.trimmingCharacters(in: .whitespaces).isEmpty || isLoadingDir)
                        .buttonStyle(.borderedProminent)
                    }

                    if let err = vm.sftpErrorMessage {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .lineLimit(2)
                    }

                    if isLoadingDir || vm.isSftpBusy {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text(vm.tr(.connectingEllipsis))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if entries.isEmpty {
                        ContentUnavailableView(
                            vm.tr(.sftpSheetTitle),
                            systemImage: "externaldrive.connected.to.line.below",
                            description: Text(vm.tr(.sftpEmptyBrowseHint))
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List(entries) { entry in
                            HStack(spacing: 8) {
                                Image(systemName: entry.isDirectory ? "folder.fill" : SyntaxLanguage.fromFileName(entry.name).sfSymbolName)
                                    .foregroundStyle(entry.isDirectory ? Color.accentColor : Color.secondary)
                                Text(entry.name)
                                    .font(.system(size: 12, weight: entry.isDirectory ? .semibold : .regular, design: .monospaced))
                                Spacer()
                                if !entry.isDirectory {
                                    Text(ByteCountFormatter.string(fromByteCount: entry.sizeBytes, countStyle: .file))
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                Text(entry.permissions)
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(.tertiary)
                                Button(entry.isDirectory ? vm.tr(.openDirectoryAction) : vm.tr(.editAction)) {
                                    if entry.isDirectory {
                                        currentRemotePath = entry.fullPath
                                        fetchDirectory(path: entry.fullPath)
                                    } else {
                                        vm.openRemoteSftpFile(
                                            profile: activeProfileDraft,
                                            entry: entry,
                                            sessionPassword: sessionPassword.isEmpty ? nil : sessionPassword
                                        )
                                    }
                                }
                                .controlSize(.mini)
                                .buttonStyle(.bordered)
                            }
                        }
                        .listStyle(.inset(alternatesRowBackgrounds: true))
                    }
                }
                .padding(14)
            }
        }
        .frame(width: 760, height: 520)
        .onAppear {
            if let first = vm.sftpProfiles.first, host.isEmpty {
                loadProfile(first)
            }
        }
    }

    private func loadProfile(_ prof: SFTPConnectionProfile) {
        profileName = prof.name
        host = prof.host
        portText = "\(prof.port)"
        username = prof.username
        currentRemotePath = prof.initialPath
        keyFilePath = prof.keyFilePath ?? ""
    }

    private func fetchDirectory(path: String) {
        let draft = activeProfileDraft
        let pwd = sessionPassword.isEmpty ? nil : sessionPassword
        isLoadingDir = true
        vm.sftpErrorMessage = nil

        Task {
            let result = await Task.detached(priority: .userInitiated) { () -> Result<[SFTPRemoteEntry], Error> in
                do {
                    return .success(try RemoteSFTPEngine.listRemoteDirectory(profile: draft, directoryPath: path, password: pwd))
                } catch {
                    return .failure(error)
                }
            }.value
            await MainActor.run {
                isLoadingDir = false
                switch result {
                case .success(let list):
                    entries = list
                case .failure(let error):
                    vm.sftpErrorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - 5. Native macOS Structured CSV / TSV / JSON Data Grid Inspector (⌃⇧G)

public struct StructuredDataGridView: View {
    public let document: EditorDocument
    public let language: AppLanguage
    public let onUpdateContent: (String) -> Void
    public let onExitGrid: () -> Void

    @State private var filterQuery: String = ""
    @State private var sortColumnIndex: Int? = nil
    @State private var sortAscending: Bool = true

    public init(
        document: EditorDocument,
        language: AppLanguage = .system,
        onUpdateContent: @escaping (String) -> Void,
        onExitGrid: @escaping () -> Void
    ) {
        self.document = document
        self.language = language
        self.onUpdateContent = onUpdateContent
        self.onExitGrid = onExitGrid
    }

    private var parsedTable: DataGridTable {
        StructuredDataGridEngine.parseTable(
            from: document.content,
            language: document.language,
            fileName: document.title
        ) ?? DataGridTable(headers: ["Column1"], rows: [])
    }

    private var formatBadge: String {
        let tbl = parsedTable
        if tbl.isJsonArray { return "JSON Object Array" }
        switch tbl.delimiter {
        case "\t": return "TSV (Tab)"
        case ";": return "CSV (Semicolon)"
        case "|": return "PSV (Pipe)"
        default: return "CSV (Comma)"
        }
    }

    public var body: some View {
        let table = parsedTable
        let visibleRows = StructuredDataGridEngine.filterRows(table, query: filterQuery)
        let altColors = NSColor.alternatingContentBackgroundColors

        VStack(spacing: 0) {
            // Native macOS Grid Bar
            HStack(spacing: 10) {
                Label(formatBadge, systemImage: "tablecells")
                    .font(.caption.weight(.semibold))
                Text("• \(table.rows.count) rows × \(table.headers.count) cols")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)

                TextField(LocalizationCatalog.tr(.filterRowsPlaceholder, language: language), text: $filterQuery)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.small)
                    .frame(width: 190)

                Spacer()

                Button {
                    let next = StructuredDataGridEngine.appendEmptyRow(table)
                    onUpdateContent(StructuredDataGridEngine.serializeTable(next))
                } label: {
                    Label(LocalizationCatalog.tr(.addRowAction, language: language), systemImage: "plus")
                }
                .controlSize(.small)
                .buttonStyle(.bordered)

                Button {
                    onExitGrid()
                } label: {
                    Label(LocalizationCatalog.tr(.codeViewAction, language: language), systemImage: "chevron.left.forwardslash.chevron.right")
                }
                .controlSize(.small)
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.bar)

            Divider()

            // Native macOS Alternating-Row Tabular Content Area
            ScrollView([.horizontal, .vertical]) {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    Section {
                        ForEach(Array(visibleRows.enumerated()), id: \.element.originalRowIndex) { displayIdx, item in
                            let rowBg = altColors.isEmpty
                                ? Color(nsColor: .textBackgroundColor)
                                : Color(nsColor: altColors[displayIdx % altColors.count])

                            HStack(spacing: 0) {
                                Text("\(item.originalRowIndex + 1)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 46, alignment: .trailing)
                                    .padding(.trailing, 8)

                                ForEach(0..<table.headers.count, id: \.self) { colIdx in
                                    let cellText = colIdx < item.cells.count ? item.cells[colIdx] : ""
                                    TextField(
                                        "",
                                        text: Binding(
                                            get: { cellText },
                                            set: { newVal in
                                                let updated = StructuredDataGridEngine.updateCell(
                                                    table,
                                                    rowIndex: item.originalRowIndex,
                                                    columnIndex: colIdx,
                                                    newValue: newVal
                                                )
                                                onUpdateContent(StructuredDataGridEngine.serializeTable(updated))
                                            }
                                        )
                                    )
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 12, design: .monospaced))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .frame(width: 175, alignment: .leading)
                                    .overlay(alignment: .trailing) {
                                        Rectangle()
                                            .fill(Color(nsColor: .gridColor))
                                            .frame(width: 1)
                                    }
                                }

                                Button {
                                    let updated = StructuredDataGridEngine.deleteRow(table, rowIndex: item.originalRowIndex)
                                    onUpdateContent(StructuredDataGridEngine.serializeTable(updated))
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.borderless)
                                .controlSize(.mini)
                                .padding(.horizontal, 10)
                            }
                            .background(rowBg)
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(Color(nsColor: .gridColor))
                                    .frame(height: 1)
                            }
                        }
                    } header: {
                        HStack(spacing: 0) {
                            Text("#")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.secondary)
                                .frame(width: 46, alignment: .trailing)
                                .padding(.trailing, 8)

                            ForEach(Array(table.headers.enumerated()), id: \.offset) { colIdx, header in
                                Button {
                                    if sortColumnIndex == colIdx {
                                        sortAscending.toggle()
                                    } else {
                                        sortColumnIndex = colIdx
                                        sortAscending = true
                                    }
                                    let sorted = StructuredDataGridEngine.sortTable(table, columnIndex: colIdx, ascending: sortAscending)
                                    onUpdateContent(StructuredDataGridEngine.serializeTable(sorted))
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(header)
                                            .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                                            .lineLimit(1)
                                        if sortColumnIndex == colIdx {
                                            Image(systemName: sortAscending ? "chevron.up" : "chevron.down")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundStyle(Color.accentColor)
                                        }
                                        Spacer()
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                                    .frame(width: 175, alignment: .leading)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .overlay(alignment: .trailing) {
                                    Rectangle()
                                        .fill(Color(nsColor: .separatorColor))
                                        .frame(width: 1)
                                }
                            }
                            Spacer(minLength: 32)
                        }
                        .background(.bar)
                        .overlay(alignment: .bottom) {
                            Divider()
                        }
                    }
                }
            }
            .background(Color(nsColor: .controlBackgroundColor))
        }
    }
}

// MARK: - 6. Live Offline Markdown / HTML Split Preview Pane (⌃⌘P)

public struct LiveWebPreviewPane: NSViewRepresentable {
    public let html: String

    public init(html: String) {
        self.html = html
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    public func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let pagePrefs = WKWebpagePreferences()
        pagePrefs.allowsContentJavaScript = false
        config.defaultWebpagePreferences = pagePrefs

        let webView = WKWebView(frame: .zero, configuration: config)
        context.coordinator.lastHTML = html
        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }

    public func updateNSView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.lastHTML != html else { return }
        context.coordinator.lastHTML = html
        webView.loadHTMLString(html, baseURL: nil)
    }

    public final class Coordinator {
        var lastHTML: String = ""
    }
}
