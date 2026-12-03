import AppKit
import GravityEditCore
import SwiftUI

public struct GravityEditMenuCommands: Commands {
    @ObservedObject var vm: WorkspaceViewModel
    @ObservedObject var updateManager: SparkleUpdateManager

    public init(vm: WorkspaceViewModel, updateManager: SparkleUpdateManager) {
        self.vm = vm
        self.updateManager = updateManager
    }

    public var body: some Commands {
        // 1. Application Menu: Check for Updates… right after About / Settings per Apple HIG
        CommandGroup(after: .appInfo) {
            Button(vm.tr(.checkForUpdates)) {
                updateManager.openSoftwareUpdateCenter()
            }
            .keyboardShortcut("u", modifiers: [.command, .option])
        }

        // 2. File Menu
        CommandGroup(replacing: .newItem) {
            Button(vm.tr(.newDocument)) {
                vm.createInstantUntitledTab()
            }
            .keyboardShortcut("n", modifiers: [.command])

            Button(vm.tr(.newFromTemplateMenu)) {
                vm.showNewDocumentSheet = true
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])

            Button(vm.tr(.quickNewPowerShell)) {
                vm.createNewDocument(language: .powershell, includeStarterTemplate: true)
            }
            .keyboardShortcut("n", modifiers: [.command, .option])

            Divider()

            Button(vm.tr(.openFile)) {
                vm.openDocumentWithPanel()
            }
            .keyboardShortcut("o", modifiers: [.command])

            Button(vm.tr(.mountFolder)) {
                vm.mountProjectFolderWithPanel()
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])

            Button(vm.tr(.openRemoteSftpMenu)) {
                vm.openSftpBrowser()
            }
            .keyboardShortcut("k", modifiers: [.command, .option])

            Menu(vm.tr(.openRecent)) {
                if vm.recentFilePaths.isEmpty {
                    Text(vm.tr(.noRecentDocuments))
                } else {
                    ForEach(vm.recentFilePaths, id: \.self) { path in
                        Button((path as NSString).lastPathComponent + " — " + ((path as NSString).deletingLastPathComponent as NSString).abbreviatingWithTildeInPath) {
                            vm.openRecentFile(path: path)
                        }
                    }
                    Divider()
                    Button(vm.tr(.clearRecentMenu)) {
                        vm.clearRecentFiles()
                    }
                }
            }
        }

        CommandGroup(replacing: .saveItem) {
            Button(vm.tr(.save)) {
                _ = vm.saveFocusedDocument()
            }
            .keyboardShortcut("s", modifiers: [.command])

            Button(vm.tr(.saveAs)) {
                _ = vm.saveFocusedDocumentAs()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])

            Divider()

            Button(vm.tr(.closeActiveTab)) {
                vm.closeDocument(id: vm.focusedDocumentId)
            }
            .keyboardShortcut("w", modifiers: [.command])
        }

        // 3. Edit Menu Code & Line Actions
        CommandGroup(after: .textEditing) {
            Divider()
            Button(vm.tr(.duplicateLine)) {
                vm.duplicateCurrentLine()
            }
            .keyboardShortcut("d", modifiers: [.command])

            Button(vm.tr(.moveLineUp)) {
                vm.moveSelectedLines(up: true)
            }
            .keyboardShortcut(.upArrow, modifiers: [.option])

            Button(vm.tr(.moveLineDown)) {
                vm.moveSelectedLines(up: false)
            }
            .keyboardShortcut(.downArrow, modifiers: [.option])

            Button(vm.tr(.joinLines)) {
                vm.joinSelectedOrCurrentLines()
            }
            .keyboardShortcut("j", modifiers: [.command])

            Button(vm.tr(.deleteLine)) {
                vm.deleteCurrentLine()
            }
            .keyboardShortcut("k", modifiers: [.command, .control])

            Button(vm.tr(.selectCurrentLine)) {
                vm.selectCurrentLine()
            }
            .keyboardShortcut("l", modifiers: [.command])

            Divider()

            Button(vm.tr(.toggleLineComment)) {
                vm.toggleCommentOnSelection()
            }
            .keyboardShortcut("/", modifiers: [.command])

            Button(vm.tr(.indentSelection)) {
                vm.indentSelection(outdent: false)
            }
            .keyboardShortcut("]", modifiers: [.command])

            Button(vm.tr(.outdentSelection)) {
                vm.indentSelection(outdent: true)
            }
            .keyboardShortcut("[", modifiers: [.command])

            Divider()

            Button(vm.tr(.columnBlockEditMenu)) {
                vm.openColumnEditSheet()
            }
            .keyboardShortcut("b", modifiers: [.control, .shift])
        }

        // 4. Dedicated Search Menu
        CommandMenu(vm.tr(.menuSearch)) {
            Button(vm.tr(.inlineFindBarMenu)) {
                vm.openInlineFindBar(withReplace: false)
            }
            .keyboardShortcut("f", modifiers: [.command])

            Button(vm.tr(.advancedFindSheetMenu)) {
                vm.findSheetInitialTab = .document
                vm.showFindReplaceSheet = true
            }
            .keyboardShortcut("f", modifiers: [.command, .option])

            Button(vm.tr(.searchOpenTabsBtn)) {
                vm.findSheetInitialTab = .openTabs
                vm.runOpenTabsSearch()
                vm.showFindReplaceSheet = true
            }

            Button(vm.tr(.multiFileSearchMenu)) {
                vm.findSheetInitialTab = .directory
                vm.showFindReplaceSheet = true
            }
            .keyboardShortcut("f", modifiers: [.command, .shift])

            Button(vm.tr(.regexPlaygroundMenu)) {
                vm.findSheetInitialTab = .playground
                vm.showFindReplaceSheet = true
            }
            .keyboardShortcut("r", modifiers: [.command, .option])

            Divider()

            Menu(vm.tr(.styleTokensMenu)) {
                ForEach(TokenHighlightStyle.allCases) { style in
                    Button(vm.trf(.markStyleFormat, style.styleNumber)) {
                        vm.markSelectionOrWordWithStyle(style)
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(style.styleNumber)")), modifiers: [.control])
                }
                Divider()
                ForEach(TokenHighlightStyle.allCases) { style in
                    Button(vm.trf(.clearStyleFormat, style.styleNumber)) {
                        vm.clearStyleMarks(style)
                    }
                }
                Divider()
                Button(vm.tr(.clearAllStyles)) {
                    vm.clearStyleMarks(nil)
                }
            }

            Divider()

            Button(vm.tr(.findNext)) {
                vm.findNextMatch(forward: true)
            }
            .keyboardShortcut("g", modifiers: [.command])

            Button(vm.tr(.findPrevious)) {
                vm.findNextMatch(forward: false)
            }
            .keyboardShortcut("g", modifiers: [.command, .shift])

            Divider()

            Button(vm.tr(.goToLine)) {
                vm.showGoToLinePopover = true
            }
            .keyboardShortcut("l", modifiers: [.control])

            Button(vm.tr(.jumpToFunctionOutline)) {
                vm.revealSidebar(section: .functionOutline)
            }
            .keyboardShortcut("j", modifiers: [.command, .shift])

            Divider()

            Menu(vm.tr(.bookmarkLinesMenu)) {
                Button(vm.tr(.toggleBookmark)) {
                    vm.toggleBookmarkOnCurrentLine()
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF2FunctionKey)!)), modifiers: [.command])

                Button(vm.tr(.nextBookmark)) {
                    vm.jumpToNextBookmark(forward: true)
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF2FunctionKey)!)), modifiers: [])

                Button(vm.tr(.previousBookmark)) {
                    vm.jumpToNextBookmark(forward: false)
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF2FunctionKey)!)), modifiers: [.shift])

                Divider()

                Button(vm.tr(.bookmarkMatchingLines)) {
                    vm.bookmarkMatchingLinesInDocument()
                }

                Button(vm.tr(.copyBookmarkedLines)) {
                    vm.copyBookmarkedLinesInDocument()
                }

                Button(vm.tr(.cutBookmarkedLines)) {
                    vm.cutBookmarkedLinesInDocument()
                }

                Button(vm.tr(.deleteBookmarkedLines)) {
                    vm.deleteBookmarkedLinesInDocument()
                }

                Button(vm.tr(.keepOnlyBookmarkedLines)) {
                    vm.keepOnlyBookmarkedLinesInDocument()
                }

                Divider()

                Button(vm.tr(.invertBookmarks)) {
                    vm.invertBookmarksInFocusedDocument()
                }

                Button(vm.tr(.clearBookmarks)) {
                    vm.clearBookmarksInFocusedDocument()
                }
            }
        }

        // 5. Dedicated BBEdit "Text" Menu (All 14 BBEdit Operations + Base64/URL Utilities)
        CommandMenu(vm.tr(.menuText)) {
            Button(vm.tr(.openTextFactoryMenu)) {
                vm.showTextFactorySheet = true
            }
            .keyboardShortcut("t", modifiers: [.command, .shift])

            Divider()

            Menu(vm.tr(.changeCase)) {
                ForEach(CaseTransformMode.allCases, id: \.self) { mode in
                    Button(mode.rawValue) {
                        vm.applyQuickStepToSelectionOrDocument(
                            TextFactoryStep(operationType: .changeCase, caseMode: mode)
                        )
                    }
                }
            }

            Menu(vm.tr(.sortLines)) {
                Button(vm.tr(.sortAscending)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .sortLines, sortDirection: .ascending))
                }
                Button(vm.tr(.sortDescending)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .sortLines, sortDirection: .descending))
                }
                Button(vm.tr(.sortNaturalAscending)) {
                    vm.applyEncodingUtility(
                        { TextTransformEngine.sortLinesNatural($0, ascending: true) },
                        label: vm.tr(.sortNaturalAscending),
                        macroOperation: .sortNaturalAscending
                    )
                }
                Button(vm.tr(.sortNaturalDescending)) {
                    vm.applyEncodingUtility(
                        { TextTransformEngine.sortLinesNatural($0, ascending: false) },
                        label: vm.tr(.sortNaturalDescending),
                        macroOperation: .sortNaturalDescending
                    )
                }
                Button(vm.tr(.sortNumerically)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .sortLines, sortDirection: .ascending, sortNumeric: true))
                }
                Button(vm.tr(.reverseLineOrder)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .sortLines, sortDirection: .reverseOnly))
                }
            }

            Menu(vm.tr(.blankOperationsMenu)) {
                Button(vm.tr(.stripTrailingWhitespace)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .stripTrailingWhitespace))
                }
                Button(vm.tr(.trimLeadingWhitespace)) {
                    vm.applyEncodingUtility(
                        TextTransformEngine.trimLeadingWhitespace,
                        label: vm.tr(.trimLeadingWhitespace),
                        macroOperation: .trimLeadingWhitespace
                    )
                }
                Button(vm.tr(.trimLeadingAndTrailing)) {
                    vm.applyEncodingUtility(
                        TextTransformEngine.trimLeadingAndTrailingWhitespace,
                        label: vm.tr(.trimLeadingAndTrailing),
                        macroOperation: .trimBothWhitespace
                    )
                }
                Divider()
                Button(vm.tr(.removeEmptyLinesStrict)) {
                    vm.applyEncodingUtility(
                        { TextTransformEngine.removeEmptyLines($0, includeWhitespaceOnly: false) },
                        label: vm.tr(.removeEmptyLinesStrict),
                        macroOperation: .removeEmptyLines
                    )
                }
                Button(vm.tr(.removeBlankLines)) {
                    vm.applyEncodingUtility(
                        { TextTransformEngine.removeEmptyLines($0, includeWhitespaceOnly: true) },
                        label: vm.tr(.removeBlankLines),
                        macroOperation: .removeBlankLines
                    )
                }
                Divider()
                Button(vm.tr(.eolToSpace)) {
                    vm.applyEncodingUtility(
                        TextTransformEngine.eolToSpace,
                        label: vm.tr(.eolToSpace),
                        macroOperation: .eolToSpace
                    )
                }
                Button(vm.tr(.removeUnnecessaryBlankAndEol)) {
                    vm.applyEncodingUtility(
                        TextTransformEngine.removeUnnecessaryBlankAndEol,
                        label: vm.tr(.removeUnnecessaryBlankAndEol),
                        macroOperation: .collapseBlankAndEol
                    )
                }
            }

            Menu(vm.tr(.processDuplicateLines)) {
                ForEach(DuplicateLineMode.allCases, id: \.self) { mode in
                    Button(mode.rawValue) {
                        vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .processDuplicateLines, duplicateMode: mode))
                    }
                }
            }

            Menu(vm.tr(.prefixSuffixLines)) {
                Button(vm.tr(.quoteSingleLines)) {
                    vm.applyQuickStepToSelectionOrDocument(
                        TextFactoryStep(operationType: .prefixSuffixLines, prefixSuffixAction: .insert, linePrefix: "'", lineSuffix: "',")
                    )
                }
                Button(vm.tr(.bulletLines)) {
                    vm.applyQuickStepToSelectionOrDocument(
                        TextFactoryStep(operationType: .prefixSuffixLines, prefixSuffixAction: .insert, linePrefix: "- ", lineSuffix: "")
                    )
                }
                Divider()
                Button(vm.tr(.customPrefixSuffixMenu)) {
                    vm.textFactorySteps = [TextFactoryStep(operationType: .prefixSuffixLines, enabled: true)]
                    vm.showTextFactorySheet = true
                }
            }

            Menu(vm.tr(.processLinesContaining)) {
                Button(vm.tr(.removeBlankLines)) {
                    vm.applyQuickStepToSelectionOrDocument(
                        TextFactoryStep(operationType: .processLinesContaining, matchingLinesAction: .deleteMatching, matchingPattern: #"^\s*$"#, matchingUseRegex: true)
                    )
                }
                Button(vm.tr(.configurePatternMenu)) {
                    vm.textFactorySteps = [TextFactoryStep(operationType: .processLinesContaining, enabled: true)]
                    vm.showTextFactorySheet = true
                }
            }

            Button(vm.tr(.stripTrailingWhitespace)) {
                vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .stripTrailingWhitespace))
            }

            Button(vm.tr(.zapGremlinsMenu)) {
                vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .zapGremlins))
            }

            Menu(vm.tr(.tabsAndIndentation)) {
                Button(vm.tr(.detabMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .entabDetab, tabConversionMode: .detabTabsToSpaces, tabWidth: vm.tabWidth))
                }
                Button(vm.tr(.entabMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .entabDetab, tabConversionMode: .entabSpacesToTabs, tabWidth: vm.tabWidth))
                }
            }

            Menu(vm.tr(.wrapAndLineNumbers)) {
                Button(vm.tr(.hardWrap80Menu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .hardWrapUnwrap, wrapMode: .hardWrap, wrapColumnWidth: 80))
                }
                Button(vm.tr(.unwrapParagraphsMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .hardWrapUnwrap, wrapMode: .unwrapRemoveLineBreaks))
                }
                Divider()
                Button(vm.tr(.addZeroPaddedLineNumbers)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .addRemoveLineNumbers, lineNumberAction: .addNumbers))
                }
                Button(vm.tr(.removeLineNumbersMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .addRemoveLineNumbers, lineNumberAction: .removeNumbers))
                }
            }

            Menu(vm.tr(.quotesAndCanonize)) {
                Button(vm.tr(.straightenQuotesMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .educateStraightenQuotes, quoteMode: .straightenQuotes))
                }
                Button(vm.tr(.educateQuotesMenu)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .educateStraightenQuotes, quoteMode: .educateCurlyQuotes))
                }
                Divider()
                Button(vm.tr(.canonizePowerShellAliases)) {
                    vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .canonizeReplaceTable))
                }
            }

            Menu(vm.tr(.convertLineEndings)) {
                ForEach(LineEnding.allCases) { le in
                    Button(le.displayName) {
                        vm.applyQuickStepToSelectionOrDocument(
                            TextFactoryStep(operationType: .convertLineEndings, targetLineEnding: le)
                        )
                    }
                }
            }

            Menu(vm.tr(.encodeDecodeMenu)) {
                Button(vm.tr(.base64Encode)) {
                    vm.applyEncodingUtility(TextTransformEngine.base64Encode, label: vm.tr(.base64Encode))
                }
                Button(vm.tr(.base64Decode)) {
                    vm.applyEncodingUtility(TextTransformEngine.base64Decode, label: vm.tr(.base64Decode), validateBase64: true)
                }
                Divider()
                Button(vm.tr(.urlEncode)) {
                    vm.applyEncodingUtility(TextTransformEngine.urlEncode, label: vm.tr(.urlEncode))
                }
                Button(vm.tr(.urlDecode)) {
                    vm.applyEncodingUtility(TextTransformEngine.urlDecode, label: vm.tr(.urlDecode))
                }
            }

            Divider()

            Button(vm.tr(.formatPrettifyDocument)) {
                vm.applyQuickStepToSelectionOrDocument(TextFactoryStep(operationType: .formatPrettify))
            }
            .keyboardShortcut("f", modifiers: [.control, .option])
        }

        // 5b. Dedicated Notepad++ "Macro" Menu
        CommandMenu(vm.tr(.menuMacro)) {
            Button(vm.isRecordingMacro ? vm.tr(.stopRecordingMacro) : vm.tr(.startRecordingMacro)) {
                vm.toggleMacroRecording()
            }
            .keyboardShortcut("r", modifiers: [.control, .shift])

            Button(vm.tr(.playRecordedMacro)) {
                vm.playRecordedOrLastMacro(repeatCount: 1, untilEndOfFile: false)
            }
            .keyboardShortcut("p", modifiers: [.control, .shift])

            Button(vm.tr(.runMacroMultipleTimes)) {
                vm.showMacroSheet = true
            }

            Button(vm.tr(.saveCurrentMacroMenu)) {
                vm.showMacroSheet = true
            }
            .disabled(vm.recordedMacroActions.isEmpty)

            Divider()

            ForEach(vm.allMacros) { macro in
                Button(macro.name) {
                    vm.runMacro(macro, repeatCount: 1, untilEndOfFile: false)
                }
            }
        }

        // 6. View Menu Additions (including Instant 6-Language Switcher!)
        CommandGroup(after: .toolbar) {
            Toggle(vm.tr(.softWrap), isOn: $vm.softWrap)
                .keyboardShortcut("z", modifiers: [.option])
            Toggle(vm.tr(.showInvisibles), isOn: $vm.showInvisibles)
            Toggle(vm.tr(.lineNumbers), isOn: $vm.showLineNumbers)
            Toggle(vm.tr(.pageGuide), isOn: $vm.showPageGuides)
            Toggle(vm.tr(.highlightCurrentLine), isOn: $vm.highlightCurrentLine)
            Toggle(vm.tr(.documentMapMenu), isOn: $vm.showDocumentMap)
                .keyboardShortcut("m", modifiers: [.control, .shift])
            Toggle(
                vm.tr(.readOnlyMode),
                isOn: Binding(
                    get: { vm.focusedDocument?.isReadOnly == true },
                    set: { _ in vm.toggleReadOnly(documentId: vm.focusedDocumentId) }
                )
            )

            Divider()

            Button(vm.tr(.splitSingle)) { vm.splitMode = .none; vm.refreshActiveAnalysisImmediate() }
                .keyboardShortcut("1", modifiers: [.command, .option])
            Button(vm.tr(.splitVertical)) { vm.splitMode = .vertical; vm.refreshActiveAnalysisImmediate() }
                .keyboardShortcut("2", modifiers: [.command, .option])
            Button(vm.tr(.splitHorizontal)) { vm.splitMode = .horizontal; vm.refreshActiveAnalysisImmediate() }
                .keyboardShortcut("3", modifiers: [.command, .option])

            Divider()

            Button(vm.tr(.foldAllRegions)) { vm.foldAllInFocusedDocument() }
                .keyboardShortcut("[", modifiers: [.command, .option])
            Button(vm.tr(.unfoldAllRegions)) { vm.unfoldAllInFocusedDocument() }
                .keyboardShortcut("]", modifiers: [.command, .option])

            Divider()

            Button(vm.tr(.toggleDataGrid)) {
                vm.toggleDataGridMode()
            }
            .keyboardShortcut("g", modifiers: [.control, .shift])

            Button(vm.tr(.toggleLivePreview)) {
                vm.toggleLiveMarkdownPreview()
            }
            .keyboardShortcut("p", modifiers: [.command, .control])

            Divider()

            Menu(vm.tr(.syntaxAndFileType)) {
                let currentLang = vm.focusedDocument?.language
                ForEach(SyntaxLanguage.allCases) { lang in
                    Button {
                        vm.setFocusedLanguage(lang)
                    } label: {
                        HStack {
                            Text("\(lang.displayName) (.\(lang.primaryExtension))")
                            if lang == currentLang { Image(systemName: "checkmark") }
                        }
                    }
                }
            }

            Menu(vm.tr(.interfaceLanguage)) {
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
            }

            Divider()

            Button(vm.tr(.zoomIn)) { vm.zoomIn() }
                .keyboardShortcut("=", modifiers: [.command])
            Button(vm.tr(.zoomOut)) { vm.zoomOut() }
                .keyboardShortcut("-", modifiers: [.command])
            Button(vm.tr(.actualSize100)) { vm.zoomReset() }
                .keyboardShortcut("0", modifiers: [.command])
        }

        // 7. Tools Menu (Text & File Utilities first, PowerShell Tools grouped cleanly)
        CommandMenu(vm.tr(.menuTools)) {
            Button(vm.tr(.commandPalette)) {
                vm.showCommandPalette.toggle()
            }
            .keyboardShortcut("p", modifiers: [.command, .shift])

            Button(vm.tr(.converterHashHexMenu)) {
                vm.showConverterHexSheet = true
            }
            .keyboardShortcut("h", modifiers: [.control, .shift])

            Button(vm.tr(.compareDiff)) {
                vm.openDiffTool()
            }
            .keyboardShortcut("d", modifiers: [.command, .control])

            Button(vm.tr(.clippingsAndSnippetsMenu)) {
                vm.showClippingsSheet = true
            }
            .keyboardShortcut("c", modifiers: [.command, .control])

            Button(vm.tr(.toggleLiveTailMenu)) {
                vm.toggleLiveTailOnFocusedDocument()
            }
            .keyboardShortcut("l", modifiers: [.command, .control])

            Button(vm.tr(.reloadFromDisk)) {
                vm.reloadFocusedDocumentFromDisk()
            }

            Menu(vm.tr(.gitWorkbenchMenu)) {
                Button(vm.tr(.gitCompareWithHead)) {
                    vm.compareFocusedFileWithGitHead()
                }
                Button(vm.tr(.gitStageActiveFile)) {
                    vm.stageFocusedFileInGit()
                }
                Divider()
                Button(vm.tr(.gitRevertActiveFile)) {
                    vm.revertFocusedFileToBaseline()
                }
                Button(vm.tr(.gitRefreshStatus)) {
                    vm.refreshGitContextIfNeeded(force: true)
                }
            }

            Divider()

            Menu(vm.tr(.powerShellToolsMenu)) {
                Button(vm.tr(.runPowerShellScript)) {
                    vm.runActiveScript()
                }
                .keyboardShortcut("r", modifiers: [.command])

                Button(vm.tr(.runSelectionOrLine)) {
                    vm.runSelectionOrCurrentLine()
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF8FunctionKey)!)), modifiers: [])

                Button(vm.tr(.evaluateWorksheetInline)) {
                    vm.evaluateWorksheetInline()
                }
                .keyboardShortcut(.return, modifiers: [.control])

                Button(vm.showRunnerDrawer ? vm.tr(.hideOutputDrawer) : vm.tr(.showOutputDrawer)) {
                    vm.showRunnerDrawer.toggle()
                }
                .keyboardShortcut("y", modifiers: [.command, .control])

                Divider()

                Button(vm.tr(.psShowCommandMenu)) {
                    vm.openParameterFormBuilder()
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])

                Button(vm.tr(.runPesterMenu)) {
                    vm.openAndRunPesterSuite()
                }
                .keyboardShortcut("t", modifiers: [.control, .shift])

                Button(vm.tr(.psQuickHelpMenu)) {
                    vm.openQuickHelpForCursorOrSelection()
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF1FunctionKey)!)), modifiers: [])

                Divider()

                Button(vm.tr(.psDiagnosticsMenu)) {
                    vm.showDiagnosticsSheet = true
                }

                Button(vm.tr(.quickFixAll)) {
                    vm.applyAllQuickFixes()
                }
                .keyboardShortcut("f", modifiers: [.option, .shift])
            }

            Divider()

            Button(vm.tr(.switchToScratchpadMenu)) {
                vm.switchToScratchpad()
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])

            Button(vm.tr(.copyGravityCliCommand)) {
                vm.copyGravityCLIInstallCommand()
            }
        }

        // 8. Help Menu
        CommandGroup(replacing: .help) {
            Button(vm.tr(.githubRepositoryMenu)) {
                if let url = URL(string: "https://github.com/petrosvassiliou/GravityEdit") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button(vm.tr(.checkForUpdates)) {
                updateManager.openSoftwareUpdateCenter()
            }
        }
    }
}
