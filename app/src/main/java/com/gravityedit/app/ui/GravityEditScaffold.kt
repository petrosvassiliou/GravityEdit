package com.gravityedit.app.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.CompareArrows
import androidx.compose.material.icons.automirrored.filled.FormatIndentDecrease
import androidx.compose.material.icons.automirrored.filled.FormatIndentIncrease
import androidx.compose.material.icons.automirrored.filled.InsertDriveFile
import androidx.compose.material.icons.automirrored.filled.Notes
import androidx.compose.material.icons.automirrored.filled.Redo
import androidx.compose.material.icons.automirrored.filled.Undo
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.AutoFixHigh
import androidx.compose.material.icons.filled.Bookmark
import androidx.compose.material.icons.filled.BugReport
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Code
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.CreateNewFolder
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.FileOpen
import androidx.compose.material.icons.filled.Folder
import androidx.compose.material.icons.filled.FolderOpen
import androidx.compose.material.icons.filled.Functions
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Save
import androidx.compose.material.icons.filled.SaveAs
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.SelectAll
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Splitscreen
import androidx.compose.material.icons.filled.SystemUpdateAlt
import androidx.compose.material.icons.filled.Tag
import androidx.compose.material.icons.filled.Terminal
import androidx.compose.material.icons.filled.ViewColumn
import androidx.compose.material.icons.filled.ViewStream
import androidx.compose.material.icons.filled.ZoomIn
import androidx.compose.material.icons.filled.ZoomOut
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.DrawerValue
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalDrawerSheet
import androidx.compose.material3.ModalNavigationDrawer
import androidx.compose.material3.NavigationDrawerItem
import androidx.compose.material3.NavigationDrawerItemDefaults
import androidx.compose.material3.NavigationRail
import androidx.compose.material3.NavigationRailItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.SecondaryScrollableTabRow
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.VerticalDivider
import androidx.compose.material3.rememberDrawerState
import androidx.compose.material3.windowsizeclass.WindowSizeClass
import androidx.compose.material3.windowsizeclass.WindowWidthSizeClass
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEvent
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.isAltPressed
import androidx.compose.ui.input.key.isCtrlPressed
import androidx.compose.ui.input.key.isMetaPressed
import androidx.compose.ui.input.key.isShiftPressed
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onPreviewKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.gravityedit.app.R
import com.gravityedit.app.domain.engine.AppUpdateCheckStatus
import com.gravityedit.app.domain.engine.MarkdownPreviewRenderer
import com.gravityedit.app.domain.engine.PowerShellEngine
import com.gravityedit.app.domain.engine.ScriptOutputStreamKind
import com.gravityedit.app.domain.engine.StructuredDataGridEngine
import com.gravityedit.app.domain.engine.TextTransformEngine
import com.gravityedit.app.domain.model.AstSymbol
import com.gravityedit.app.domain.model.DiskBrowserNode
import com.gravityedit.app.domain.model.DocumentEncoding
import com.gravityedit.app.domain.model.EditorDocument
import com.gravityedit.app.domain.model.LineEnding
import com.gravityedit.app.domain.model.SplitViewMode
import com.gravityedit.app.domain.model.SyntaxLanguage
import com.gravityedit.app.domain.model.TabColorTag
import com.gravityedit.app.domain.model.TokenHighlightStyle
import com.gravityedit.app.domain.model.WorkspaceToolPanel
import com.gravityedit.app.ui.components.AppUpdateModal
import com.gravityedit.app.ui.components.ClippingsModal
import com.gravityedit.app.ui.components.ColumnBlockEditModal
import com.gravityedit.app.ui.components.CommandPaletteModal
import com.gravityedit.app.ui.components.ConverterHashHexModal
import com.gravityedit.app.ui.components.DocumentMapMinimap
import com.gravityedit.app.ui.components.EditorCanvas
import com.gravityedit.app.ui.components.FindReplaceModal
import com.gravityedit.app.ui.components.GoToLineDialog
import com.gravityedit.app.ui.components.InlineFindReplaceBar
import com.gravityedit.app.ui.components.LiveMarkdownHtmlPreviewPane
import com.gravityedit.app.ui.components.MacroManagerModal
import com.gravityedit.app.ui.components.NewDocumentDialog
import com.gravityedit.app.ui.components.ParameterFormModal
import com.gravityedit.app.ui.components.PesterRunnerModal
import com.gravityedit.app.ui.components.PowerShellAuxiliarySymbolRow
import com.gravityedit.app.ui.components.PowerShellDiagnosticsModal
import com.gravityedit.app.ui.components.QuickHelpModal
import com.gravityedit.app.ui.components.SettingsModal
import com.gravityedit.app.ui.components.SftpBrowserModal
import com.gravityedit.app.ui.components.SideBySideDiffModal
import com.gravityedit.app.ui.components.StructuredDataGridCanvas
import com.gravityedit.app.ui.components.TextFactoryModal
import com.gravityedit.app.ui.components.composeColor
import com.gravityedit.app.ui.theme.GravityThemeMode
import com.gravityedit.app.ui.theme.JetBrainsMonoFontFamily
import com.gravityedit.app.ui.viewmodel.GravityEditUiEvent
import com.gravityedit.app.ui.viewmodel.GravityEditUiState
import com.gravityedit.app.ui.viewmodel.GravityEditViewModel
import kotlinx.coroutines.launch

@Composable
fun GravityEditScaffold(
    windowSizeClass: WindowSizeClass,
    viewModel: GravityEditViewModel,
    onLaunchOpenFilePicker: () -> Unit,
    onLaunchSaveAsFilePicker: (documentId: String, suggestedName: String) -> Unit,
    onLaunchMountFolderPicker: () -> Unit
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val isDesktopExpanded = windowSizeClass.widthSizeClass != WindowWidthSizeClass.Compact

    var scrollEventTarget by remember { mutableStateOf<GravityEditUiEvent.ScrollToLine?>(null) }
    var functionMenuExpanded by remember { mutableStateOf(false) }
    val rootFocusRequester = remember { FocusRequester() }
    val snackbarHostState = remember { SnackbarHostState() }

    LaunchedEffect(viewModel) {
        viewModel.events.collect { event ->
            when (event) {
                GravityEditUiEvent.RequestOpenFilePicker -> onLaunchOpenFilePicker()
                is GravityEditUiEvent.RequestSaveAsFilePicker ->
                    onLaunchSaveAsFilePicker(event.documentId, event.suggestedFileName)
                GravityEditUiEvent.RequestMountFolderPicker -> onLaunchMountFolderPicker()
                is GravityEditUiEvent.ScrollToLine -> {
                    scrollEventTarget = event
                }
                is GravityEditUiEvent.ShowStatusToast -> {
                    snackbarHostState.showSnackbar(event.message)
                }
            }
        }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .systemBarsPadding()
            .focusRequester(rootFocusRequester)
            .onPreviewKeyEvent { keyEvent ->
                handleGlobalHardwareShortcuts(
                    event = keyEvent,
                    viewModel = viewModel,
                    onOpenFunctionNavigator = { functionMenuExpanded = true }
                )
            }
    ) {
        if (isDesktopExpanded) {
            GooglebookDesktopLayout(
                uiState = uiState,
                viewModel = viewModel,
                scrollEventTarget = scrollEventTarget,
                functionMenuExpanded = functionMenuExpanded,
                onFunctionMenuExpandedChange = { functionMenuExpanded = it }
            )
        } else {
            AndroidMobileCompactLayout(
                uiState = uiState,
                viewModel = viewModel,
                scrollEventTarget = scrollEventTarget,
                functionMenuExpanded = functionMenuExpanded,
                onFunctionMenuExpandedChange = { functionMenuExpanded = it }
            )
        }

        SnackbarHost(
            hostState = snackbarHostState,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .padding(bottom = 38.dp)
        )

        // Native Material 3 Dialogs on Expanded / ModalBottomSheets on Compact
        if (uiState.showNewDocumentDialog) {
            NewDocumentDialog(
                isCompactMobile = !isDesktopExpanded,
                nextUntitledNumber = uiState.nextUntitledNumber,
                onCreateDocument = { fileName, language, encoding, lineEnding, useStarterTemplate ->
                    viewModel.createNewDocument(
                        initialTitle = fileName,
                        language = language,
                        encoding = encoding,
                        lineEnding = lineEnding,
                        useStarterTemplate = useStarterTemplate
                    )
                },
                onDismiss = { viewModel.setNewDocumentDialogVisible(false) }
            )
        }

        if (uiState.showFindReplaceModal) {
            FindReplaceModal(
                isCompactMobile = !isDesktopExpanded,
                initialTab = uiState.findReplaceInitialTab,
                searchOptions = uiState.searchOptions,
                activeDocMatches = uiState.activeDocSearchMatches,
                currentMatchIndex = uiState.currentMatchIndex,
                multiFileMatches = uiState.multiFileSearchMatches,
                isMultiFileSearching = uiState.isMultiFileSearching,
                playgroundSampleText = uiState.playgroundSampleText,
                playgroundEvaluation = uiState.playgroundEvaluation,
                onUpdateOptions = viewModel::updateSearchOptions,
                onFindNext = viewModel::findNextMatch,
                onFindPrev = viewModel::findPreviousMatch,
                onReplaceCurrent = viewModel::replaceCurrentMatch,
                onReplaceAll = viewModel::replaceAllInActiveDocument,
                onExtractToNewFile = viewModel::extractMatchesToNewDocument,
                onRunMultiFileSearch = viewModel::runMultiFileSearch,
                onRunMultiFileReplace = { viewModel.runMultiFileReplace() },
                onOpenMultiFileMatch = { uriStr, lineNum ->
                    viewModel.openFileFromUri(android.net.Uri.parse(uriStr), jumpToLineNumber = lineNum)
                    viewModel.setFindReplaceModalVisible(false)
                },
                onJumpToMatchInActiveDoc = { match ->
                    viewModel.jumpToLine(match.lineNumber)
                },
                onUpdatePlaygroundSample = viewModel::updatePlaygroundSampleText,
                onDismiss = { viewModel.setFindReplaceModalVisible(false) },
                multiFileReplacePreviews = uiState.multiFileReplacePreviews,
                showMultiFileReplacePreview = uiState.showMultiFileReplacePreview,
                onPreviewMultiFileReplace = viewModel::previewMultiFileReplace,
                onToggleMultiFilePreviewSelection = viewModel::toggleMultiFilePreviewSelection,
                onCommitPreviewedMultiFileReplace = viewModel::commitPreviewedMultiFileReplace,
                onBookmarkMatchingLines = viewModel::bookmarkMatchingLinesInActiveDocument,
                onCopyBookmarkedLines = viewModel::copyBookmarkedLinesInActiveDocument,
                onCutBookmarkedLines = viewModel::cutBookmarkedLinesInActiveDocument,
                onDeleteBookmarkedLines = viewModel::deleteBookmarkedLinesInActiveDocument,
                onKeepOnlyBookmarkedLines = viewModel::keepOnlyBookmarkedLinesInActiveDocument,
                onInvertBookmarks = viewModel::invertBookmarksInActiveDocument,
                onClearBookmarks = viewModel::clearBookmarksInActiveDocument,
                openTabGroups = uiState.openTabSearchGroups,
                onRunOpenTabsSearch = viewModel::runOpenTabsSearch,
                onRunOpenTabsReplaceAll = viewModel::runOpenTabsReplaceAll,
                onJumpToOpenTabMatch = { docId, lineNum ->
                    viewModel.jumpToOpenTabMatch(docId, lineNum)
                    viewModel.setFindReplaceModalVisible(false)
                }
            )
        }

        if (uiState.showTextFactoryModal) {
            TextFactoryModal(
                isCompactMobile = !isDesktopExpanded,
                steps = uiState.textFactorySteps,
                onAddStep = viewModel::addTextFactoryStep,
                onUpdateStep = viewModel::updateTextFactoryStep,
                onRemoveStep = viewModel::removeTextFactoryStep,
                onMoveStepUp = viewModel::moveTextFactoryStepUp,
                onMoveStepDown = viewModel::moveTextFactoryStepDown,
                onRunPipeline = viewModel::runTextFactoryPipelineOnActiveDocument,
                onDismiss = { viewModel.setTextFactoryModalVisible(false) },
                scope = uiState.textFactoryScope,
                presets = uiState.savedTextFactoryPresets,
                onSelectScope = viewModel::setTextFactoryScope,
                onLoadPreset = viewModel::loadTextFactoryPreset,
                onSavePreset = viewModel::saveCurrentPipelineAsPreset
            )
        }

        if (uiState.showColumnEditModal) {
            val focusedDoc = uiState.focusedDocument
            if (focusedDoc != null) {
                ColumnBlockEditModal(
                    isCompactMobile = !isDesktopExpanded,
                    documentContent = focusedDoc.content,
                    maxLineCount = focusedDoc.lineCount,
                    spec = uiState.columnBlockSpec,
                    onUpdateSpec = viewModel::updateColumnBlockSpec,
                    onApply = { action, insertText, startNum, stepNum, padWidth ->
                        viewModel.applyColumnBlockOperation(action, insertText, startNum, stepNum, padWidth)
                    },
                    onDismiss = { viewModel.setColumnEditModalVisible(false) }
                )
            }
        }

        if (uiState.showDiffModal) {
            SideBySideDiffModal(
                isCompactMobile = !isDesktopExpanded,
                documents = uiState.documents,
                diffResult = uiState.diffResult,
                onSelectLeftDoc = viewModel::setDiffLeftDocument,
                onSelectRightDoc = viewModel::setDiffRightDocument,
                onSwapDocs = viewModel::swapDiffDocuments,
                onMergeToLeft = viewModel::mergeDiffRowToLeft,
                onMergeToRight = viewModel::mergeDiffRowToRight,
                onDismiss = { viewModel.setDiffModalVisible(false) }
            )
        }

        if (uiState.showClippingsModal) {
            ClippingsModal(
                isCompactMobile = !isDesktopExpanded,
                clippings = uiState.clippings,
                searchQuery = uiState.clippingSearchQuery,
                onSearchQueryChange = viewModel::setClippingSearchQuery,
                onInsertClipping = viewModel::insertClippingIntoActiveDocument,
                onAddCustomClipping = viewModel::addCustomClipping,
                onDeleteCustomClipping = viewModel::deleteCustomClipping,
                onDismiss = { viewModel.setClippingsModalVisible(false) }
            )
        }

        if (uiState.showDiagnosticsModal) {
            PowerShellDiagnosticsModal(
                isCompactMobile = !isDesktopExpanded,
                diagnostics = uiState.diagnostics,
                onJumpToLine = viewModel::jumpToLine,
                onApplyQuickFix = viewModel::applyDiagnosticQuickFix,
                onApplyAllQuickFixes = viewModel::applyAllDiagnosticQuickFixes,
                onDismiss = { viewModel.setDiagnosticsModalVisible(false) }
            )
        }

        if (uiState.showCommandPaletteModal) {
            CommandPaletteModal(
                isCompactMobile = !isDesktopExpanded,
                documents = uiState.documents,
                astSymbols = uiState.astSymbols,
                clippings = uiState.clippings,
                onSelectDocument = viewModel::selectDocument,
                onJumpToSymbol = viewModel::jumpToAstSymbol,
                onRunQuickTransform = viewModel::runSingleQuickTransform,
                onInsertClipping = { clip -> viewModel.insertClippingIntoActiveDocument(clip) },
                onOpenToolModal = { tool ->
                    when (tool) {
                        "newdoc" -> viewModel.setNewDocumentDialogVisible(true)
                        "update" -> viewModel.setUpdateModalVisible(true)
                        "diagnostics" -> viewModel.setDiagnosticsModalVisible(true)
                        "find" -> viewModel.setFindReplaceModalVisible(true, 0)
                        "multifind" -> viewModel.setFindReplaceModalVisible(true, 1)
                        "factory" -> viewModel.setTextFactoryModalVisible(true)
                        "diff" -> viewModel.setDiffModalVisible(true)
                        "clippings" -> viewModel.setClippingsModalVisible(true)
                        "gotoline" -> viewModel.setGoToLineDialogVisible(true)
                        "settings" -> viewModel.setSettingsDialogVisible(true)
                    }
                },
                onSelectTheme = viewModel::setThemeMode,
                onSelectLocale = viewModel::setApplicationLanguage,
                onDismiss = { viewModel.setCommandPaletteModalVisible(false) }
            )
        }

        if (uiState.showGoToLineDialog) {
            val focusedDoc = uiState.focusedDocument
            if (focusedDoc != null) {
                val (currentLn, _) = focusedDoc.cursorLineAndColumn()
                GoToLineDialog(
                    maxLineCount = focusedDoc.lineCount,
                    currentLine = currentLn,
                    onGoToLine = viewModel::jumpToLine,
                    onDismiss = { viewModel.setGoToLineDialogVisible(false) }
                )
            }
        }

        if (uiState.showSettingsDialog) {
            SettingsModal(
                isCompactMobile = !isDesktopExpanded,
                themeMode = uiState.themeMode,
                appLocaleTag = uiState.appLocaleTag,
                fontSizeSp = uiState.fontSizeSp,
                tabWidth = uiState.tabWidth,
                softWrap = uiState.softWrap,
                showInvisibles = uiState.showInvisibles,
                showPageGuide80 = uiState.showPageGuide80,
                showPageGuide120 = uiState.showPageGuide120,
                enableCodeFolding = uiState.enableCodeFolding,
                installedVersionName = cleanVersionLabel(uiState.installedVersionName),
                autoCheckUpdates = uiState.autoCheckUpdatesOnStartup,
                onSelectTheme = viewModel::setThemeMode,
                onSelectLanguage = viewModel::setApplicationLanguage,
                onFontSizeChange = viewModel::setFontSizeSp,
                onTabWidthChange = viewModel::setTabWidth,
                onSoftWrapChange = viewModel::setSoftWrap,
                onShowInvisiblesChange = viewModel::setShowInvisibles,
                onPageGuide80Change = viewModel::setShowPageGuide80,
                onPageGuide120Change = viewModel::setShowPageGuide120,
                onCodeFoldingChange = viewModel::setEnableCodeFolding,
                onAutoCheckUpdatesChange = viewModel::setAutoCheckUpdatesOnStartup,
                onOpenUpdateModal = { viewModel.setUpdateModalVisible(true) },
                onDismiss = { viewModel.setSettingsDialogVisible(false) }
            )
        }

        if (uiState.showUpdateModal) {
            AppUpdateModal(
                isCompactMobile = !isDesktopExpanded,
                installedVersionName = cleanVersionLabel(uiState.installedVersionName),
                distributionChannel = uiState.updateDistributionChannel,
                updateStatus = uiState.updateCheckStatus,
                latestRelease = uiState.latestReleaseInfo,
                downloadProgress = uiState.updateDownloadProgress,
                verifiedSha256 = uiState.verifiedApkSha256,
                errorMessage = uiState.updateErrorMessage,
                autoCheckOnStartup = uiState.autoCheckUpdatesOnStartup,
                includePreReleases = uiState.updateIncludePreReleases,
                onAutoCheckChange = viewModel::setAutoCheckUpdatesOnStartup,
                onIncludePreReleasesChange = viewModel::setUpdateIncludePreReleases,
                onCheckNow = { viewModel.checkForAppUpdates(silentIfUpToDate = false) },
                onDownloadAndInstall = viewModel::downloadAndInstallUpdate,
                onOpenReleaseInBrowser = viewModel::openLatestReleaseInBrowser,
                onDismiss = { viewModel.setUpdateModalVisible(false) }
            )
        }

        if (uiState.showParameterFormModal) {
            ParameterFormModal(
                specs = uiState.parameterFormSpecs,
                onApplyCommand = viewModel::applyGeneratedParameterCommand,
                onDismiss = { viewModel.setParameterFormModalVisible(false) }
            )
        }

        if (uiState.showQuickHelpModal) {
            QuickHelpModal(
                initialQuery = uiState.quickHelpQuery,
                activeTopic = uiState.activeHelpTopic,
                onSearchQuery = viewModel::searchQuickHelp,
                onDismiss = { viewModel.setQuickHelpModalVisible(false) }
            )
        }

        if (uiState.showPesterModal) {
            PesterRunnerModal(
                isRunning = uiState.isRunningPester,
                suiteResult = uiState.lastPesterResult,
                onReRun = viewModel::runFocusedPesterSuite,
                onJumpToLine = viewModel::jumpToLine,
                onDismiss = { viewModel.setPesterModalVisible(false) }
            )
        }

        if (uiState.showSftpModal) {
            SftpBrowserModal(
                profiles = uiState.sftpProfiles,
                currentPath = uiState.sftpCurrentPath,
                entries = uiState.sftpEntries,
                isBusy = uiState.isSftpBusy,
                errorMessage = uiState.sftpErrorMessage,
                onSaveProfile = viewModel::saveSftpProfile,
                onDeleteProfile = viewModel::deleteSftpProfile,
                onBrowseDirectory = viewModel::browseRemoteSftpDirectory,
                onOpenRemoteFile = viewModel::openRemoteSftpFile,
                onDismiss = { viewModel.setSftpModalVisible(false) }
            )
        }

        if (uiState.showMacroModal) {
            MacroManagerModal(
                isCompactMobile = !isDesktopExpanded,
                isRecording = uiState.isRecordingMacro,
                recordedActions = uiState.recordedMacroActions,
                savedMacros = uiState.savedMacros,
                onToggleRecording = viewModel::toggleMacroRecording,
                onClearRecorded = viewModel::clearRecordedMacroSteps,
                onRemoveRecordedStep = viewModel::removeRecordedMacroStep,
                onAppendOperation = viewModel::appendMacroQuickOperation,
                onSaveMacro = viewModel::saveCurrentRecordedMacro,
                onPlayCurrentOrLast = viewModel::playRecordedOrLastMacro,
                onRunSavedMacro = viewModel::runMacro,
                onDeleteCustomMacro = viewModel::deleteCustomMacro,
                onDismiss = { viewModel.setMacroModalVisible(false) }
            )
        }

        if (uiState.showConverterHexModal) {
            ConverterHashHexModal(
                isCompactMobile = !isDesktopExpanded,
                activeDocument = uiState.focusedDocument,
                onInsertIntoDocument = viewModel::insertTextIntoActiveDocument,
                onDismiss = { viewModel.setConverterHexModalVisible(false) }
            )
        }
    }
}

private fun cleanVersionLabel(rawVersionName: String): String {
    return rawVersionName.removeSuffix("-debug").ifBlank { "1.8.1" }
}

private fun handleGlobalHardwareShortcuts(
    event: KeyEvent,
    viewModel: GravityEditViewModel,
    onOpenFunctionNavigator: () -> Unit
): Boolean {
    if (event.type != KeyEventType.KeyDown) return false
    val ctrl = event.isCtrlPressed || event.isMetaPressed
    val shift = event.isShiftPressed
    val alt = event.isAltPressed

    if (!ctrl && alt && event.key == Key.DirectionUp) {
        viewModel.moveSelectedLines(up = true)
        return true
    }
    if (!ctrl && alt && event.key == Key.DirectionDown) {
        viewModel.moveSelectedLines(up = false)
        return true
    }
    if (!ctrl && event.key == Key.F1) {
        viewModel.openQuickHelpForCursor()
        return true
    }
    if (!ctrl && event.key == Key.F8) {
        viewModel.runSelectionOrCurrentLine()
        return true
    }
    if (!ctrl && event.key == Key.F2) {
        viewModel.jumpToNextBookmark(forward = !shift)
        return true
    }
    if (!ctrl) return false

    return when (event.key) {
        Key.I -> {
            if (shift) {
                viewModel.openParameterFormBuilder()
                true
            } else false
        }
        Key.T -> {
            if (alt) {
                viewModel.openAndRunPesterSuite()
                true
            } else false
        }
        Key.K -> {
            if (shift) {
                viewModel.openSftpModal()
                true
            } else false
        }
        Key.R -> {
            viewModel.runActiveScript()
            true
        }
        Key.Enter, Key.NumPadEnter -> {
            viewModel.evaluateWorksheetInline()
            true
        }
        Key.F2 -> {
            viewModel.toggleBookmarkOnCurrentLine()
            true
        }
        Key.B -> {
            if (shift) {
                viewModel.openColumnEditModal()
                true
            } else false
        }
        Key.P -> {
            if (alt) {
                viewModel.toggleLiveMarkdownPreview()
            } else {
                viewModel.setCommandPaletteModalVisible(true)
            }
            true
        }
        Key.N -> {
            if (shift) {
                viewModel.setNewDocumentDialogVisible(true)
            } else {
                viewModel.createInstantUntitledTab()
            }
            true
        }
        Key.O -> {
            viewModel.requestOpenFile()
            true
        }
        Key.S -> {
            if (shift) {
                viewModel.requestSaveAsActiveDocument()
            } else {
                viewModel.requestSaveActiveDocument()
            }
            true
        }
        Key.W -> {
            val activeId = viewModel.uiState.value.focusedDocument?.id
            if (activeId != null) {
                viewModel.closeDocument(activeId)
            }
            true
        }
        Key.F -> {
            when {
                shift -> viewModel.setFindReplaceModalVisible(true, initialTab = 1)
                alt -> viewModel.setFindReplaceModalVisible(true, initialTab = 0)
                else -> viewModel.openInlineFindBar(withReplace = false)
            }
            true
        }
        Key.M -> {
            if (shift) {
                viewModel.setShowDocumentMap(!viewModel.uiState.value.showDocumentMap)
                true
            } else false
        }
        Key.H -> {
            if (shift) {
                viewModel.setConverterHexModalVisible(true)
                true
            } else {
                viewModel.openInlineFindBar(withReplace = true)
                true
            }
        }
        Key.G -> {
            if (shift) {
                viewModel.toggleDataGridMode()
            } else {
                viewModel.setGoToLineDialogVisible(true)
            }
            true
        }
        Key.J -> {
            onOpenFunctionNavigator()
            true
        }
        Key.D -> {
            viewModel.duplicateCurrentLine()
            true
        }
        Key.L -> {
            viewModel.selectCurrentLine()
            true
        }
        Key.Slash -> {
            viewModel.toggleCommentOnSelection()
            true
        }
        Key.Z -> {
            if (shift) viewModel.redo() else viewModel.undo()
            true
        }
        Key.Y -> {
            viewModel.redo()
            true
        }
        Key.Equals, Key.Plus, Key.NumPadAdd -> {
            viewModel.adjustZoom(10)
            true
        }
        Key.Minus, Key.NumPadSubtract -> {
            viewModel.adjustZoom(-10)
            true
        }
        Key.Zero, Key.NumPad0 -> {
            viewModel.setZoomPercent(100)
            true
        }
        else -> false
    }
}

// =========================================================================
// A. GOOGLEBOOK OS / DESKTOP EXPANDED NATIVE MATERIAL 3 LAYOUT
// =========================================================================

@Composable
private fun GooglebookDesktopLayout(
    uiState: GravityEditUiState,
    viewModel: GravityEditViewModel,
    scrollEventTarget: GravityEditUiEvent.ScrollToLine?,
    functionMenuExpanded: Boolean,
    onFunctionMenuExpandedChange: (Boolean) -> Unit
) {
    val density = LocalDensity.current

    Column(modifier = Modifier.fillMaxSize()) {
        Row(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
        ) {
            // 1. Native Material 3 NavigationRail (minimized on startup & when not needed)
            if (uiState.isNavigationRailVisible) {
                NavigationRail(
                    containerColor = MaterialTheme.colorScheme.surfaceContainerLow,
                    modifier = Modifier.fillMaxHeight()
                ) {
                    NavigationRailItem(
                        selected = uiState.activeToolPanel == WorkspaceToolPanel.DISK_BROWSER && uiState.isLeftSidebarVisible,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.DISK_BROWSER) },
                        icon = { Icon(Icons.Default.Folder, contentDescription = stringResource(R.string.nav_disk_browser)) },
                        label = { Text(stringResource(R.string.nav_disk_browser), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.activeToolPanel == WorkspaceToolPanel.OPEN_DOCUMENTS && uiState.isLeftSidebarVisible,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.OPEN_DOCUMENTS) },
                        icon = {
                            BadgedBox(
                                badge = {
                                    if (uiState.documents.any { it.isDirty }) {
                                        Badge()
                                    }
                                }
                            ) {
                                Icon(Icons.Default.Description, contentDescription = stringResource(R.string.nav_open_documents))
                            }
                        },
                        label = { Text(stringResource(R.string.nav_open_documents), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.showTextFactoryModal,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.TEXT_FACTORY) },
                        icon = { Icon(Icons.Default.AutoFixHigh, contentDescription = stringResource(R.string.nav_text_factory)) },
                        label = { Text(stringResource(R.string.nav_text_factory), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.showFindReplaceModal,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.FIND_REPLACE) },
                        icon = { Icon(Icons.Default.Search, contentDescription = stringResource(R.string.nav_find_replace)) },
                        label = { Text(stringResource(R.string.nav_find_replace), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.showDiffModal,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.DIFF_TOOL) },
                        icon = { Icon(Icons.AutoMirrored.Filled.CompareArrows, contentDescription = stringResource(R.string.nav_diff_tool)) },
                        label = { Text(stringResource(R.string.nav_diff_tool), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.showClippingsModal,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.CLIPPINGS) },
                        icon = { Icon(Icons.Default.Code, contentDescription = stringResource(R.string.nav_clippings)) },
                        label = { Text(stringResource(R.string.nav_clippings), maxLines = 1, fontSize = 10.sp) }
                    )
                    NavigationRailItem(
                        selected = uiState.focusedDocument?.isScratchpad == true,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.SCRATCHPAD) },
                        icon = { Icon(Icons.AutoMirrored.Filled.Notes, contentDescription = stringResource(R.string.nav_scratchpad)) },
                        label = { Text(stringResource(R.string.nav_scratchpad), maxLines = 1, fontSize = 10.sp) }
                    )
                    Spacer(modifier = Modifier.weight(1f))
                    NavigationRailItem(
                        selected = uiState.showSettingsDialog,
                        onClick = { viewModel.selectToolPanel(WorkspaceToolPanel.SETTINGS) },
                        icon = {
                            BadgedBox(
                                badge = {
                                    if (uiState.updateCheckStatus == AppUpdateCheckStatus.UPDATE_AVAILABLE) {
                                        Badge()
                                    }
                                }
                            ) {
                                Icon(Icons.Default.Settings, contentDescription = stringResource(R.string.nav_settings))
                            }
                        },
                        label = { Text(stringResource(R.string.nav_settings), maxLines = 1, fontSize = 10.sp) }
                    )
                }

                VerticalDivider(color = MaterialTheme.colorScheme.outlineVariant)
            }

            // 2. Resizable Left Navigation Drawer Panel
            if (uiState.isLeftSidebarVisible) {
                Surface(
                    color = MaterialTheme.colorScheme.surfaceContainerLow,
                    modifier = Modifier
                        .width(uiState.leftSidebarWidthDp.dp)
                        .fillMaxHeight()
                ) {
                    LeftSidebarContent(
                        uiState = uiState,
                        onSelectDocument = viewModel::selectDocument,
                        onRenameDocument = viewModel::renameDocument,
                        onSaveDocument = viewModel::requestSaveDocument,
                        onCloseDocument = viewModel::closeDocument,
                        onCloseOtherDocuments = viewModel::closeOtherDocuments,
                        onNewDocument = viewModel::createInstantUntitledTab,
                        onMountFolder = viewModel::requestMountProjectFolder,
                        onRefreshFolder = viewModel::refreshDiskBrowser,
                        onToggleDirectoryNode = viewModel::toggleDirectoryNode,
                        onSwitchToScratchpad = viewModel::switchToScratchpad
                    )
                }

                Box(
                    modifier = Modifier
                        .width(5.dp)
                        .fillMaxHeight()
                        .background(MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.5f))
                        .pointerInput(Unit) {
                            detectHorizontalDragGestures { change, dragAmount ->
                                change.consume()
                                val deltaDp = with(density) { dragAmount.toDp().value }
                                viewModel.updateLeftSidebarWidth(deltaDp)
                            }
                        }
                )
            }

            // 3. Center Desktop Workspace (Native TopAppBar + SecondaryScrollableTabRow + Editor)
            Column(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            ) {
                DesktopTopActionBar(
                    uiState = uiState,
                    viewModel = viewModel,
                    functionMenuExpanded = functionMenuExpanded,
                    onFunctionMenuExpandedChange = onFunctionMenuExpandedChange
                )

                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)

                MultiDocumentTabBar(
                    documents = uiState.documents,
                    activeDocumentId = uiState.focusedDocument?.id ?: uiState.activeDocumentId,
                    onSelectTab = viewModel::selectDocument,
                    onRenameTab = viewModel::renameDocument,
                    onCloseTab = viewModel::closeDocument,
                    onCloseOtherTabs = viewModel::closeOtherDocuments,
                    onMoveTab = viewModel::moveTab,
                    onSaveTab = viewModel::requestSaveDocument,
                    onNewTab = viewModel::createInstantUntitledTab,
                    onToggleReadOnly = viewModel::toggleReadOnly,
                    onTogglePinTab = viewModel::togglePinTab,
                    onSetTabColorTag = viewModel::setTabColorTag
                )

                if (uiState.showInlineFindBar) {
                    InlineFindReplaceBar(
                        searchOptions = uiState.searchOptions,
                        matchCount = uiState.activeDocSearchMatches.size,
                        currentMatchIndex = uiState.currentMatchIndex,
                        showReplaceRow = uiState.showInlineReplaceRow,
                        onToggleReplaceRow = viewModel::toggleInlineReplaceRow,
                        onUpdateOptions = viewModel::updateSearchOptions,
                        onFindNext = viewModel::findNextMatch,
                        onFindPrev = viewModel::findPreviousMatch,
                        onReplaceCurrent = viewModel::replaceCurrentMatch,
                        onReplaceAll = viewModel::replaceAllInActiveDocument,
                        onReplaceOpenTabs = viewModel::runOpenTabsReplaceAll,
                        onBookmarkMatching = viewModel::bookmarkMatchingLinesInActiveDocument,
                        onMarkStyle = viewModel::markSelectionOrWordWithStyle,
                        onClearStyles = { viewModel.clearStyleMarks(null) },
                        onOpenAdvancedModal = { viewModel.setFindReplaceModalVisible(true, 0) },
                        onClose = viewModel::closeInlineFindBar
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                }

                val focusedDesktopDoc = uiState.focusedDocument
                if (focusedDesktopDoc != null && focusedDesktopDoc.id in uiState.externallyModifiedDocIds) {
                    ExternalModificationBanner(
                        fileName = focusedDesktopDoc.title,
                        onReload = { viewModel.reloadActiveDocumentFromDisk(scrollToBottom = false) },
                        onKeepEdits = { viewModel.dismissExternalModificationWarning(focusedDesktopDoc.id) }
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                }

                if (focusedDesktopDoc != null) {
                    val canGrid = StructuredDataGridEngine.canInspectAsGrid(focusedDesktopDoc)
                    val canPreview = MarkdownPreviewRenderer.canPreviewDocument(focusedDesktopDoc)
                    if (canGrid || canPreview || focusedDesktopDoc.remoteLocation != null) {
                        ContextualV150InspectorBar(
                            document = focusedDesktopDoc,
                            canGrid = canGrid,
                            isGridActive = focusedDesktopDoc.id in uiState.activeGridDocumentIds,
                            canPreview = canPreview,
                            isPreviewActive = uiState.showLiveMarkdownPreview,
                            onToggleGrid = viewModel::toggleDataGridMode,
                            onTogglePreview = viewModel::toggleLiveMarkdownPreview
                        )
                        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    }
                }

                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth()
                ) {
                    AdaptiveEditorSplitWorkspace(
                        uiState = uiState,
                        scrollEventTarget = scrollEventTarget,
                        onFocusPane = viewModel::setFocusedPane,
                        onContentChange = viewModel::updateDocumentContent,
                        onSelectionChange = viewModel::updateDocumentSelection,
                        onToggleFold = viewModel::toggleFoldAtLine,
                        onToggleBookmark = viewModel::toggleBookmarkAtLine,
                        onOpenDiagnostics = { viewModel.setDiagnosticsModalVisible(true) },
                        onExitGrid = viewModel::toggleDataGridMode,
                        onScrollFractionChange = viewModel::updateScrollFraction,
                        onJumpToFraction = viewModel::jumpFocusedDocumentToFraction
                    )
                }

                if (uiState.showRunnerDrawer) {
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    AndroidScriptRunnerDrawer(
                        uiState = uiState,
                        viewModel = viewModel
                    )
                }
            }
        }

        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)

        NativeBottomStatusBar(
            uiState = uiState,
            isCompactMobile = false,
            onSelectEncoding = viewModel::setDocumentEncoding,
            onSelectLineEnding = viewModel::setDocumentLineEnding,
            onSelectLanguage = viewModel::setDocumentLanguage,
            onOpenGoToLine = { viewModel.setGoToLineDialogVisible(true) },
            onOpenDiagnostics = { viewModel.setDiagnosticsModalVisible(true) },
            onOpenCommandPalette = { viewModel.setCommandPaletteModalVisible(true) },
            onOpenUpdateModal = { viewModel.setUpdateModalVisible(true) },
            onCompareBaseline = viewModel::compareActiveWithSavedBaseline,
            onAdjustZoom = viewModel::adjustZoom,
            onResetZoom = { viewModel.setZoomPercent(100) }
        )
    }
}

// =========================================================================
// B. ANDROID MOBILE COMPACT NATIVE MATERIAL 3 LAYOUT
// =========================================================================

@Composable
private fun AndroidMobileCompactLayout(
    uiState: GravityEditUiState,
    viewModel: GravityEditViewModel,
    scrollEventTarget: GravityEditUiEvent.ScrollToLine?,
    functionMenuExpanded: Boolean,
    onFunctionMenuExpandedChange: (Boolean) -> Unit
) {
    val drawerState = rememberDrawerState(initialValue = DrawerValue.Closed)
    val scope = rememberCoroutineScope()
    var wasDrawerOpen by remember { mutableStateOf(false) }

    LaunchedEffect(drawerState.isOpen) {
        if (wasDrawerOpen && !drawerState.isOpen) {
            viewModel.requestEditorContentFocus()
        }
        wasDrawerOpen = drawerState.isOpen
    }

    ModalNavigationDrawer(
        drawerState = drawerState,
        drawerContent = {
            ModalDrawerSheet(
                drawerContainerColor = MaterialTheme.colorScheme.surfaceContainerLow,
                modifier = Modifier.width(320.dp)
            ) {
                LeftSidebarContent(
                    uiState = uiState,
                    onSelectDocument = { docId ->
                        viewModel.selectDocument(docId)
                        scope.launch { drawerState.close() }
                    },
                    onRenameDocument = viewModel::renameDocument,
                    onSaveDocument = viewModel::requestSaveDocument,
                    onCloseDocument = viewModel::closeDocument,
                    onCloseOtherDocuments = viewModel::closeOtherDocuments,
                    onNewDocument = {
                        scope.launch { drawerState.close() }
                        viewModel.createInstantUntitledTab()
                    },
                    onMountFolder = {
                        viewModel.requestMountProjectFolder()
                        scope.launch { drawerState.close() }
                    },
                    onRefreshFolder = viewModel::refreshDiskBrowser,
                    onToggleDirectoryNode = { node ->
                        viewModel.toggleDirectoryNode(node)
                        if (!node.isDirectory) {
                            scope.launch { drawerState.close() }
                        }
                    },
                    onSwitchToScratchpad = {
                        viewModel.switchToScratchpad()
                        scope.launch { drawerState.close() }
                    },
                    showMobileToolShortcuts = true,
                    onOpenMobileTool = { panel ->
                        scope.launch { drawerState.close() }
                        viewModel.selectToolPanel(panel)
                    },
                    onOpenDiagnostics = {
                        scope.launch { drawerState.close() }
                        viewModel.setDiagnosticsModalVisible(true)
                    },
                    onOpenCommandPalette = {
                        scope.launch { drawerState.close() }
                        viewModel.setCommandPaletteModalVisible(true)
                    },
                    onOpenUpdates = {
                        scope.launch { drawerState.close() }
                        viewModel.setUpdateModalVisible(true)
                    }
                )
            }
        }
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .imePadding()
        ) {
            MobileTopActionBar(
                uiState = uiState,
                viewModel = viewModel,
                functionMenuExpanded = functionMenuExpanded,
                onFunctionMenuExpandedChange = onFunctionMenuExpandedChange,
                onOpenDrawer = { scope.launch { drawerState.open() } }
            )

            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)

            MultiDocumentTabBar(
                documents = uiState.documents,
                activeDocumentId = uiState.focusedDocument?.id ?: uiState.activeDocumentId,
                onSelectTab = viewModel::selectDocument,
                onRenameTab = viewModel::renameDocument,
                onCloseTab = viewModel::closeDocument,
                onCloseOtherTabs = viewModel::closeOtherDocuments,
                onMoveTab = viewModel::moveTab,
                onSaveTab = viewModel::requestSaveDocument,
                onNewTab = viewModel::createInstantUntitledTab,
                onToggleReadOnly = viewModel::toggleReadOnly,
                onTogglePinTab = viewModel::togglePinTab,
                onSetTabColorTag = viewModel::setTabColorTag
            )

            if (uiState.showInlineFindBar) {
                InlineFindReplaceBar(
                    searchOptions = uiState.searchOptions,
                    matchCount = uiState.activeDocSearchMatches.size,
                    currentMatchIndex = uiState.currentMatchIndex,
                    showReplaceRow = uiState.showInlineReplaceRow,
                    onToggleReplaceRow = viewModel::toggleInlineReplaceRow,
                    onUpdateOptions = viewModel::updateSearchOptions,
                    onFindNext = viewModel::findNextMatch,
                    onFindPrev = viewModel::findPreviousMatch,
                    onReplaceCurrent = viewModel::replaceCurrentMatch,
                    onReplaceAll = viewModel::replaceAllInActiveDocument,
                    onReplaceOpenTabs = viewModel::runOpenTabsReplaceAll,
                    onBookmarkMatching = viewModel::bookmarkMatchingLinesInActiveDocument,
                    onMarkStyle = viewModel::markSelectionOrWordWithStyle,
                    onClearStyles = { viewModel.clearStyleMarks(null) },
                    onOpenAdvancedModal = { viewModel.setFindReplaceModalVisible(true, 0) },
                    onClose = viewModel::closeInlineFindBar
                )
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
            }

            val activeDoc = uiState.focusedDocument
            if (activeDoc != null && activeDoc.id in uiState.externallyModifiedDocIds) {
                ExternalModificationBanner(
                    fileName = activeDoc.title,
                    onReload = { viewModel.reloadActiveDocumentFromDisk(scrollToBottom = false) },
                    onKeepEdits = { viewModel.dismissExternalModificationWarning(activeDoc.id) }
                )
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
            }
            if (activeDoc != null) {
                val canGrid = StructuredDataGridEngine.canInspectAsGrid(activeDoc)
                val canPreview = MarkdownPreviewRenderer.canPreviewDocument(activeDoc)
                if (canGrid || canPreview || activeDoc.remoteLocation != null) {
                    ContextualV150InspectorBar(
                        document = activeDoc,
                        canGrid = canGrid,
                        isGridActive = activeDoc.id in uiState.activeGridDocumentIds,
                        canPreview = canPreview,
                        isPreviewActive = uiState.showLiveMarkdownPreview,
                        onToggleGrid = viewModel::toggleDataGridMode,
                        onTogglePreview = viewModel::toggleLiveMarkdownPreview
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                }

                val mobileScroll = scrollEventTarget?.takeIf { it.documentId == activeDoc.id }
                if (activeDoc.id in uiState.activeGridDocumentIds) {
                    StructuredDataGridCanvas(
                        document = activeDoc,
                        onUpdateContent = { updated ->
                            viewModel.updateDocumentContent(activeDoc.id, updated)
                        },
                        onExitGrid = viewModel::toggleDataGridMode,
                        modifier = Modifier.weight(1f)
                    )
                } else if (uiState.showLiveMarkdownPreview && canPreview) {
                    Column(modifier = Modifier.weight(1f)) {
                        EditorCanvas(
                            document = activeDoc,
                            foldRegions = uiState.foldRegions,
                            astSymbols = uiState.astSymbols,
                            diagnostics = uiState.diagnostics,
                            gutterChanges = uiState.activeGutterChanges,
                            onOpenDiagnostics = { viewModel.setDiagnosticsModalVisible(true) },
                            onToggleBookmark = { ln -> viewModel.toggleBookmarkAtLine(activeDoc.id, ln) },
                            searchMatches = uiState.activeDocSearchMatches,
                            activeSearchMatchIndex = uiState.currentMatchIndex,
                            fontSizeSp = uiState.effectiveFontSizeSp,
                            tabWidth = uiState.tabWidth,
                            softWrap = uiState.softWrap,
                            showInvisibles = uiState.showInvisibles,
                            showPageGuide80 = uiState.showPageGuide80,
                            showPageGuide120 = uiState.showPageGuide120,
                            enableCodeFolding = uiState.enableCodeFolding,
                            isFocusedPane = true,
                            focusRequestNonce = uiState.editorFocusRequestNonce,
                            scrollTargetLine = mobileScroll?.lineIndex,
                            scrollRequestId = mobileScroll?.requestId ?: 0L,
                            onFocusPane = { viewModel.setFocusedPane(0) },
                            onContentChange = { text, sStart, sEnd ->
                                viewModel.updateDocumentContent(activeDoc.id, text, sStart, sEnd)
                            },
                            onSelectionChange = { sStart, sEnd ->
                                viewModel.updateDocumentSelection(activeDoc.id, sStart, sEnd)
                            },
                            onToggleFold = { line ->
                                viewModel.toggleFoldAtLine(activeDoc.id, line)
                            },
                            modifier = Modifier.weight(1f)
                        )
                        HorizontalDivider(thickness = 2.dp, color = MaterialTheme.colorScheme.outlineVariant)
                        LiveMarkdownHtmlPreviewPane(
                            html = MarkdownPreviewRenderer.renderHtml(
                                content = activeDoc.content,
                                language = activeDoc.language,
                                fileName = activeDoc.title,
                                isDarkTheme = uiState.themeMode != GravityThemeMode.LIGHT,
                                isOledBlack = uiState.themeMode == GravityThemeMode.AMOLED
                            ),
                            modifier = Modifier.weight(1f)
                        )
                    }
                } else {
                    EditorCanvas(
                        document = activeDoc,
                        foldRegions = uiState.foldRegions,
                        astSymbols = uiState.astSymbols,
                        diagnostics = uiState.diagnostics,
                        gutterChanges = uiState.activeGutterChanges,
                        onOpenDiagnostics = { viewModel.setDiagnosticsModalVisible(true) },
                        onToggleBookmark = { ln -> viewModel.toggleBookmarkAtLine(activeDoc.id, ln) },
                        searchMatches = uiState.activeDocSearchMatches,
                        activeSearchMatchIndex = uiState.currentMatchIndex,
                        fontSizeSp = uiState.effectiveFontSizeSp,
                        tabWidth = uiState.tabWidth,
                        softWrap = uiState.softWrap,
                        showInvisibles = uiState.showInvisibles,
                        showPageGuide80 = uiState.showPageGuide80,
                        showPageGuide120 = uiState.showPageGuide120,
                        enableCodeFolding = uiState.enableCodeFolding,
                        isFocusedPane = true,
                        focusRequestNonce = uiState.editorFocusRequestNonce,
                        scrollTargetLine = mobileScroll?.lineIndex,
                        scrollRequestId = mobileScroll?.requestId ?: 0L,
                        onFocusPane = { viewModel.setFocusedPane(0) },
                        onContentChange = { text, sStart, sEnd ->
                            viewModel.updateDocumentContent(activeDoc.id, text, sStart, sEnd)
                        },
                        onSelectionChange = { sStart, sEnd ->
                            viewModel.updateDocumentSelection(activeDoc.id, sStart, sEnd)
                        },
                        onToggleFold = { line ->
                            viewModel.toggleFoldAtLine(activeDoc.id, line)
                        },
                        modifier = Modifier.weight(1f)
                    )
                }
            }

            if (uiState.showRunnerDrawer) {
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                AndroidScriptRunnerDrawer(
                    uiState = uiState,
                    viewModel = viewModel
                )
            }

            PowerShellAuxiliarySymbolRow(
                canUndo = uiState.focusedDocument?.undoStack?.isNotEmpty() == true,
                canRedo = uiState.focusedDocument?.redoStack?.isNotEmpty() == true,
                onInsertToken = viewModel::insertAuxiliaryToken,
                onUndo = { viewModel.undo() },
                onRedo = { viewModel.redo() },
                onIndent = viewModel::indentSelection,
                onUnindent = viewModel::unindentSelection,
                applyImePadding = false
            )

            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)

            NativeBottomStatusBar(
                uiState = uiState,
                isCompactMobile = true,
                onSelectEncoding = viewModel::setDocumentEncoding,
                onSelectLineEnding = viewModel::setDocumentLineEnding,
                onSelectLanguage = viewModel::setDocumentLanguage,
                onOpenGoToLine = { viewModel.setGoToLineDialogVisible(true) },
                onOpenDiagnostics = { viewModel.setDiagnosticsModalVisible(true) },
                onOpenCommandPalette = { viewModel.setCommandPaletteModalVisible(true) },
                onOpenUpdateModal = { viewModel.setUpdateModalVisible(true) },
                onCompareBaseline = viewModel::compareActiveWithSavedBaseline,
                onAdjustZoom = viewModel::adjustZoom,
                onResetZoom = { viewModel.setZoomPercent(100) }
            )
        }
    }
}

// =========================================================================
// NATIVE MATERIAL 3 DRAWER, TOP APP BARS, TAB ROW & STATUS BAR
// =========================================================================

@OptIn(ExperimentalFoundationApi::class, ExperimentalLayoutApi::class)
@Composable
private fun LeftSidebarContent(
    uiState: GravityEditUiState,
    onSelectDocument: (String) -> Unit,
    onRenameDocument: (docId: String, newTitle: String) -> Unit,
    onSaveDocument: (String) -> Unit,
    onCloseDocument: (String) -> Unit,
    onCloseOtherDocuments: (String) -> Unit,
    onNewDocument: () -> Unit,
    onMountFolder: () -> Unit,
    onRefreshFolder: () -> Unit,
    onToggleDirectoryNode: (DiskBrowserNode) -> Unit,
    onSwitchToScratchpad: () -> Unit,
    showMobileToolShortcuts: Boolean = false,
    onOpenMobileTool: ((WorkspaceToolPanel) -> Unit)? = null,
    onOpenDiagnostics: (() -> Unit)? = null,
    onOpenCommandPalette: (() -> Unit)? = null,
    onOpenUpdates: (() -> Unit)? = null
) {
    var editingSidebarDocId by remember { mutableStateOf<String?>(null) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(12.dp)
    ) {
        // Section 1: Open Documents using Native Material 3 NavigationDrawerItem
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 4.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = stringResource(R.string.nav_open_documents),
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary
            )
            Row(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                IconButton(onClick = onSwitchToScratchpad, modifier = Modifier.size(32.dp)) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.Notes,
                        contentDescription = stringResource(R.string.nav_scratchpad),
                        modifier = Modifier.size(18.dp)
                    )
                }
                FilledTonalIconButton(onClick = onNewDocument, modifier = Modifier.size(32.dp)) {
                    Icon(
                        imageVector = Icons.Default.Add,
                        contentDescription = stringResource(R.string.action_new_file),
                        modifier = Modifier.size(18.dp)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(6.dp))

        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
            uiState.documents.forEach { doc ->
                val isSelected = doc.id == uiState.focusedDocument?.id
                var docMenuExpanded by remember { mutableStateOf(false) }

                Box {
                    NavigationDrawerItem(
                        selected = isSelected,
                        onClick = {
                            editingSidebarDocId = null
                            onSelectDocument(doc.id)
                        },
                        icon = {
                            Icon(
                                imageVector = if (doc.isScratchpad) {
                                    Icons.AutoMirrored.Filled.Notes
                                } else {
                                    Icons.AutoMirrored.Filled.InsertDriveFile
                                },
                                contentDescription = null,
                                modifier = Modifier.size(18.dp)
                            )
                        },
                        label = {
                            InlineEditableDocumentTitle(
                                title = doc.title,
                                isEditing = editingSidebarDocId == doc.id,
                                isSelected = isSelected,
                                onStartEditing = {
                                    if (!doc.isScratchpad) {
                                        onSelectDocument(doc.id)
                                        editingSidebarDocId = doc.id
                                    } else {
                                        onSelectDocument(doc.id)
                                    }
                                },
                                onCommitRename = { newName ->
                                    editingSidebarDocId = null
                                    onRenameDocument(doc.id, newName)
                                },
                                onCancelRename = {
                                    editingSidebarDocId = null
                                }
                            )
                        },
                        badge = {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(4.dp)
                            ) {
                                if (doc.isDirty) {
                                    Badge()
                                }
                                IconButton(
                                    onClick = { docMenuExpanded = true },
                                    modifier = Modifier.size(24.dp)
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.MoreVert,
                                        contentDescription = stringResource(R.string.action_more_options),
                                        modifier = Modifier.size(15.dp)
                                    )
                                }
                                if (!doc.isScratchpad && uiState.documents.size > 1) {
                                    IconButton(
                                        onClick = { onCloseDocument(doc.id) },
                                        modifier = Modifier.size(24.dp)
                                    ) {
                                        Icon(
                                            imageVector = Icons.Default.Close,
                                            contentDescription = stringResource(R.string.action_close_tab),
                                            modifier = Modifier.size(15.dp)
                                        )
                                    }
                                }
                            }
                        },
                        colors = NavigationDrawerItemDefaults.colors(
                            unselectedContainerColor = MaterialTheme.colorScheme.surfaceContainerLow
                        ),
                        modifier = Modifier.height(44.dp)
                    )

                    DropdownMenu(
                        expanded = docMenuExpanded,
                        onDismissRequest = { docMenuExpanded = false }
                    ) {
                        if (!doc.isScratchpad) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.action_rename_document)) },
                                onClick = {
                                    docMenuExpanded = false
                                    onSelectDocument(doc.id)
                                    editingSidebarDocId = doc.id
                                }
                            )
                        }
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_save)) },
                            onClick = {
                                docMenuExpanded = false
                                onSaveDocument(doc.id)
                            }
                        )
                        if (!doc.isScratchpad && uiState.documents.size > 1) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.action_close_tab)) },
                                onClick = {
                                    docMenuExpanded = false
                                    onCloseDocument(doc.id)
                                }
                            )
                        }
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_close_other_tabs)) },
                            onClick = {
                                docMenuExpanded = false
                                onCloseOtherDocuments(doc.id)
                            }
                        )
                    }
                }
            }
        }

        if (showMobileToolShortcuts && onOpenMobileTool != null) {
            Spacer(modifier = Modifier.height(10.dp))
            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
            Spacer(modifier = Modifier.height(8.dp))
            FlowRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(6.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                AssistChip(
                    onClick = { onOpenMobileTool(WorkspaceToolPanel.TEXT_FACTORY) },
                    leadingIcon = { Icon(Icons.Default.AutoFixHigh, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    label = { Text(stringResource(R.string.nav_text_factory), fontSize = 11.5.sp) }
                )
                AssistChip(
                    onClick = { onOpenMobileTool(WorkspaceToolPanel.DIFF_TOOL) },
                    leadingIcon = { Icon(Icons.AutoMirrored.Filled.CompareArrows, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    label = { Text(stringResource(R.string.nav_diff_tool), fontSize = 11.5.sp) }
                )
                AssistChip(
                    onClick = { onOpenMobileTool(WorkspaceToolPanel.CLIPPINGS) },
                    leadingIcon = { Icon(Icons.Default.Code, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    label = { Text(stringResource(R.string.nav_clippings), fontSize = 11.5.sp) }
                )
                AssistChip(
                    onClick = { onOpenMobileTool(WorkspaceToolPanel.FIND_REPLACE) },
                    leadingIcon = { Icon(Icons.Default.Search, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    label = { Text(stringResource(R.string.nav_find_replace), fontSize = 11.5.sp) }
                )
                if (onOpenDiagnostics != null) {
                    AssistChip(
                        onClick = onOpenDiagnostics,
                        leadingIcon = { Icon(Icons.Default.BugReport, contentDescription = null, modifier = Modifier.size(16.dp)) },
                        label = { Text(stringResource(R.string.action_diagnostics), fontSize = 11.5.sp) }
                    )
                }
                if (onOpenCommandPalette != null) {
                    AssistChip(
                        onClick = onOpenCommandPalette,
                        leadingIcon = { Icon(Icons.Default.Terminal, contentDescription = null, modifier = Modifier.size(16.dp)) },
                        label = { Text(stringResource(R.string.action_command_palette), fontSize = 11.5.sp) }
                    )
                }
                AssistChip(
                    onClick = { onOpenMobileTool(WorkspaceToolPanel.SETTINGS) },
                    leadingIcon = { Icon(Icons.Default.Settings, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    label = { Text(stringResource(R.string.nav_settings), fontSize = 11.5.sp) }
                )
                if (onOpenUpdates != null) {
                    AssistChip(
                        onClick = onOpenUpdates,
                        leadingIcon = { Icon(Icons.Default.SystemUpdateAlt, contentDescription = null, modifier = Modifier.size(16.dp)) },
                        label = { Text("v${cleanVersionLabel(uiState.installedVersionName)}", fontSize = 11.5.sp) }
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(10.dp))
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
        Spacer(modifier = Modifier.height(8.dp))

        // Section 2: Disk Browser (SAF Mounted Directory Tree)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 4.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "${stringResource(R.string.nav_disk_browser)}: ${uiState.diskBrowserRootName}",
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.weight(1f)
            )
            Row {
                IconButton(onClick = onRefreshFolder, modifier = Modifier.size(32.dp)) {
                    Icon(
                        imageVector = Icons.Default.Refresh,
                        contentDescription = stringResource(R.string.refresh_folder),
                        modifier = Modifier.size(18.dp)
                    )
                }
                IconButton(onClick = onMountFolder, modifier = Modifier.size(32.dp)) {
                    Icon(
                        imageVector = Icons.Default.CreateNewFolder,
                        contentDescription = stringResource(R.string.action_open_folder),
                        modifier = Modifier.size(18.dp)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(6.dp))

        if (uiState.diskBrowserNodes.isEmpty()) {
            Surface(
                shape = MaterialTheme.shapes.medium,
                color = MaterialTheme.colorScheme.surfaceContainer,
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(16.dp),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(
                        text = stringResource(R.string.empty_folder_hint),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(12.dp))
                    OutlinedButton(onClick = onMountFolder) {
                        Icon(Icons.Default.FolderOpen, contentDescription = null, modifier = Modifier.size(16.dp))
                        Spacer(modifier = Modifier.width(6.dp))
                        Text(stringResource(R.string.action_open_folder))
                    }
                }
            }
        } else {
            val flattenedTree = remember(uiState.diskBrowserNodes) {
                flattenDiskNodes(uiState.diskBrowserNodes)
            }
            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                verticalArrangement = Arrangement.spacedBy(1.dp)
            ) {
                items(flattenedTree, key = { it.uriString }) { node ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(MaterialTheme.shapes.small)
                            .clickable { onToggleDirectoryNode(node) }
                            .padding(
                                start = (node.depth * 14 + 6).dp,
                                end = 8.dp,
                                top = 7.dp,
                                bottom = 7.dp
                            ),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        if (node.isDirectory) {
                            Icon(
                                imageVector = if (node.isExpanded) Icons.Default.ExpandMore else Icons.Default.ChevronRight,
                                contentDescription = null,
                                modifier = Modifier.size(16.dp)
                            )
                            Icon(
                                imageVector = if (node.isExpanded) Icons.Default.FolderOpen else Icons.Default.Folder,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.primary,
                                modifier = Modifier.size(17.dp)
                            )
                        } else {
                            Spacer(modifier = Modifier.width(16.dp))
                            Icon(
                                imageVector = Icons.AutoMirrored.Filled.InsertDriveFile,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.secondary,
                                modifier = Modifier.size(16.dp)
                            )
                        }
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = node.name,
                            style = MaterialTheme.typography.bodyMedium,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }
        }
    }
}

private fun flattenDiskNodes(nodes: List<DiskBrowserNode>): List<DiskBrowserNode> {
    val result = ArrayList<DiskBrowserNode>()
    fun recurse(list: List<DiskBrowserNode>) {
        for (node in list) {
            result.add(node)
            if (node.isDirectory && node.isExpanded && node.children.isNotEmpty()) {
                recurse(node.children)
            }
        }
    }
    recurse(nodes)
    return result
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun MobileTopActionBar(
    uiState: GravityEditUiState,
    viewModel: GravityEditViewModel,
    functionMenuExpanded: Boolean,
    onFunctionMenuExpandedChange: (Boolean) -> Unit,
    onOpenDrawer: () -> Unit
) {
    var overflowMenuExpanded by remember { mutableStateOf(false) }

    TopAppBar(
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = MaterialTheme.colorScheme.surfaceContainer
        ),
        navigationIcon = {
            IconButton(onClick = onOpenDrawer) {
                Icon(Icons.Default.Menu, contentDescription = stringResource(R.string.nav_disk_browser))
            }
        },
        title = {
            Box {
                TextButton(
                    onClick = { onFunctionMenuExpandedChange(true) },
                    contentPadding = PaddingValues(horizontal = 8.dp, vertical = 4.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Functions,
                        contentDescription = null,
                        modifier = Modifier.size(18.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "${uiState.focusedDocument?.title ?: stringResource(R.string.app_name)} (${uiState.astSymbols.size})",
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        style = MaterialTheme.typography.titleSmall
                    )
                    Icon(
                        imageVector = Icons.Default.ExpandMore,
                        contentDescription = null,
                        modifier = Modifier.size(16.dp)
                    )
                }
                FunctionNavigatorDropdownMenu(
                    expanded = functionMenuExpanded,
                    symbols = uiState.astSymbols,
                    onDismiss = { onFunctionMenuExpandedChange(false) },
                    onSelectSymbol = { sym ->
                        onFunctionMenuExpandedChange(false)
                        viewModel.jumpToAstSymbol(sym)
                    }
                )
            }
        },
        actions = {
            IconButton(onClick = viewModel::requestSaveActiveDocument) {
                Icon(Icons.Default.Save, contentDescription = stringResource(R.string.action_save))
            }
            IconButton(onClick = { viewModel.openInlineFindBar(withReplace = false) }) {
                Icon(Icons.Default.Search, contentDescription = stringResource(R.string.nav_find_replace))
            }
            IconButton(onClick = { viewModel.setSoftWrap(!uiState.softWrap) }) {
                Icon(
                    imageVector = Icons.AutoMirrored.Filled.Notes,
                    contentDescription = stringResource(R.string.soft_wrap),
                    tint = if (uiState.softWrap) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            if (uiState.focusedDocument?.language == SyntaxLanguage.POWERSHELL || uiState.isScriptRunning) {
                IconButton(onClick = viewModel::runActiveScript) {
                    Icon(
                        imageVector = Icons.Default.PlayArrow,
                        contentDescription = stringResource(R.string.action_run_powershell),
                        tint = MaterialTheme.colorScheme.primary
                    )
                }
            }
            Box {
                IconButton(onClick = { overflowMenuExpanded = true }) {
                    Icon(Icons.Default.MoreVert, contentDescription = stringResource(R.string.action_more_options))
                }
                WorkspaceOverflowDropdownMenu(
                    expanded = overflowMenuExpanded,
                    installedVersion = cleanVersionLabel(uiState.installedVersionName),
                    viewModel = viewModel,
                    onDismiss = { overflowMenuExpanded = false }
                )
            }
        }
    )
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun DesktopTopActionBar(
    uiState: GravityEditUiState,
    viewModel: GravityEditViewModel,
    functionMenuExpanded: Boolean,
    onFunctionMenuExpandedChange: (Boolean) -> Unit
) {
    var overflowMenuExpanded by remember { mutableStateOf(false) }
    val isWideDesktopToolbar = LocalConfiguration.current.screenWidthDp >= 960
    val anyLeftPaneOpen = uiState.isNavigationRailVisible || uiState.isLeftSidebarVisible

    TopAppBar(
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = MaterialTheme.colorScheme.surfaceContainer
        ),
        navigationIcon = {
            IconButton(onClick = viewModel::toggleLeftNavigationPanes) {
                Icon(
                    imageVector = if (anyLeftPaneOpen) Icons.Default.Close else Icons.Default.Menu,
                    contentDescription = stringResource(R.string.nav_disk_browser),
                    tint = if (anyLeftPaneOpen) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface
                )
            }
        },
        title = {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Text(
                    text = uiState.focusedDocument?.title ?: stringResource(R.string.app_name),
                    style = MaterialTheme.typography.titleMedium,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.widthIn(max = if (isWideDesktopToolbar) 220.dp else 132.dp)
                )
                Box {
                    if (isWideDesktopToolbar) {
                        AssistChip(
                            onClick = { onFunctionMenuExpandedChange(true) },
                            leadingIcon = {
                                Icon(
                                    imageVector = Icons.Default.Functions,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                            },
                            trailingIcon = {
                                Icon(
                                    imageVector = Icons.Default.ExpandMore,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                            },
                            label = {
                                Text(
                                    text = "${stringResource(R.string.function_navigator)} (${uiState.astSymbols.size})",
                                    maxLines = 1
                                )
                            }
                        )
                    } else {
                        TextButton(
                            onClick = { onFunctionMenuExpandedChange(true) },
                            contentPadding = PaddingValues(horizontal = 6.dp, vertical = 2.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.Functions,
                                contentDescription = stringResource(R.string.function_navigator),
                                modifier = Modifier.size(16.dp)
                            )
                            Spacer(modifier = Modifier.width(3.dp))
                            Text(
                                text = "(${uiState.astSymbols.size})",
                                maxLines = 1,
                                style = MaterialTheme.typography.labelMedium
                            )
                        }
                    }
                    FunctionNavigatorDropdownMenu(
                        expanded = functionMenuExpanded,
                        symbols = uiState.astSymbols,
                        onDismiss = { onFunctionMenuExpandedChange(false) },
                        onSelectSymbol = { sym ->
                            onFunctionMenuExpandedChange(false)
                            viewModel.jumpToAstSymbol(sym)
                        }
                    )
                }
            }
        },
        actions = {
            IconButton(onClick = viewModel::createInstantUntitledTab) {
                Icon(Icons.Default.Add, contentDescription = stringResource(R.string.action_new_file))
            }
            IconButton(onClick = viewModel::requestOpenFile) {
                Icon(Icons.Default.FileOpen, contentDescription = stringResource(R.string.action_open_file))
            }
            IconButton(onClick = viewModel::requestSaveActiveDocument) {
                Icon(Icons.Default.Save, contentDescription = stringResource(R.string.action_save))
            }
            if (isWideDesktopToolbar) {
                IconButton(onClick = viewModel::requestSaveAsActiveDocument) {
                    Icon(Icons.Default.SaveAs, contentDescription = stringResource(R.string.action_save_as))
                }
            }

            VerticalDivider(
                modifier = Modifier
                    .height(24.dp)
                    .padding(horizontal = 2.dp)
            )

            IconButton(
                onClick = { viewModel.undo() },
                enabled = uiState.focusedDocument?.undoStack?.isNotEmpty() == true
            ) {
                Icon(Icons.AutoMirrored.Filled.Undo, contentDescription = stringResource(R.string.action_undo))
            }
            IconButton(
                onClick = { viewModel.redo() },
                enabled = uiState.focusedDocument?.redoStack?.isNotEmpty() == true
            ) {
                Icon(Icons.AutoMirrored.Filled.Redo, contentDescription = stringResource(R.string.action_redo))
            }

            VerticalDivider(
                modifier = Modifier
                    .height(24.dp)
                    .padding(horizontal = 2.dp)
            )

            IconButton(onClick = { viewModel.openInlineFindBar(withReplace = false) }) {
                Icon(Icons.Default.Search, contentDescription = stringResource(R.string.nav_find_replace))
            }
            IconButton(onClick = { viewModel.setSoftWrap(!uiState.softWrap) }) {
                Icon(
                    imageVector = Icons.AutoMirrored.Filled.Notes,
                    contentDescription = stringResource(R.string.soft_wrap),
                    tint = if (uiState.softWrap) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            IconButton(onClick = { viewModel.setShowInvisibles(!uiState.showInvisibles) }) {
                Text(
                    text = "¶",
                    fontWeight = FontWeight.Bold,
                    color = if (uiState.showInvisibles) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            if (isWideDesktopToolbar) {
                IconButton(onClick = { viewModel.setTextFactoryModalVisible(true) }) {
                    Icon(Icons.Default.AutoFixHigh, contentDescription = stringResource(R.string.nav_text_factory))
                }
                IconButton(onClick = { viewModel.setDiffModalVisible(true) }) {
                    Icon(Icons.AutoMirrored.Filled.CompareArrows, contentDescription = stringResource(R.string.nav_diff_tool))
                }
            }
            if (uiState.focusedDocument?.language == SyntaxLanguage.POWERSHELL || uiState.isScriptRunning) {
                FilledTonalIconButton(onClick = viewModel::runActiveScript) {
                    Icon(Icons.Default.PlayArrow, contentDescription = stringResource(R.string.action_run_powershell))
                }
            }

            if (isWideDesktopToolbar) {
                Spacer(modifier = Modifier.width(6.dp))

                // Native Material 3 SingleChoiceSegmentedButtonRow for Split-View Mode
                val splitModes = listOf(
                    Triple(SplitViewMode.NONE, Icons.Default.Splitscreen, R.string.split_none),
                    Triple(SplitViewMode.VERTICAL, Icons.Default.ViewColumn, R.string.split_vertical),
                    Triple(SplitViewMode.HORIZONTAL, Icons.Default.ViewStream, R.string.split_horizontal)
                )
                SingleChoiceSegmentedButtonRow {
                    splitModes.forEachIndexed { index, (mode, icon, contentDescRes) ->
                        SegmentedButton(
                            selected = uiState.splitViewMode == mode,
                            onClick = { viewModel.setSplitViewMode(mode) },
                            shape = SegmentedButtonDefaults.itemShape(index = index, count = splitModes.size),
                            icon = {}
                        ) {
                            Icon(
                                imageVector = icon,
                                contentDescription = stringResource(contentDescRes),
                                modifier = Modifier.size(18.dp)
                            )
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.width(4.dp))

            Box {
                IconButton(onClick = { overflowMenuExpanded = true }) {
                    Icon(Icons.Default.MoreVert, contentDescription = stringResource(R.string.action_more_options))
                }
                WorkspaceOverflowDropdownMenu(
                    expanded = overflowMenuExpanded,
                    installedVersion = cleanVersionLabel(uiState.installedVersionName),
                    viewModel = viewModel,
                    onDismiss = { overflowMenuExpanded = false }
                )
            }
        }
    )
}

@Composable
private fun WorkspaceOverflowDropdownMenu(
    expanded: Boolean,
    installedVersion: String,
    viewModel: GravityEditViewModel,
    onDismiss: () -> Unit
) {
    DropdownMenu(
        expanded = expanded,
        onDismissRequest = onDismiss
    ) {
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_new_file)) },
            trailingIcon = { ShortcutBadge("Ctrl+N") },
            onClick = {
                onDismiss()
                viewModel.createInstantUntitledTab()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Description, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_new_from_template)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+N") },
            onClick = {
                onDismiss()
                viewModel.setNewDocumentDialogVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.FileOpen, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_open_file)) },
            trailingIcon = { ShortcutBadge("Ctrl+O") },
            onClick = {
                onDismiss()
                viewModel.requestOpenFile()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.FolderOpen, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_open_folder)) },
            onClick = {
                onDismiss()
                viewModel.requestMountProjectFolder()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Terminal, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_open_remote_sftp)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+K") },
            onClick = {
                onDismiss()
                viewModel.openSftpModal()
            }
        )
        val recents = viewModel.uiState.value.recentFileUris
        if (recents.isNotEmpty()) {
            HorizontalDivider()
            recents.take(4).forEach { (name, uriStr) ->
                DropdownMenuItem(
                    leadingIcon = { Icon(Icons.AutoMirrored.Filled.InsertDriveFile, contentDescription = null, modifier = Modifier.size(16.dp)) },
                    text = { Text(stringResource(R.string.action_recent_file_prefix, name), maxLines = 1, overflow = TextOverflow.Ellipsis) },
                    onClick = {
                        onDismiss()
                        viewModel.openRecentFile(uriStr)
                    }
                )
            }
            DropdownMenuItem(
                text = { Text(stringResource(R.string.action_clear_recent_files)) },
                onClick = {
                    onDismiss()
                    viewModel.clearRecentFiles()
                }
            )
            HorizontalDivider()
        }
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Save, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_save)) },
            trailingIcon = { ShortcutBadge("Ctrl+S") },
            onClick = {
                onDismiss()
                viewModel.requestSaveActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.SaveAs, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_save_as)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+S") },
            onClick = {
                onDismiss()
                viewModel.requestSaveAsActiveDocument()
            }
        )

        HorizontalDivider()

        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.ContentCopy, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_duplicate_line)) },
            trailingIcon = { ShortcutBadge("Ctrl+D") },
            onClick = {
                onDismiss()
                viewModel.duplicateCurrentLine()
            }
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.action_move_line_up)) },
            trailingIcon = { ShortcutBadge("Alt+↑") },
            onClick = {
                onDismiss()
                viewModel.moveSelectedLines(up = true)
            }
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.action_move_line_down)) },
            trailingIcon = { ShortcutBadge("Alt+↓") },
            onClick = {
                onDismiss()
                viewModel.moveSelectedLines(up = false)
            }
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.action_join_lines)) },
            onClick = {
                onDismiss()
                viewModel.joinSelectedOrCurrentLines()
            }
        )
        val removeEmptyLabel = stringResource(R.string.action_remove_empty_lines)
        DropdownMenuItem(
            text = { Text(removeEmptyLabel) },
            onClick = {
                onDismiss()
                viewModel.applyDirectTextTransform(removeEmptyLabel) { TextTransformEngine.removeEmptyLines(it, includeWhitespaceOnly = false) }
            }
        )
        val trimBothLabel = stringResource(R.string.action_trim_leading_trailing)
        DropdownMenuItem(
            text = { Text(trimBothLabel) },
            onClick = {
                onDismiss()
                viewModel.applyDirectTextTransform(trimBothLabel) { TextTransformEngine.trimLeadingAndTrailingWhitespace(it) }
            }
        )
        val natSortLabel = stringResource(R.string.action_sort_natural_asc)
        DropdownMenuItem(
            text = { Text(natSortLabel) },
            onClick = {
                onDismiss()
                viewModel.applyDirectTextTransform(natSortLabel) { TextTransformEngine.sortLinesNatural(it, ascending = true) }
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.SelectAll, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_select_line)) },
            trailingIcon = { ShortcutBadge("Ctrl+L") },
            onClick = {
                onDismiss()
                viewModel.selectCurrentLine()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Tag, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_toggle_comment)) },
            trailingIcon = { ShortcutBadge("Ctrl+/") },
            onClick = {
                onDismiss()
                viewModel.toggleCommentOnSelection()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.AutoMirrored.Filled.FormatIndentIncrease, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_indent)) },
            trailingIcon = { ShortcutBadge("Tab") },
            onClick = {
                onDismiss()
                viewModel.indentSelection()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.AutoMirrored.Filled.FormatIndentDecrease, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_unindent)) },
            trailingIcon = { ShortcutBadge("⇧+Tab") },
            onClick = {
                onDismiss()
                viewModel.unindentSelection()
            }
        )

        HorizontalDivider()

        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Tag, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_converter_hex)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+H") },
            onClick = {
                onDismiss()
                viewModel.setConverterHexModalVisible(true)
            }
        )
        DropdownMenuItem(
            text = {
                val rec = viewModel.uiState.value.isRecordingMacro
                Text(
                    if (rec) {
                        "${stringResource(R.string.macro_modal_title)} (● ${stringResource(R.string.macro_rec_badge)})"
                    } else {
                        stringResource(R.string.macro_modal_title)
                    }
                )
            },
            onClick = {
                onDismiss()
                viewModel.setMacroModalVisible(true)
            }
        )
        DropdownMenuItem(
            text = {
                val mapOn = viewModel.uiState.value.showDocumentMap
                Text("${stringResource(R.string.action_document_map)}${if (mapOn) " ✓" else ""}")
            },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+M") },
            onClick = {
                onDismiss()
                viewModel.setShowDocumentMap(!viewModel.uiState.value.showDocumentMap)
            }
        )
        DropdownMenuItem(
            text = { Text(stringResource(R.string.action_search_open_tabs)) },
            onClick = {
                onDismiss()
                viewModel.runOpenTabsSearch()
                viewModel.setFindReplaceModalVisible(true, initialTab = 3)
            }
        )
        HorizontalDivider()

        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_run_powershell)) },
            trailingIcon = { ShortcutBadge("Ctrl+R") },
            onClick = {
                onDismiss()
                viewModel.runActiveScript()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Terminal, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_evaluate_worksheet)) },
            trailingIcon = { ShortcutBadge("Ctrl+↵") },
            onClick = {
                onDismiss()
                viewModel.evaluateWorksheetInline()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Functions, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_ps_show_command)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+I") },
            onClick = {
                onDismiss()
                viewModel.openParameterFormBuilder()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Description, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_ps_quick_help)) },
            trailingIcon = { ShortcutBadge("F1") },
            onClick = {
                onDismiss()
                viewModel.openQuickHelpForCursor()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.BugReport, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_run_pester)) },
            trailingIcon = { ShortcutBadge("Ctrl+Alt+T") },
            onClick = {
                onDismiss()
                viewModel.openAndRunPesterSuite()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.ViewColumn, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_toggle_data_grid)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+G") },
            onClick = {
                onDismiss()
                viewModel.toggleDataGridMode()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Splitscreen, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_toggle_live_preview)) },
            trailingIcon = { ShortcutBadge("Ctrl+Alt+P") },
            onClick = {
                onDismiss()
                viewModel.toggleLiveMarkdownPreview()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.ViewColumn, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_column_block_edit)) },
            trailingIcon = { ShortcutBadge("Ctrl+⇧+B") },
            onClick = {
                onDismiss()
                viewModel.openColumnEditModal()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_toggle_bookmark)) },
            trailingIcon = { ShortcutBadge("Ctrl+F2") },
            onClick = {
                onDismiss()
                viewModel.toggleBookmarkOnCurrentLine()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_next_bookmark)) },
            trailingIcon = { ShortcutBadge("F2") },
            onClick = {
                onDismiss()
                viewModel.jumpToNextBookmark(forward = true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_copy_bookmarked)) },
            onClick = {
                onDismiss()
                viewModel.copyBookmarkedLinesInActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_keep_only_bookmarked)) },
            onClick = {
                onDismiss()
                viewModel.keepOnlyBookmarkedLinesInActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_delete_bookmarked)) },
            onClick = {
                onDismiss()
                viewModel.deleteBookmarkedLinesInActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Bookmark, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_invert_bookmarks)) },
            onClick = {
                onDismiss()
                viewModel.invertBookmarksInActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Refresh, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_toggle_live_tail)) },
            onClick = {
                onDismiss()
                viewModel.toggleLiveTailOnActiveDocument()
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Functions, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.go_to_line_title)) },
            trailingIcon = { ShortcutBadge("Ctrl+G") },
            onClick = {
                onDismiss()
                viewModel.setGoToLineDialogVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Terminal, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_command_palette)) },
            trailingIcon = { ShortcutBadge("Ctrl+P") },
            onClick = {
                onDismiss()
                viewModel.setCommandPaletteModalVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.BugReport, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_diagnostics)) },
            onClick = {
                onDismiss()
                viewModel.setDiagnosticsModalVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.AutoFixHigh, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.nav_text_factory)) },
            onClick = {
                onDismiss()
                viewModel.setTextFactoryModalVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.AutoMirrored.Filled.CompareArrows, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.nav_diff_tool)) },
            onClick = {
                onDismiss()
                viewModel.setDiffModalVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Code, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.nav_clippings)) },
            onClick = {
                onDismiss()
                viewModel.setClippingsModalVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.AutoMirrored.Filled.Notes, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.nav_scratchpad)) },
            onClick = {
                onDismiss()
                viewModel.switchToScratchpad()
            }
        )

        HorizontalDivider()

        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Splitscreen, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.split_none)) },
            onClick = {
                onDismiss()
                viewModel.setSplitViewMode(SplitViewMode.NONE)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.ViewColumn, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.split_vertical)) },
            onClick = {
                onDismiss()
                viewModel.setSplitViewMode(SplitViewMode.VERTICAL)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.ViewStream, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.split_horizontal)) },
            onClick = {
                onDismiss()
                viewModel.setSplitViewMode(SplitViewMode.HORIZONTAL)
            }
        )

        HorizontalDivider()

        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.Settings, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.nav_settings)) },
            onClick = {
                onDismiss()
                viewModel.setSettingsDialogVisible(true)
            }
        )
        DropdownMenuItem(
            leadingIcon = { Icon(Icons.Default.SystemUpdateAlt, contentDescription = null, modifier = Modifier.size(18.dp)) },
            text = { Text(stringResource(R.string.action_check_updates)) },
            trailingIcon = { ShortcutBadge("v$installedVersion") },
            onClick = {
                onDismiss()
                viewModel.setUpdateModalVisible(true)
            }
        )
    }
}

@Composable
private fun ShortcutBadge(label: String) {
    Text(
        text = label,
        fontFamily = JetBrainsMonoFontFamily,
        fontSize = 10.5.sp,
        color = MaterialTheme.colorScheme.onSurfaceVariant
    )
}

@Composable
private fun FunctionNavigatorDropdownMenu(
    expanded: Boolean,
    symbols: List<AstSymbol>,
    onDismiss: () -> Unit,
    onSelectSymbol: (AstSymbol) -> Unit
) {
    DropdownMenu(
        expanded = expanded,
        onDismissRequest = onDismiss,
        modifier = Modifier.heightIn(max = 420.dp)
    ) {
        if (symbols.isEmpty()) {
            DropdownMenuItem(
                text = { Text(stringResource(R.string.function_navigator_empty)) },
                onClick = onDismiss
            )
        } else {
            symbols.forEach { sym ->
                DropdownMenuItem(
                    text = {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Surface(
                                shape = MaterialTheme.shapes.extraSmall,
                                color = MaterialTheme.colorScheme.primaryContainer
                            ) {
                                Text(
                                    text = sym.kind.badge,
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.onPrimaryContainer,
                                    modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)
                                )
                            }
                            Text(
                                text = sym.signature,
                                fontFamily = JetBrainsMonoFontFamily,
                                fontSize = 12.sp,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.widthIn(max = 340.dp)
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                text = "Ln ${sym.lineNumber}",
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    },
                    onClick = { onSelectSymbol(sym) }
                )
            }
        }
    }
}

// Native Material 3 SecondaryScrollableTabRow + Tab
@OptIn(ExperimentalFoundationApi::class, ExperimentalMaterial3Api::class)
@Composable
private fun MultiDocumentTabBar(
    documents: List<EditorDocument>,
    activeDocumentId: String,
    onSelectTab: (String) -> Unit,
    onRenameTab: (docId: String, newTitle: String) -> Unit,
    onCloseTab: (String) -> Unit,
    onCloseOtherTabs: (String) -> Unit,
    onMoveTab: (fromIndex: Int, toIndex: Int) -> Unit,
    onSaveTab: (String) -> Unit,
    onNewTab: () -> Unit,
    onToggleReadOnly: (String) -> Unit = {},
    onTogglePinTab: (String) -> Unit = {},
    onSetTabColorTag: (String, TabColorTag) -> Unit = { _, _ -> }
) {
    var editingTabDocId by remember { mutableStateOf<String?>(null) }
    var lastTapDocId by remember { mutableStateOf("") }
    var lastTapUptimeMs by remember { mutableStateOf(0L) }

    val selectedIndex = documents.indexOfFirst { it.id == activeDocumentId }.coerceAtLeast(0)

    Surface(
        color = MaterialTheme.colorScheme.surfaceContainerLow,
        modifier = Modifier.fillMaxWidth()
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            if (documents.isNotEmpty()) {
                SecondaryScrollableTabRow(
                    selectedTabIndex = selectedIndex,
                    edgePadding = 0.dp,
                    containerColor = MaterialTheme.colorScheme.surfaceContainerLow,
                    modifier = Modifier.weight(1f)
                ) {
                    documents.forEachIndexed { index, doc ->
                        val isSelected = doc.id == activeDocumentId
                        var contextMenuExpanded by remember { mutableStateOf(false) }

                        Box {
                            Tab(
                                selected = isSelected,
                                onClick = {
                                    val nowMs = android.os.SystemClock.uptimeMillis()
                                    val isDoubleTap = (lastTapDocId == doc.id) && ((nowMs - lastTapUptimeMs) <= 320L)
                                    lastTapDocId = doc.id
                                    lastTapUptimeMs = nowMs
                                    if (isDoubleTap && !doc.isScratchpad) {
                                        onSelectTab(doc.id)
                                        editingTabDocId = doc.id
                                    } else {
                                        editingTabDocId = null
                                        onSelectTab(doc.id)
                                    }
                                },
                                modifier = Modifier.combinedClickable(
                                    onClick = {
                                        val nowMs = android.os.SystemClock.uptimeMillis()
                                        val isDoubleTap = (lastTapDocId == doc.id) && ((nowMs - lastTapUptimeMs) <= 320L)
                                        lastTapDocId = doc.id
                                        lastTapUptimeMs = nowMs
                                        if (isDoubleTap && !doc.isScratchpad) {
                                            onSelectTab(doc.id)
                                            editingTabDocId = doc.id
                                        } else {
                                            editingTabDocId = null
                                            onSelectTab(doc.id)
                                        }
                                    },
                                    onLongClick = { contextMenuExpanded = true }
                                )
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                                ) {
                                    val tagColor = doc.tabColorTag.composeColor()
                                    if (tagColor != null) {
                                        Box(
                                            modifier = Modifier
                                                .size(8.dp)
                                                .background(tagColor, CircleShape)
                                        )
                                    }
                                    if (doc.isPinned) {
                                        Text("📌", fontSize = 11.sp)
                                    }
                                    if (doc.isDirty) {
                                        Badge()
                                    }
                                    InlineEditableDocumentTitle(
                                        title = doc.title,
                                        isEditing = editingTabDocId == doc.id,
                                        isSelected = isSelected,
                                        onStartEditing = {
                                            if (!doc.isScratchpad) {
                                                onSelectTab(doc.id)
                                                editingTabDocId = doc.id
                                            }
                                        },
                                        onCommitRename = { newName ->
                                            editingTabDocId = null
                                            onRenameTab(doc.id, newName)
                                        },
                                        onCancelRename = {
                                            editingTabDocId = null
                                        }
                                    )
                                    if (doc.isReadOnly) {
                                        Icon(
                                            imageVector = Icons.Default.Lock,
                                            contentDescription = stringResource(R.string.action_read_only),
                                            tint = MaterialTheme.colorScheme.tertiary,
                                            modifier = Modifier.size(14.dp)
                                        )
                                    }
                                    if (!doc.isScratchpad && !doc.isPinned && documents.size > 1) {
                                        Icon(
                                            imageVector = Icons.Default.Close,
                                            contentDescription = stringResource(R.string.action_close_tab),
                                            modifier = Modifier
                                                .size(16.dp)
                                                .clip(CircleShape)
                                                .clickable { onCloseTab(doc.id) }
                                        )
                                    }
                                }
                            }

                            DropdownMenu(
                                expanded = contextMenuExpanded,
                                onDismissRequest = { contextMenuExpanded = false }
                            ) {
                                if (!doc.isScratchpad) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_rename_document)) },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onSelectTab(doc.id)
                                            editingTabDocId = doc.id
                                        }
                                    )
                                }
                                DropdownMenuItem(
                                    text = { Text(stringResource(R.string.action_save)) },
                                    onClick = {
                                        contextMenuExpanded = false
                                        onSaveTab(doc.id)
                                    }
                                )
                                DropdownMenuItem(
                                    text = {
                                        Text("${stringResource(R.string.action_read_only)}${if (doc.isReadOnly) " ✓" else ""}")
                                    },
                                    onClick = {
                                        contextMenuExpanded = false
                                        onToggleReadOnly(doc.id)
                                    }
                                )
                                if (!doc.isScratchpad) {
                                    DropdownMenuItem(
                                        text = {
                                            Text(
                                                if (doc.isPinned) {
                                                    stringResource(R.string.action_unpin_tab)
                                                } else {
                                                    stringResource(R.string.action_pin_tab)
                                                }
                                            )
                                        },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onTogglePinTab(doc.id)
                                        }
                                    )
                                    DropdownMenuItem(
                                        text = {
                                            Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                                                Text(stringResource(R.string.action_tab_color))
                                                TabColorTag.entries.forEach { tag ->
                                                    val c = tag.composeColor()
                                                    Box(
                                                        modifier = Modifier
                                                            .size(14.dp)
                                                            .background(c ?: Color.Transparent, CircleShape)
                                                            .border(1.dp, MaterialTheme.colorScheme.outline, CircleShape)
                                                            .clickable {
                                                                contextMenuExpanded = false
                                                                onSetTabColorTag(doc.id, tag)
                                                            }
                                                    )
                                                }
                                            }
                                        },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onSetTabColorTag(doc.id, TabColorTag.NONE)
                                        }
                                    )
                                }
                                if (index > 0) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_move_tab_left)) },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onMoveTab(index, index - 1)
                                        }
                                    )
                                }
                                if (index < documents.lastIndex) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_move_tab_right)) },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onMoveTab(index, index + 1)
                                        }
                                    )
                                }
                                if (!doc.isScratchpad && documents.size > 1) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_close_tab)) },
                                        onClick = {
                                            contextMenuExpanded = false
                                            onCloseTab(doc.id)
                                        }
                                    )
                                }
                                DropdownMenuItem(
                                    text = { Text(stringResource(R.string.action_close_other_tabs)) },
                                    onClick = {
                                        contextMenuExpanded = false
                                        onCloseOtherTabs(doc.id)
                                    }
                                )
                            }
                        }
                    }
                }
            } else {
                Spacer(modifier = Modifier.weight(1f))
            }

            VerticalDivider(modifier = Modifier.height(24.dp))

            IconButton(onClick = onNewTab) {
                Icon(
                    imageVector = Icons.Default.Add,
                    contentDescription = stringResource(R.string.action_new_file)
                )
            }
        }
    }
}

@Composable
private fun InlineEditableDocumentTitle(
    title: String,
    isEditing: Boolean,
    isSelected: Boolean,
    @Suppress("UNUSED_PARAMETER") onStartEditing: () -> Unit,
    onCommitRename: (String) -> Unit,
    onCancelRename: () -> Unit
) {
    if (isEditing) {
        var fieldValue by remember(title) {
            val dotIdx = title.lastIndexOf('.')
            val stemEnd = if (dotIdx > 0) dotIdx else title.length
            mutableStateOf(
                TextFieldValue(
                    text = title,
                    selection = TextRange(0, stemEnd)
                )
            )
        }
        val focusRequester = remember { FocusRequester() }
        var hadFocus by remember { mutableStateOf(false) }

        LaunchedEffect(Unit) {
            runCatching { focusRequester.requestFocus() }
        }

        BasicTextField(
            value = fieldValue,
            onValueChange = { fieldValue = it },
            singleLine = true,
            textStyle = TextStyle(
                fontFamily = JetBrainsMonoFontFamily,
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface
            ),
            cursorBrush = SolidColor(MaterialTheme.colorScheme.primary),
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
            keyboardActions = KeyboardActions(
                onDone = { onCommitRename(fieldValue.text) }
            ),
            modifier = Modifier
                .width(150.dp)
                .background(
                    MaterialTheme.colorScheme.surfaceContainerLowest,
                    MaterialTheme.shapes.extraSmall
                )
                .border(
                    1.dp,
                    MaterialTheme.colorScheme.primary,
                    MaterialTheme.shapes.extraSmall
                )
                .padding(horizontal = 8.dp, vertical = 2.dp)
                .focusRequester(focusRequester)
                .onFocusChanged { state ->
                    if (state.isFocused) {
                        hadFocus = true
                    } else if (hadFocus) {
                        onCommitRename(fieldValue.text)
                    }
                }
                .onPreviewKeyEvent { keyEvent ->
                    if (keyEvent.type == KeyEventType.KeyDown) {
                        when (keyEvent.key) {
                            Key.Enter -> {
                                onCommitRename(fieldValue.text)
                                true
                            }
                            Key.Escape -> {
                                onCancelRename()
                                true
                            }
                            else -> false
                        }
                    } else {
                        false
                    }
                }
        )
    } else {
        Text(
            text = title,
            style = MaterialTheme.typography.labelLarge,
            fontWeight = if (isSelected) FontWeight.SemiBold else FontWeight.Normal,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            color = if (isSelected) {
                MaterialTheme.colorScheme.primary
            } else {
                MaterialTheme.colorScheme.onSurfaceVariant
            }
        )
    }
}

@Composable
private fun ContextualV150InspectorBar(
    document: EditorDocument,
    canGrid: Boolean,
    isGridActive: Boolean,
    canPreview: Boolean,
    isPreviewActive: Boolean,
    onToggleGrid: () -> Unit,
    onTogglePreview: () -> Unit
) {
    Surface(
        color = MaterialTheme.colorScheme.surfaceContainerLow,
        modifier = Modifier.fillMaxWidth()
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            if (document.remoteLocation != null) {
                Text(
                    text = document.remoteLocation.displayBadge,
                    fontFamily = JetBrainsMonoFontFamily,
                    fontSize = 11.sp,
                    color = MaterialTheme.colorScheme.primary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
            Spacer(modifier = Modifier.weight(1f))
            if (canGrid) {
                FilterChip(
                    selected = isGridActive,
                    onClick = onToggleGrid,
                    leadingIcon = if (isGridActive) {
                        { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp)) }
                    } else null,
                    label = { Text(stringResource(R.string.action_toggle_data_grid), fontSize = 11.5.sp) }
                )
            }
            if (canPreview) {
                FilterChip(
                    selected = isPreviewActive,
                    onClick = onTogglePreview,
                    leadingIcon = if (isPreviewActive) {
                        { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp)) }
                    } else null,
                    label = { Text(stringResource(R.string.action_toggle_live_preview), fontSize = 11.5.sp) }
                )
            }
        }
    }
}

@Composable
private fun AdaptiveEditorSplitWorkspace(
    uiState: GravityEditUiState,
    scrollEventTarget: GravityEditUiEvent.ScrollToLine?,
    onFocusPane: (Int) -> Unit,
    onContentChange: (docId: String, newContent: String, selStart: Int, selEnd: Int) -> Unit,
    onSelectionChange: (docId: String, selStart: Int, selEnd: Int) -> Unit,
    onToggleFold: (docId: String, startLine: Int) -> Unit,
    onToggleBookmark: (docId: String, oneBasedLine: Int) -> Unit,
    onOpenDiagnostics: () -> Unit,
    onExitGrid: () -> Unit = {},
    onScrollFractionChange: (Float, Float) -> Unit = { _, _ -> },
    onJumpToFraction: (Float) -> Unit = {}
) {
    val primaryDoc = uiState.activeDocument ?: return
    val secondaryDoc = uiState.secondaryDocument ?: primaryDoc
    val focusedDocId = uiState.focusedDocument?.id

    val primaryIsFocusedDoc = primaryDoc.id == focusedDocId
    val primaryFolds = if (primaryIsFocusedDoc) {
        uiState.foldRegions
    } else {
        remember(primaryDoc.content, primaryDoc.language) {
            PowerShellEngine.extractFoldRegions(primaryDoc.content, primaryDoc.language)
        }
    }
    val primarySymbols = if (primaryIsFocusedDoc) {
        uiState.astSymbols
    } else {
        remember(primaryDoc.content, primaryDoc.language) {
            PowerShellEngine.extractAstSymbols(primaryDoc.content, primaryDoc.language)
        }
    }
    val primaryDiags = if (primaryIsFocusedDoc) {
        uiState.diagnostics
    } else {
        remember(primaryDoc.content, primaryDoc.language) {
            if (primaryDoc.language == SyntaxLanguage.POWERSHELL) {
                PowerShellEngine.analyzeScriptDiagnostics(primaryDoc.content)
            } else {
                emptyList()
            }
        }
    }

    val secondaryIsFocusedDoc = secondaryDoc.id == focusedDocId
    val secondaryFolds = if (secondaryIsFocusedDoc) {
        uiState.foldRegions
    } else {
        remember(secondaryDoc.content, secondaryDoc.language) {
            PowerShellEngine.extractFoldRegions(secondaryDoc.content, secondaryDoc.language)
        }
    }
    val secondarySymbols = if (secondaryIsFocusedDoc) {
        uiState.astSymbols
    } else {
        remember(secondaryDoc.content, secondaryDoc.language) {
            PowerShellEngine.extractAstSymbols(secondaryDoc.content, secondaryDoc.language)
        }
    }
    val secondaryDiags = if (secondaryIsFocusedDoc) {
        uiState.diagnostics
    } else {
        remember(secondaryDoc.content, secondaryDoc.language) {
            if (secondaryDoc.language == SyntaxLanguage.POWERSHELL) {
                PowerShellEngine.analyzeScriptDiagnostics(secondaryDoc.content)
            } else {
                emptyList()
            }
        }
    }

    val primaryScroll = scrollEventTarget?.takeIf { it.documentId == primaryDoc.id }
    val secondaryScroll = scrollEventTarget?.takeIf { it.documentId == secondaryDoc.id }

    when (uiState.splitViewMode) {
        SplitViewMode.NONE -> {
            if (primaryDoc.id in uiState.activeGridDocumentIds) {
                StructuredDataGridCanvas(
                    document = primaryDoc,
                    onUpdateContent = { updated ->
                        onContentChange(primaryDoc.id, updated, 0, 0)
                    },
                    onExitGrid = onExitGrid,
                    modifier = Modifier.fillMaxSize()
                )
            } else if (uiState.showLiveMarkdownPreview && MarkdownPreviewRenderer.canPreviewDocument(primaryDoc)) {
                Row(modifier = Modifier.fillMaxSize()) {
                    EditorCanvas(
                        document = primaryDoc,
                        foldRegions = primaryFolds,
                        astSymbols = primarySymbols,
                        diagnostics = primaryDiags,
                        gutterChanges = if (primaryIsFocusedDoc) uiState.activeGutterChanges else emptyMap(),
                        onOpenDiagnostics = onOpenDiagnostics,
                        searchMatches = uiState.activeDocSearchMatches,
                        activeSearchMatchIndex = uiState.currentMatchIndex,
                        fontSizeSp = uiState.effectiveFontSizeSp,
                        tabWidth = uiState.tabWidth,
                        softWrap = uiState.softWrap,
                        showInvisibles = uiState.showInvisibles,
                        showPageGuide80 = uiState.showPageGuide80,
                        showPageGuide120 = uiState.showPageGuide120,
                        enableCodeFolding = uiState.enableCodeFolding,
                        isFocusedPane = true,
                        focusRequestNonce = uiState.editorFocusRequestNonce,
                        scrollTargetLine = primaryScroll?.lineIndex,
                        scrollRequestId = primaryScroll?.requestId ?: 0L,
                        onFocusPane = { onFocusPane(0) },
                        onContentChange = { text, sStart, sEnd ->
                            onContentChange(primaryDoc.id, text, sStart, sEnd)
                        },
                        onSelectionChange = { sStart, sEnd ->
                            onSelectionChange(primaryDoc.id, sStart, sEnd)
                        },
                        onToggleFold = { line -> onToggleFold(primaryDoc.id, line) },
                        onToggleBookmark = { ln -> onToggleBookmark(primaryDoc.id, ln) },
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                    )
                    VerticalDivider(thickness = 2.dp, color = MaterialTheme.colorScheme.outlineVariant)
                    LiveMarkdownHtmlPreviewPane(
                        html = MarkdownPreviewRenderer.renderHtml(
                            content = primaryDoc.content,
                            language = primaryDoc.language,
                            fileName = primaryDoc.title,
                            isDarkTheme = uiState.themeMode != GravityThemeMode.LIGHT,
                            isOledBlack = uiState.themeMode == GravityThemeMode.AMOLED
                        ),
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                    )
                }
            } else {
                Row(modifier = Modifier.fillMaxSize()) {
                    EditorCanvas(
                        document = primaryDoc,
                        foldRegions = primaryFolds,
                        astSymbols = primarySymbols,
                        diagnostics = primaryDiags,
                        gutterChanges = if (primaryIsFocusedDoc) uiState.activeGutterChanges else emptyMap(),
                        onOpenDiagnostics = onOpenDiagnostics,
                        searchMatches = uiState.activeDocSearchMatches,
                        activeSearchMatchIndex = uiState.currentMatchIndex,
                        fontSizeSp = uiState.effectiveFontSizeSp,
                        tabWidth = uiState.tabWidth,
                        softWrap = uiState.softWrap,
                        showInvisibles = uiState.showInvisibles,
                        showPageGuide80 = uiState.showPageGuide80,
                        showPageGuide120 = uiState.showPageGuide120,
                        enableCodeFolding = uiState.enableCodeFolding,
                        isFocusedPane = true,
                        focusRequestNonce = uiState.editorFocusRequestNonce,
                        scrollTargetLine = primaryScroll?.lineIndex,
                        scrollRequestId = primaryScroll?.requestId ?: 0L,
                        onFocusPane = { onFocusPane(0) },
                        onContentChange = { text, sStart, sEnd ->
                            onContentChange(primaryDoc.id, text, sStart, sEnd)
                        },
                        onSelectionChange = { sStart, sEnd ->
                            onSelectionChange(primaryDoc.id, sStart, sEnd)
                        },
                        onToggleFold = { line -> onToggleFold(primaryDoc.id, line) },
                        onToggleBookmark = { ln -> onToggleBookmark(primaryDoc.id, ln) },
                        onScrollFractionChange = onScrollFractionChange,
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                    )
                    if (uiState.showDocumentMap) {
                        VerticalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                        DocumentMapMinimap(
                            document = primaryDoc,
                            matches = uiState.activeDocSearchMatches,
                            gutterChanges = if (primaryIsFocusedDoc) uiState.activeGutterChanges else emptyMap(),
                            scrollTopFraction = uiState.editorScrollTopFraction,
                            scrollSpanFraction = uiState.editorScrollSpanFraction,
                            isDark = uiState.themeMode != GravityThemeMode.LIGHT,
                            onJumpToFraction = onJumpToFraction
                        )
                    }
                }
            }
        }

        SplitViewMode.VERTICAL -> {
            Row(modifier = Modifier.fillMaxSize()) {
                EditorCanvas(
                    document = primaryDoc,
                    foldRegions = primaryFolds,
                    astSymbols = primarySymbols,
                    diagnostics = primaryDiags,
                    onOpenDiagnostics = onOpenDiagnostics,
                    onToggleBookmark = { ln -> onToggleBookmark(primaryDoc.id, ln) },
                    searchMatches = if (primaryIsFocusedDoc) uiState.activeDocSearchMatches else emptyList(),
                    activeSearchMatchIndex = if (primaryIsFocusedDoc) uiState.currentMatchIndex else -1,
                    fontSizeSp = uiState.effectiveFontSizeSp,
                    tabWidth = uiState.tabWidth,
                    softWrap = uiState.softWrap,
                    showInvisibles = uiState.showInvisibles,
                    showPageGuide80 = uiState.showPageGuide80,
                    showPageGuide120 = uiState.showPageGuide120,
                    enableCodeFolding = uiState.enableCodeFolding,
                    isFocusedPane = uiState.focusedPane == 0,
                    focusRequestNonce = if (uiState.focusedPane == 0) uiState.editorFocusRequestNonce else 0L,
                    scrollTargetLine = primaryScroll?.lineIndex,
                    scrollRequestId = primaryScroll?.requestId ?: 0L,
                    onFocusPane = { onFocusPane(0) },
                    onContentChange = { text, sStart, sEnd ->
                        onContentChange(primaryDoc.id, text, sStart, sEnd)
                    },
                    onSelectionChange = { sStart, sEnd ->
                        onSelectionChange(primaryDoc.id, sStart, sEnd)
                    },
                    onToggleFold = { line -> onToggleFold(primaryDoc.id, line) },
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                )
                VerticalDivider(thickness = 2.dp, color = MaterialTheme.colorScheme.outlineVariant)
                EditorCanvas(
                    document = secondaryDoc,
                    foldRegions = secondaryFolds,
                    astSymbols = secondarySymbols,
                    diagnostics = secondaryDiags,
                    onOpenDiagnostics = onOpenDiagnostics,
                    onToggleBookmark = { ln -> onToggleBookmark(secondaryDoc.id, ln) },
                    searchMatches = if (secondaryIsFocusedDoc) uiState.activeDocSearchMatches else emptyList(),
                    activeSearchMatchIndex = if (secondaryIsFocusedDoc) uiState.currentMatchIndex else -1,
                    fontSizeSp = uiState.effectiveFontSizeSp,
                    tabWidth = uiState.tabWidth,
                    softWrap = uiState.softWrap,
                    showInvisibles = uiState.showInvisibles,
                    showPageGuide80 = uiState.showPageGuide80,
                    showPageGuide120 = uiState.showPageGuide120,
                    enableCodeFolding = uiState.enableCodeFolding,
                    isFocusedPane = uiState.focusedPane == 1,
                    focusRequestNonce = if (uiState.focusedPane == 1) uiState.editorFocusRequestNonce else 0L,
                    scrollTargetLine = secondaryScroll?.lineIndex,
                    scrollRequestId = secondaryScroll?.requestId ?: 0L,
                    onFocusPane = { onFocusPane(1) },
                    onContentChange = { text, sStart, sEnd ->
                        onContentChange(secondaryDoc.id, text, sStart, sEnd)
                    },
                    onSelectionChange = { sStart, sEnd ->
                        onSelectionChange(secondaryDoc.id, sStart, sEnd)
                    },
                    onToggleFold = { line -> onToggleFold(secondaryDoc.id, line) },
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                )
            }
        }

        SplitViewMode.HORIZONTAL -> {
            Column(modifier = Modifier.fillMaxSize()) {
                EditorCanvas(
                    document = primaryDoc,
                    foldRegions = primaryFolds,
                    astSymbols = primarySymbols,
                    diagnostics = primaryDiags,
                    onOpenDiagnostics = onOpenDiagnostics,
                    onToggleBookmark = { ln -> onToggleBookmark(primaryDoc.id, ln) },
                    searchMatches = if (primaryIsFocusedDoc) uiState.activeDocSearchMatches else emptyList(),
                    activeSearchMatchIndex = if (primaryIsFocusedDoc) uiState.currentMatchIndex else -1,
                    fontSizeSp = uiState.effectiveFontSizeSp,
                    tabWidth = uiState.tabWidth,
                    softWrap = uiState.softWrap,
                    showInvisibles = uiState.showInvisibles,
                    showPageGuide80 = uiState.showPageGuide80,
                    showPageGuide120 = uiState.showPageGuide120,
                    enableCodeFolding = uiState.enableCodeFolding,
                    isFocusedPane = uiState.focusedPane == 0,
                    focusRequestNonce = if (uiState.focusedPane == 0) uiState.editorFocusRequestNonce else 0L,
                    scrollTargetLine = primaryScroll?.lineIndex,
                    scrollRequestId = primaryScroll?.requestId ?: 0L,
                    onFocusPane = { onFocusPane(0) },
                    onContentChange = { text, sStart, sEnd ->
                        onContentChange(primaryDoc.id, text, sStart, sEnd)
                    },
                    onSelectionChange = { sStart, sEnd ->
                        onSelectionChange(primaryDoc.id, sStart, sEnd)
                    },
                    onToggleFold = { line -> onToggleFold(primaryDoc.id, line) },
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth()
                )
                HorizontalDivider(thickness = 2.dp, color = MaterialTheme.colorScheme.outlineVariant)
                EditorCanvas(
                    document = secondaryDoc,
                    foldRegions = secondaryFolds,
                    astSymbols = secondarySymbols,
                    diagnostics = secondaryDiags,
                    onOpenDiagnostics = onOpenDiagnostics,
                    onToggleBookmark = { ln -> onToggleBookmark(secondaryDoc.id, ln) },
                    searchMatches = if (secondaryIsFocusedDoc) uiState.activeDocSearchMatches else emptyList(),
                    activeSearchMatchIndex = if (secondaryIsFocusedDoc) uiState.currentMatchIndex else -1,
                    fontSizeSp = uiState.effectiveFontSizeSp,
                    tabWidth = uiState.tabWidth,
                    softWrap = uiState.softWrap,
                    showInvisibles = uiState.showInvisibles,
                    showPageGuide80 = uiState.showPageGuide80,
                    showPageGuide120 = uiState.showPageGuide120,
                    enableCodeFolding = uiState.enableCodeFolding,
                    isFocusedPane = uiState.focusedPane == 1,
                    focusRequestNonce = if (uiState.focusedPane == 1) uiState.editorFocusRequestNonce else 0L,
                    scrollTargetLine = secondaryScroll?.lineIndex,
                    scrollRequestId = secondaryScroll?.requestId ?: 0L,
                    onFocusPane = { onFocusPane(1) },
                    onContentChange = { text, sStart, sEnd ->
                        onContentChange(secondaryDoc.id, text, sStart, sEnd)
                    },
                    onSelectionChange = { sStart, sEnd ->
                        onSelectionChange(secondaryDoc.id, sStart, sEnd)
                    },
                    onToggleFold = { line -> onToggleFold(secondaryDoc.id, line) },
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth()
                )
            }
        }
    }
}

@Composable
private fun NativeBottomStatusBar(
    uiState: GravityEditUiState,
    onSelectEncoding: (DocumentEncoding) -> Unit,
    onSelectLineEnding: (LineEnding) -> Unit,
    onSelectLanguage: (SyntaxLanguage) -> Unit,
    onOpenGoToLine: () -> Unit,
    onOpenDiagnostics: () -> Unit,
    onOpenCommandPalette: () -> Unit,
    onOpenUpdateModal: () -> Unit,
    onCompareBaseline: () -> Unit = {},
    onAdjustZoom: (Int) -> Unit,
    onResetZoom: () -> Unit,
    isCompactMobile: Boolean = false
) {
    val doc = uiState.focusedDocument
    val versionClean = cleanVersionLabel(uiState.installedVersionName)
    val updateAvailable = uiState.updateCheckStatus == AppUpdateCheckStatus.UPDATE_AVAILABLE
    val checkUpdatesLabel = stringResource(R.string.action_check_updates)

    var encodingMenuExpanded by remember { mutableStateOf(false) }
    var lineEndingMenuExpanded by remember { mutableStateOf(false) }
    var languageMenuExpanded by remember { mutableStateOf(false) }

    Surface(
        color = MaterialTheme.colorScheme.surfaceContainer,
        tonalElevation = 2.dp,
        modifier = Modifier
            .fillMaxWidth()
            .height(32.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 6.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // 0. PINNED BOTTOM-LEFT CORNER VERSION BUTTON
            TextButton(
                onClick = onOpenUpdateModal,
                contentPadding = PaddingValues(horizontal = 8.dp, vertical = 0.dp),
                modifier = Modifier
                    .height(26.dp)
                    .semantics { contentDescription = "$checkUpdatesLabel v$versionClean" }
            ) {
                Text(
                    text = if (updateAvailable) {
                        "v$versionClean • ⬆ ${uiState.latestReleaseInfo?.tagName ?: "Update"}"
                    } else {
                        "v$versionClean"
                    },
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = if (updateAvailable) {
                        MaterialTheme.colorScheme.primary
                    } else {
                        MaterialTheme.colorScheme.onSurfaceVariant
                    },
                    maxLines = 1
                )
            }

            if (doc != null) {
                val (lineNum, colNum) = doc.cursorLineAndColumn()
                val selStats = doc.selectionStats()

                VerticalDivider(
                    modifier = Modifier
                        .height(16.dp)
                        .padding(horizontal = 4.dp),
                    color = MaterialTheme.colorScheme.outlineVariant
                )

                val telemetryModifier = if (isCompactMobile) {
                    Modifier
                        .weight(1f)
                        .horizontalScroll(rememberScrollState())
                } else {
                    Modifier.weight(1f)
                }

                Row(
                    modifier = telemetryModifier,
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    StatusTextAction(
                        text = stringResource(R.string.status_cursor_pos, lineNum, colNum),
                        emphasized = true,
                        onClick = onOpenGoToLine
                    )

                    if (uiState.gitStatusSummary != null) {
                        StatusTextAction(
                            text = "⎇ ${uiState.gitStatusSummary.branchName}",
                            emphasized = false,
                            onClick = onCompareBaseline
                        )
                    } else if (uiState.activeGutterChanges.isNotEmpty()) {
                        StatusTextAction(
                            text = "± ${uiState.activeGutterChanges.size} ln",
                            emphasized = false,
                            onClick = onCompareBaseline
                        )
                    }

                    if (doc.language == SyntaxLanguage.POWERSHELL) {
                        val diagCount = uiState.diagnostics.size
                        StatusTextAction(
                            text = if (diagCount == 0) "✓ 0" else "⚠ $diagCount",
                            emphasized = diagCount > 0,
                            onClick = onOpenDiagnostics
                        )
                    }

                    StatusTextAction(
                        text = "Ctrl+P",
                        emphasized = false,
                        onClick = onOpenCommandPalette
                    )

                    if (doc.bookmarkedLines.isNotEmpty()) {
                        Text(
                            text = "🔖 ${doc.bookmarkedLines.count()}",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }

                    if (doc.isLargeFileMode) {
                        Text(
                            text = stringResource(R.string.badge_fast_viewport),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.tertiary
                        )
                    }

                    if (doc.isLiveTailing) {
                        Text(
                            text = stringResource(R.string.badge_live_tail),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }

                    Text(
                        text = if (selStats.hasSelection) {
                            stringResource(
                                R.string.status_selection_stats,
                                selStats.charCount,
                                selStats.wordCount,
                                selStats.lineCount
                            )
                        } else {
                            stringResource(R.string.status_doc_stats, doc.charCount, doc.lineCount)
                        },
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        maxLines = 1
                    )

                    if (!isCompactMobile) {
                        Spacer(modifier = Modifier.weight(1f))
                    }

                    // Encoding Dropdown
                    Box {
                        StatusTextAction(
                            text = doc.encoding.displayName,
                            emphasized = false,
                            onClick = { encodingMenuExpanded = true }
                        )
                        DropdownMenu(
                            expanded = encodingMenuExpanded,
                            onDismissRequest = { encodingMenuExpanded = false }
                        ) {
                            DocumentEncoding.entries.forEach { enc ->
                                DropdownMenuItem(
                                    text = { Text(enc.displayName) },
                                    trailingIcon = if (enc == doc.encoding) {
                                        { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp)) }
                                    } else null,
                                    onClick = {
                                        encodingMenuExpanded = false
                                        onSelectEncoding(enc)
                                    }
                                )
                            }
                        }
                    }

                    // Line Ending Dropdown
                    Box {
                        StatusTextAction(
                            text = doc.lineEnding.badge,
                            emphasized = false,
                            onClick = { lineEndingMenuExpanded = true }
                        )
                        DropdownMenu(
                            expanded = lineEndingMenuExpanded,
                            onDismissRequest = { lineEndingMenuExpanded = false }
                        ) {
                            LineEnding.entries.forEach { le ->
                                DropdownMenuItem(
                                    text = { Text(le.displayName) },
                                    trailingIcon = if (le == doc.lineEnding) {
                                        { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp)) }
                                    } else null,
                                    onClick = {
                                        lineEndingMenuExpanded = false
                                        onSelectLineEnding(le)
                                    }
                                )
                            }
                        }
                    }

                    // Syntax Language Dropdown
                    Box {
                        StatusTextAction(
                            text = doc.language.displayName,
                            emphasized = true,
                            onClick = { languageMenuExpanded = true }
                        )
                        DropdownMenu(
                            expanded = languageMenuExpanded,
                            onDismissRequest = { languageMenuExpanded = false }
                        ) {
                            SyntaxLanguage.entries.forEach { lang ->
                                DropdownMenuItem(
                                    text = { Text(lang.displayName) },
                                    trailingIcon = if (lang == doc.language) {
                                        { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp)) }
                                    } else null,
                                    onClick = {
                                        languageMenuExpanded = false
                                        onSelectLanguage(lang)
                                    }
                                )
                            }
                        }
                    }

                    // Native IconButtons + TextButton Zoom Control
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        IconButton(
                            onClick = { onAdjustZoom(-10) },
                            modifier = Modifier.size(24.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.ZoomOut,
                                contentDescription = stringResource(R.string.cd_zoom_out),
                                modifier = Modifier.size(15.dp)
                            )
                        }
                        StatusTextAction(
                            text = stringResource(R.string.status_zoom, uiState.zoomPercent),
                            emphasized = false,
                            onClick = onResetZoom
                        )
                        IconButton(
                            onClick = { onAdjustZoom(10) },
                            modifier = Modifier.size(24.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.ZoomIn,
                                contentDescription = stringResource(R.string.cd_zoom_in),
                                modifier = Modifier.size(15.dp)
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StatusTextAction(
    text: String,
    emphasized: Boolean,
    onClick: () -> Unit
) {
    TextButton(
        onClick = onClick,
        contentPadding = PaddingValues(horizontal = 6.dp, vertical = 0.dp),
        modifier = Modifier.height(26.dp)
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelSmall,
            fontWeight = if (emphasized) FontWeight.SemiBold else FontWeight.Medium,
            color = if (emphasized) {
                MaterialTheme.colorScheme.primary
            } else {
                MaterialTheme.colorScheme.onSurfaceVariant
            },
            maxLines = 1
        )
    }
}

@Composable
private fun ExternalModificationBanner(
    fileName: String,
    onReload: () -> Unit,
    onKeepEdits: () -> Unit
) {
    Surface(
        color = MaterialTheme.colorScheme.tertiaryContainer,
        modifier = Modifier.fillMaxWidth()
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Text(
                text = stringResource(R.string.external_conflict_banner, fileName),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onTertiaryContainer,
                modifier = Modifier.weight(1f)
            )
            FilledTonalButton(onClick = onReload) {
                Text(stringResource(R.string.action_reload), fontSize = 11.5.sp)
            }
            OutlinedButton(onClick = onKeepEdits) {
                Text(stringResource(R.string.action_keep_mine), fontSize = 11.5.sp)
            }
        }
    }
}

@Composable
private fun AndroidScriptRunnerDrawer(
    uiState: GravityEditUiState,
    viewModel: GravityEditViewModel
) {
    val result = uiState.lastExecutionResult
    val allLines = result?.lines.orEmpty()
    val filtered = if (uiState.runnerStreamFilter == null) {
        allLines
    } else {
        allLines.filter { it.stream == uiState.runnerStreamFilter }
    }

    Surface(
        color = MaterialTheme.colorScheme.surfaceContainerLow,
        tonalElevation = 2.dp,
        modifier = Modifier
            .fillMaxWidth()
            .height(180.dp)
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(MaterialTheme.colorScheme.surfaceContainer)
                    .padding(horizontal = 10.dp, vertical = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Terminal,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = if (result != null) {
                        "Worksheet Output • ${result.durationMs} ms • exit ${result.exitCode}"
                    } else {
                        "PowerShell & Worksheet Output"
                    },
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f)
                )

                AssistChip(
                    onClick = viewModel::runSelectionOrCurrentLine,
                    leadingIcon = { Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(14.dp)) },
                    label = { Text(stringResource(R.string.runner_run_line), fontSize = 11.sp) }
                )
                AssistChip(
                    onClick = viewModel::evaluateWorksheetInline,
                    leadingIcon = { Icon(Icons.Default.Terminal, contentDescription = null, modifier = Modifier.size(14.dp)) },
                    label = { Text(stringResource(R.string.runner_worksheet), fontSize = 11.sp) }
                )
                AssistChip(
                    onClick = viewModel::shareActiveScriptToExternalTerminal,
                    leadingIcon = { Icon(Icons.Default.Code, contentDescription = null, modifier = Modifier.size(14.dp)) },
                    label = { Text(stringResource(R.string.runner_share), fontSize = 11.sp) }
                )
                IconButton(
                    onClick = { viewModel.setRunnerDrawerVisible(false) },
                    modifier = Modifier.size(30.dp)
                ) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.cd_close_output), modifier = Modifier.size(16.dp))
                }
            }

            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)

            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 10.dp, vertical = 4.dp),
                verticalArrangement = Arrangement.spacedBy(3.dp)
            ) {
                if (filtered.isEmpty()) {
                    item {
                        Text(
                            text = stringResource(R.string.runner_empty_hint),
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 11.5.sp,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                } else {
                    items(filtered, key = { it.id }) { line ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .then(
                                    if (line.location != null) {
                                        Modifier.clickable { viewModel.jumpToExecutionOutputLine(line) }
                                    } else {
                                        Modifier
                                    }
                                ),
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = line.stream.badge,
                                fontFamily = JetBrainsMonoFontFamily,
                                fontSize = 10.sp,
                                fontWeight = FontWeight.Bold,
                                color = when (line.stream) {
                                    ScriptOutputStreamKind.STDERR -> MaterialTheme.colorScheme.error
                                    ScriptOutputStreamKind.WARNING -> MaterialTheme.colorScheme.tertiary
                                    else -> MaterialTheme.colorScheme.primary
                                }
                            )
                            Text(
                                text = line.text,
                                fontFamily = JetBrainsMonoFontFamily,
                                fontSize = 11.5.sp,
                                color = if (line.stream == ScriptOutputStreamKind.STDERR) {
                                    MaterialTheme.colorScheme.error
                                } else {
                                    MaterialTheme.colorScheme.onSurface
                                },
                                modifier = Modifier.weight(1f)
                            )
                            if (line.location != null) {
                                Text(
                                    text = "Ln ${line.location.lineNumber}:${line.location.columnNumber} ↗",
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 10.5.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = MaterialTheme.colorScheme.primary
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}
