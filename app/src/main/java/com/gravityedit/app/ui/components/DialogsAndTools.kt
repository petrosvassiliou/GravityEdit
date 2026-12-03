package com.gravityedit.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.automirrored.filled.CompareArrows
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ArrowDownward
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MenuAnchorType
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Slider
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.gravityedit.app.R
import com.gravityedit.app.domain.engine.AppReleaseInfo
import com.gravityedit.app.domain.engine.AppUpdateCheckStatus
import com.gravityedit.app.domain.engine.ClippingsManager
import com.gravityedit.app.domain.engine.DiagnosticSeverity
import com.gravityedit.app.domain.engine.PowerShellDiagnostic
import com.gravityedit.app.domain.engine.UpdateDistributionChannel
import com.gravityedit.app.domain.model.AstSymbol
import com.gravityedit.app.domain.model.CaseTransformMode
import com.gravityedit.app.domain.model.CharDiffSpan
import com.gravityedit.app.domain.model.Clipping
import com.gravityedit.app.domain.model.ColumnBlockSpec
import com.gravityedit.app.domain.model.ColumnEditAction
import com.gravityedit.app.domain.model.DiffChangeType
import com.gravityedit.app.domain.model.DiffResult
import com.gravityedit.app.domain.model.DiffRow
import com.gravityedit.app.domain.model.DocumentEncoding
import com.gravityedit.app.domain.model.DuplicateLineMode
import com.gravityedit.app.domain.model.EditorDocument
import com.gravityedit.app.domain.model.FormatTarget
import com.gravityedit.app.domain.model.LineEnding
import com.gravityedit.app.domain.model.LineNumberAction
import com.gravityedit.app.domain.model.MatchingLinesAction
import com.gravityedit.app.domain.model.MultiFileReplacePreviewItem
import com.gravityedit.app.domain.model.MultiFileSearchMatch
import com.gravityedit.app.domain.model.PatternPlaygroundEvaluation
import com.gravityedit.app.domain.model.PrefixSuffixAction
import com.gravityedit.app.domain.model.QuoteTransformMode
import com.gravityedit.app.domain.model.SavedTextFactoryPreset
import com.gravityedit.app.domain.model.SearchMatch
import com.gravityedit.app.domain.model.SearchOptions
import com.gravityedit.app.domain.model.SortDirection
import com.gravityedit.app.domain.model.SyntaxLanguage
import com.gravityedit.app.domain.model.TabConversionMode
import com.gravityedit.app.domain.model.TextFactoryScopeMode
import com.gravityedit.app.domain.model.TextFactoryStep
import com.gravityedit.app.domain.model.TextOperationType
import com.gravityedit.app.domain.model.WrapTransformMode
import com.gravityedit.app.domain.model.ZapGremlinsAction
import com.gravityedit.app.ui.theme.EditorSyntaxPalette
import com.gravityedit.app.ui.theme.GravityEditThemeDefaults
import com.gravityedit.app.ui.theme.GravityThemeMode
import com.gravityedit.app.ui.theme.JetBrainsMonoFontFamily
import kotlin.math.roundToInt

// =========================================================================
// REUSABLE NATIVE MATERIAL 3 EXPOSED DROPDOWN MENU FIELD
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun <T> NativeExposedDropdownField(
    label: String,
    selectedText: String,
    options: List<T>,
    optionLabel: (T) -> String,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier
) {
    var expanded by remember { mutableStateOf(false) }

    ExposedDropdownMenuBox(
        expanded = expanded,
        onExpandedChange = { expanded = it },
        modifier = modifier
    ) {
        OutlinedTextField(
            value = selectedText,
            onValueChange = {},
            readOnly = true,
            singleLine = true,
            label = { Text(label) },
            trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = expanded) },
            colors = ExposedDropdownMenuDefaults.outlinedTextFieldColors(),
            modifier = Modifier
                .fillMaxWidth()
                .menuAnchor(MenuAnchorType.PrimaryNotEditable)
        )
        ExposedDropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false }
        ) {
            options.forEach { item ->
                DropdownMenuItem(
                    text = { Text(optionLabel(item)) },
                    onClick = {
                        expanded = false
                        onSelect(item)
                    },
                    contentPadding = ExposedDropdownMenuDefaults.ItemContentPadding
                )
            }
        }
    }
}

// =========================================================================
// 1. PCRE FIND & REPLACE, MULTI-FILE SEARCH & REGEX PATTERN PLAYGROUND
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun FindReplaceModal(
    isCompactMobile: Boolean,
    initialTab: Int,
    searchOptions: SearchOptions,
    activeDocMatches: List<SearchMatch>,
    currentMatchIndex: Int,
    multiFileMatches: List<MultiFileSearchMatch>,
    isMultiFileSearching: Boolean,
    playgroundSampleText: String,
    playgroundEvaluation: PatternPlaygroundEvaluation,
    onUpdateOptions: (SearchOptions) -> Unit,
    onFindNext: () -> Unit,
    onFindPrev: () -> Unit,
    onReplaceCurrent: () -> Unit,
    onReplaceAll: () -> Unit,
    onExtractToNewFile: () -> Unit,
    onRunMultiFileSearch: () -> Unit,
    onRunMultiFileReplace: () -> Unit,
    onOpenMultiFileMatch: (uriString: String, lineNumber: Int) -> Unit,
    onJumpToMatchInActiveDoc: (SearchMatch) -> Unit,
    onUpdatePlaygroundSample: (String) -> Unit,
    onDismiss: () -> Unit,
    multiFileReplacePreviews: List<MultiFileReplacePreviewItem> = emptyList(),
    showMultiFileReplacePreview: Boolean = false,
    onPreviewMultiFileReplace: (() -> Unit)? = null,
    onToggleMultiFilePreviewSelection: ((String) -> Unit)? = null,
    onCommitPreviewedMultiFileReplace: (() -> Unit)? = null,
    onBookmarkMatchingLines: (() -> Unit)? = null,
    onCopyBookmarkedLines: (() -> Unit)? = null,
    onCutBookmarkedLines: (() -> Unit)? = null,
    onDeleteBookmarkedLines: (() -> Unit)? = null,
    onKeepOnlyBookmarkedLines: (() -> Unit)? = null,
    onInvertBookmarks: (() -> Unit)? = null,
    onClearBookmarks: (() -> Unit)? = null,
    openTabGroups: List<com.gravityedit.app.domain.model.OpenDocumentSearchGroup> = emptyList(),
    onRunOpenTabsSearch: (() -> Unit)? = null,
    onRunOpenTabsReplaceAll: (() -> Unit)? = null,
    onJumpToOpenTabMatch: ((docId: String, lineNumber: Int) -> Unit)? = null
) {
    val content: @Composable () -> Unit = {
        FindReplaceModalBody(
            initialTab = initialTab,
            searchOptions = searchOptions,
            activeDocMatches = activeDocMatches,
            currentMatchIndex = currentMatchIndex,
            multiFileMatches = multiFileMatches,
            isMultiFileSearching = isMultiFileSearching,
            playgroundSampleText = playgroundSampleText,
            playgroundEvaluation = playgroundEvaluation,
            onUpdateOptions = onUpdateOptions,
            onFindNext = onFindNext,
            onFindPrev = onFindPrev,
            onReplaceCurrent = onReplaceCurrent,
            onReplaceAll = onReplaceAll,
            onExtractToNewFile = onExtractToNewFile,
            onRunMultiFileSearch = onRunMultiFileSearch,
            onRunMultiFileReplace = onRunMultiFileReplace,
            onOpenMultiFileMatch = onOpenMultiFileMatch,
            onJumpToMatchInActiveDoc = onJumpToMatchInActiveDoc,
            onUpdatePlaygroundSample = onUpdatePlaygroundSample,
            onDismiss = onDismiss,
            multiFileReplacePreviews = multiFileReplacePreviews,
            showMultiFileReplacePreview = showMultiFileReplacePreview,
            onPreviewMultiFileReplace = onPreviewMultiFileReplace,
            onToggleMultiFilePreviewSelection = onToggleMultiFilePreviewSelection,
            onCommitPreviewedMultiFileReplace = onCommitPreviewedMultiFileReplace,
            onBookmarkMatchingLines = onBookmarkMatchingLines,
            onCopyBookmarkedLines = onCopyBookmarkedLines,
            onCutBookmarkedLines = onCutBookmarkedLines,
            onDeleteBookmarkedLines = onDeleteBookmarkedLines,
            onKeepOnlyBookmarkedLines = onKeepOnlyBookmarkedLines,
            onInvertBookmarks = onInvertBookmarks,
            onClearBookmarks = onClearBookmarks,
            openTabGroups = openTabGroups,
            onRunOpenTabsSearch = onRunOpenTabsSearch,
            onRunOpenTabsReplaceAll = onRunOpenTabsReplaceAll,
            onJumpToOpenTabMatch = onJumpToOpenTabMatch
        )
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            Box(modifier = Modifier.fillMaxHeight(0.90f)) {
                content()
            }
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth(0.84f)
                    .fillMaxHeight(0.85f)
            ) {
                content()
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun FindReplaceModalBody(
    initialTab: Int,
    searchOptions: SearchOptions,
    activeDocMatches: List<SearchMatch>,
    currentMatchIndex: Int,
    multiFileMatches: List<MultiFileSearchMatch>,
    isMultiFileSearching: Boolean,
    playgroundSampleText: String,
    playgroundEvaluation: PatternPlaygroundEvaluation,
    onUpdateOptions: (SearchOptions) -> Unit,
    onFindNext: () -> Unit,
    onFindPrev: () -> Unit,
    onReplaceCurrent: () -> Unit,
    onReplaceAll: () -> Unit,
    onExtractToNewFile: () -> Unit,
    onRunMultiFileSearch: () -> Unit,
    onRunMultiFileReplace: () -> Unit,
    onOpenMultiFileMatch: (uriString: String, lineNumber: Int) -> Unit,
    onJumpToMatchInActiveDoc: (SearchMatch) -> Unit,
    onUpdatePlaygroundSample: (String) -> Unit,
    onDismiss: () -> Unit,
    multiFileReplacePreviews: List<MultiFileReplacePreviewItem> = emptyList(),
    showMultiFileReplacePreview: Boolean = false,
    onPreviewMultiFileReplace: (() -> Unit)? = null,
    onToggleMultiFilePreviewSelection: ((String) -> Unit)? = null,
    onCommitPreviewedMultiFileReplace: (() -> Unit)? = null,
    onBookmarkMatchingLines: (() -> Unit)? = null,
    onCopyBookmarkedLines: (() -> Unit)? = null,
    onCutBookmarkedLines: (() -> Unit)? = null,
    onDeleteBookmarkedLines: (() -> Unit)? = null,
    onKeepOnlyBookmarkedLines: (() -> Unit)? = null,
    onInvertBookmarks: (() -> Unit)? = null,
    onClearBookmarks: (() -> Unit)? = null,
    openTabGroups: List<com.gravityedit.app.domain.model.OpenDocumentSearchGroup> = emptyList(),
    onRunOpenTabsSearch: (() -> Unit)? = null,
    onRunOpenTabsReplaceAll: (() -> Unit)? = null,
    onJumpToOpenTabMatch: ((docId: String, lineNumber: Int) -> Unit)? = null
) {
    var selectedTab by remember(initialTab) { mutableIntStateOf(initialTab.coerceIn(0, 3)) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(
                text = stringResource(R.string.find_title),
                style = MaterialTheme.typography.titleLarge
            )
            IconButton(onClick = onDismiss) {
                Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
            }
        }

        TabRow(selectedTabIndex = selectedTab) {
            Tab(
                selected = selectedTab == 0,
                onClick = { selectedTab = 0 },
                text = { Text(stringResource(R.string.tab_single_file)) }
            )
            Tab(
                selected = selectedTab == 1,
                onClick = { selectedTab = 1 },
                text = { Text(stringResource(R.string.tab_multi_file)) }
            )
            Tab(
                selected = selectedTab == 2,
                onClick = { selectedTab = 2 },
                text = { Text(stringResource(R.string.tab_pattern_playground)) }
            )
            Tab(
                selected = selectedTab == 3,
                onClick = {
                    selectedTab = 3
                    onRunOpenTabsSearch?.invoke()
                },
                text = { Text(stringResource(R.string.tab_open_tabs)) }
            )
        }

        Spacer(modifier = Modifier.height(12.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = searchOptions.query,
                onValueChange = { onUpdateOptions(searchOptions.copy(query = it)) },
                label = { Text(stringResource(R.string.find_label)) },
                singleLine = true,
                textStyle = MaterialTheme.typography.labelMedium.copy(fontSize = 13.sp),
                modifier = Modifier.weight(1f)
            )
            OutlinedTextField(
                value = searchOptions.replacement,
                onValueChange = { onUpdateOptions(searchOptions.copy(replacement = it)) },
                label = { Text(stringResource(R.string.replace_label)) },
                singleLine = true,
                textStyle = MaterialTheme.typography.labelMedium.copy(fontSize = 13.sp),
                modifier = Modifier.weight(1f)
            )
        }

        Spacer(modifier = Modifier.height(8.dp))

        // Native Material 3 FilterChips (standard 8.dp shape + leading checkmark)
        FlowRow(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            val checkIcon: @Composable () -> Unit = {
                Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp))
            }
            FilterChip(
                selected = searchOptions.grepRegex,
                onClick = { onUpdateOptions(searchOptions.copy(grepRegex = !searchOptions.grepRegex)) },
                leadingIcon = if (searchOptions.grepRegex) checkIcon else null,
                label = { Text(stringResource(R.string.opt_grep_regex)) }
            )
            FilterChip(
                selected = searchOptions.caseSensitive,
                onClick = { onUpdateOptions(searchOptions.copy(caseSensitive = !searchOptions.caseSensitive)) },
                leadingIcon = if (searchOptions.caseSensitive) checkIcon else null,
                label = { Text(stringResource(R.string.opt_case_sensitive)) }
            )
            FilterChip(
                selected = searchOptions.matchEntireWords,
                onClick = { onUpdateOptions(searchOptions.copy(matchEntireWords = !searchOptions.matchEntireWords)) },
                leadingIcon = if (searchOptions.matchEntireWords) checkIcon else null,
                label = { Text(stringResource(R.string.opt_match_words)) }
            )
            FilterChip(
                selected = searchOptions.wrapAround,
                onClick = { onUpdateOptions(searchOptions.copy(wrapAround = !searchOptions.wrapAround)) },
                leadingIcon = if (searchOptions.wrapAround) checkIcon else null,
                label = { Text(stringResource(R.string.opt_wrap_around)) }
            )
            FilterChip(
                selected = searchOptions.searchInSelectionOnly,
                onClick = { onUpdateOptions(searchOptions.copy(searchInSelectionOnly = !searchOptions.searchInSelectionOnly)) },
                leadingIcon = if (searchOptions.searchInSelectionOnly) checkIcon else null,
                label = { Text(stringResource(R.string.opt_selection_only)) }
            )
            if (searchOptions.grepRegex) {
                FilterChip(
                    selected = searchOptions.multiLine,
                    onClick = { onUpdateOptions(searchOptions.copy(multiLine = !searchOptions.multiLine)) },
                    leadingIcon = if (searchOptions.multiLine) checkIcon else null,
                    label = { Text(stringResource(R.string.opt_multiline)) }
                )
                FilterChip(
                    selected = searchOptions.dotMatchesAll,
                    onClick = { onUpdateOptions(searchOptions.copy(dotMatchesAll = !searchOptions.dotMatchesAll)) },
                    leadingIcon = if (searchOptions.dotMatchesAll) checkIcon else null,
                    label = { Text(stringResource(R.string.opt_dot_matches_all)) }
                )
            }
        }

        Spacer(modifier = Modifier.height(10.dp))

        when (selectedTab) {
            0 -> {
                var bookmarkActionsMenuOpen by remember { mutableStateOf(false) }
                FlowRow(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    OutlinedButton(onClick = onFindPrev) {
                        Text(stringResource(R.string.btn_find_prev))
                    }
                    Button(onClick = onFindNext) {
                        Text(stringResource(R.string.btn_find_next))
                    }
                    OutlinedButton(onClick = onReplaceCurrent) {
                        Text(stringResource(R.string.btn_replace))
                    }
                    Button(onClick = onReplaceAll) {
                        Text(stringResource(R.string.btn_replace_all))
                    }
                    if (onBookmarkMatchingLines != null) {
                        OutlinedButton(onClick = onBookmarkMatchingLines) {
                            Text(stringResource(R.string.action_bookmark_matching))
                        }
                    }
                    if (onCopyBookmarkedLines != null) {
                        Box {
                            OutlinedButton(onClick = { bookmarkActionsMenuOpen = true }) {
                                Text("${stringResource(R.string.action_bookmarks_menu)} ▾")
                            }
                            DropdownMenu(
                                expanded = bookmarkActionsMenuOpen,
                                onDismissRequest = { bookmarkActionsMenuOpen = false }
                            ) {
                                DropdownMenuItem(
                                    text = { Text(stringResource(R.string.action_copy_bookmarked)) },
                                    onClick = { bookmarkActionsMenuOpen = false; onCopyBookmarkedLines() }
                                )
                                if (onCutBookmarkedLines != null) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_cut_bookmarked)) },
                                        onClick = { bookmarkActionsMenuOpen = false; onCutBookmarkedLines() }
                                    )
                                }
                                if (onDeleteBookmarkedLines != null) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_delete_bookmarked)) },
                                        onClick = { bookmarkActionsMenuOpen = false; onDeleteBookmarkedLines() }
                                    )
                                }
                                if (onKeepOnlyBookmarkedLines != null) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_keep_only_bookmarked)) },
                                        onClick = { bookmarkActionsMenuOpen = false; onKeepOnlyBookmarkedLines() }
                                    )
                                }
                                HorizontalDivider()
                                if (onInvertBookmarks != null) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_invert_bookmarks)) },
                                        onClick = { bookmarkActionsMenuOpen = false; onInvertBookmarks() }
                                    )
                                }
                                if (onClearBookmarks != null) {
                                    DropdownMenuItem(
                                        text = { Text(stringResource(R.string.action_clear_bookmarks)) },
                                        onClick = { bookmarkActionsMenuOpen = false; onClearBookmarks() }
                                    )
                                }
                            }
                        }
                    }
                    OutlinedButton(onClick = onExtractToNewFile) {
                        Text(stringResource(R.string.btn_extract_matches))
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = if (activeDocMatches.isEmpty()) {
                        stringResource(R.string.no_matches_found)
                    } else {
                        stringResource(R.string.matches_count, activeDocMatches.size)
                    },
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.primary
                )
                Spacer(modifier = Modifier.height(6.dp))

                LazyColumn(
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    itemsIndexed(activeDocMatches) { idx, match ->
                        val isSelected = idx == currentMatchIndex
                        Card(
                            colors = CardDefaults.cardColors(
                                containerColor = if (isSelected) {
                                    MaterialTheme.colorScheme.primaryContainer
                                } else {
                                    MaterialTheme.colorScheme.surfaceContainerLow
                                }
                            ),
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(CardDefaults.shape)
                                .clickable { onJumpToMatchInActiveDoc(match) }
                        ) {
                            Column(modifier = Modifier.padding(10.dp)) {
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.SpaceBetween
                                ) {
                                    Text(
                                        text = stringResource(R.string.status_cursor_pos, match.lineNumber, match.columnNumber),
                                        style = MaterialTheme.typography.labelMedium,
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                    Text(
                                        text = "\"${match.matchedText}\"",
                                        style = MaterialTheme.typography.labelMedium,
                                        fontWeight = FontWeight.Bold
                                    )
                                }
                                Text(
                                    text = match.linePreview,
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 12.sp,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                                if (match.captureGroups.isNotEmpty()) {
                                    Text(
                                        text = match.captureGroups.joinToString(" | ") { g ->
                                            val label = g.groupName?.let { "\${$it}" } ?: "\$${g.groupIndex}"
                                            "$label = '${g.value}'"
                                        },
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.tertiary
                                    )
                                }
                            }
                        }
                    }
                }
            }

            1 -> {
                FlowRow(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    OutlinedTextField(
                        value = searchOptions.fileFilter,
                        onValueChange = { onUpdateOptions(searchOptions.copy(fileFilter = it)) },
                        label = { Text(stringResource(R.string.file_filter_label)) },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                    Button(onClick = onRunMultiFileSearch) {
                        Text(stringResource(R.string.btn_find_next))
                    }
                    if (onPreviewMultiFileReplace != null) {
                        OutlinedButton(onClick = onPreviewMultiFileReplace) {
                            Text(stringResource(R.string.btn_preview_replace))
                        }
                    }
                    if (showMultiFileReplacePreview && onCommitPreviewedMultiFileReplace != null) {
                        Button(
                            onClick = onCommitPreviewedMultiFileReplace,
                            enabled = multiFileReplacePreviews.any { it.isSelected }
                        ) {
                            Text(stringResource(R.string.btn_apply_selected, multiFileReplacePreviews.count { it.isSelected }))
                        }
                    } else {
                        OutlinedButton(onClick = onRunMultiFileReplace) {
                            Text(stringResource(R.string.btn_replace_all))
                        }
                    }
                }

                if (isMultiFileSearching) {
                    Spacer(modifier = Modifier.height(8.dp))
                    LinearProgressIndicator(modifier = Modifier.fillMaxWidth())
                }

                Spacer(modifier = Modifier.height(8.dp))

                if (showMultiFileReplacePreview) {
                    Text(
                        text = stringResource(
                            R.string.dry_run_preview_summary,
                            multiFileReplacePreviews.sumOf { it.replacementCount },
                            multiFileReplacePreviews.size
                        ),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        items(multiFileReplacePreviews, key = { it.uriString }) { preview ->
                            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(10.dp)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Checkbox(
                                            checked = preview.isSelected,
                                            onCheckedChange = { onToggleMultiFilePreviewSelection?.invoke(preview.uriString) }
                                        )
                                        Text(
                                            text = "${preview.relativePath} (${preview.replacementCount} replacements)",
                                            style = MaterialTheme.typography.titleSmall,
                                            color = MaterialTheme.colorScheme.primary
                                        )
                                    }
                                    preview.lineChanges.take(8).forEach { chg ->
                                        Text(
                                            text = "Ln ${chg.lineNumber} - ${chg.beforeLine}",
                                            fontFamily = JetBrainsMonoFontFamily,
                                            fontSize = 11.sp,
                                            color = MaterialTheme.colorScheme.error,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis
                                        )
                                        Text(
                                            text = "Ln ${chg.lineNumber} + ${chg.afterLine}",
                                            fontFamily = JetBrainsMonoFontFamily,
                                            fontSize = 11.sp,
                                            color = MaterialTheme.colorScheme.tertiary,
                                            maxLines = 1,
                                            overflow = TextOverflow.Ellipsis
                                        )
                                    }
                                }
                            }
                        }
                    }
                } else {
                    val totalMultiCount = multiFileMatches.sumOf { it.totalMatches }
                    Text(
                        text = stringResource(R.string.matches_count, totalMultiCount),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary
                    )
                    Spacer(modifier = Modifier.height(6.dp))

                    LazyColumn(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        items(multiFileMatches, key = { it.uriString }) { fileMatch ->
                            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(10.dp)) {
                                    Text(
                                        text = "${fileMatch.relativePath} (${fileMatch.totalMatches})",
                                        style = MaterialTheme.typography.titleSmall,
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                    Spacer(modifier = Modifier.height(4.dp))
                                    fileMatch.matches.take(15).forEach { m ->
                                        Row(
                                            modifier = Modifier
                                                .fillMaxWidth()
                                                .clip(MaterialTheme.shapes.small)
                                                .clickable { onOpenMultiFileMatch(fileMatch.uriString, m.lineNumber) }
                                                .padding(horizontal = 4.dp, vertical = 3.dp),
                                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                                        ) {
                                            Text(
                                                text = "Ln ${m.lineNumber}:",
                                                fontFamily = JetBrainsMonoFontFamily,
                                                fontSize = 11.5.sp,
                                                color = MaterialTheme.colorScheme.secondary
                                            )
                                            Text(
                                                text = m.linePreview,
                                                fontFamily = JetBrainsMonoFontFamily,
                                                fontSize = 11.5.sp,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            2 -> {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f)
                        .verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    if (!playgroundEvaluation.isValidRegex) {
                        Surface(
                            color = MaterialTheme.colorScheme.errorContainer,
                            shape = MaterialTheme.shapes.small,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Text(
                                text = playgroundEvaluation.errorMessage ?: "Invalid Regex",
                                color = MaterialTheme.colorScheme.onErrorContainer,
                                style = MaterialTheme.typography.bodySmall,
                                modifier = Modifier.padding(10.dp)
                            )
                        }
                    } else {
                        Text(
                            text = "${stringResource(R.string.matches_count, playgroundEvaluation.matches.size)} • ${playgroundEvaluation.executionTimeMicros} µs",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }

                    OutlinedTextField(
                        value = playgroundSampleText,
                        onValueChange = onUpdatePlaygroundSample,
                        label = { Text(stringResource(R.string.playground_sample_label)) },
                        textStyle = MaterialTheme.typography.labelMedium.copy(fontSize = 12.5.sp),
                        minLines = 4,
                        maxLines = 7,
                        modifier = Modifier.fillMaxWidth()
                    )

                    Text(
                        text = "${stringResource(R.string.replace_label)} Preview:",
                        style = MaterialTheme.typography.titleSmall
                    )
                    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                        Text(
                            text = playgroundEvaluation.replacementPreview,
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 12.sp,
                            modifier = Modifier.padding(10.dp)
                        )
                    }

                    playgroundEvaluation.matches.forEachIndexed { idx, match ->
                        OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.padding(8.dp)) {
                                Text(
                                    text = "Match #${idx + 1} [${match.range.first}..${match.range.last}]: \"${match.matchedText}\"",
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.SemiBold
                                )
                                if (match.captureGroups.isNotEmpty()) {
                                    match.captureGroups.forEach { cg ->
                                        val gName = cg.groupName?.let { " (?<$it>)" } ?: ""
                                        Text(
                                            text = "  Group \$${cg.groupIndex}$gName -> \"${cg.value}\"",
                                            fontFamily = JetBrainsMonoFontFamily,
                                            fontSize = 11.5.sp,
                                            color = MaterialTheme.colorScheme.primary
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }

            3 -> {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    FlowRow(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Button(onClick = { onRunOpenTabsSearch?.invoke() }) {
                            Text(stringResource(R.string.action_search_open_tabs))
                        }
                        OutlinedButton(onClick = { onRunOpenTabsReplaceAll?.invoke() }) {
                            Text(stringResource(R.string.action_replace_open_tabs))
                        }
                    }
                    val totalMatches = openTabGroups.sumOf { it.totalMatches }
                    Text(
                        text = stringResource(R.string.matches_open_tabs_summary, totalMatches, openTabGroups.size),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        items(openTabGroups, key = { it.documentId }) { group ->
                            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                                Column(modifier = Modifier.padding(10.dp)) {
                                    Text(
                                        text = "${group.documentTitle} (${group.totalMatches})${if (group.isReadOnly) " • 🔒" else ""}",
                                        style = MaterialTheme.typography.titleSmall
                                    )
                                    group.matches.take(30).forEach { m ->
                                        Row(
                                            modifier = Modifier
                                                .fillMaxWidth()
                                                .clickable {
                                                    onJumpToOpenTabMatch?.invoke(group.documentId, m.lineNumber)
                                                }
                                                .padding(vertical = 3.dp),
                                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                                        ) {
                                            Text(
                                                text = "Ln ${m.lineNumber}:",
                                                fontFamily = JetBrainsMonoFontFamily,
                                                fontSize = 11.5.sp,
                                                color = MaterialTheme.colorScheme.secondary
                                            )
                                            Text(
                                                text = m.linePreview,
                                                fontFamily = JetBrainsMonoFontFamily,
                                                fontSize = 11.5.sp,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// =========================================================================
// 2. TEXT FACTORY VISUAL PIPELINE BUILDER (ALL 14 BBEDIT OPERATIONS)
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TextFactoryModal(
    isCompactMobile: Boolean,
    steps: List<TextFactoryStep>,
    onAddStep: (TextOperationType) -> Unit,
    onUpdateStep: (TextFactoryStep) -> Unit,
    onRemoveStep: (String) -> Unit,
    onMoveStepUp: (String) -> Unit,
    onMoveStepDown: (String) -> Unit,
    onRunPipeline: () -> Unit,
    onDismiss: () -> Unit,
    scope: TextFactoryScopeMode = TextFactoryScopeMode.ACTIVE_DOCUMENT,
    presets: List<SavedTextFactoryPreset> = SavedTextFactoryPreset.BUILT_IN_PRESETS,
    onSelectScope: ((TextFactoryScopeMode) -> Unit)? = null,
    onLoadPreset: ((SavedTextFactoryPreset) -> Unit)? = null,
    onSavePreset: ((String) -> Unit)? = null
) {
    val content: @Composable () -> Unit = {
        TextFactoryModalBody(
            steps = steps,
            onAddStep = onAddStep,
            onUpdateStep = onUpdateStep,
            onRemoveStep = onRemoveStep,
            onMoveStepUp = onMoveStepUp,
            onMoveStepDown = onMoveStepDown,
            onRunPipeline = onRunPipeline,
            onDismiss = onDismiss,
            scope = scope,
            presets = presets,
            onSelectScope = onSelectScope,
            onLoadPreset = onLoadPreset,
            onSavePreset = onSavePreset
        )
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            Box(modifier = Modifier.fillMaxHeight(0.90f)) {
                content()
            }
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth(0.82f)
                    .fillMaxHeight(0.86f)
            ) {
                content()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
private fun TextFactoryModalBody(
    steps: List<TextFactoryStep>,
    onAddStep: (TextOperationType) -> Unit,
    onUpdateStep: (TextFactoryStep) -> Unit,
    onRemoveStep: (String) -> Unit,
    onMoveStepUp: (String) -> Unit,
    onMoveStepDown: (String) -> Unit,
    onRunPipeline: () -> Unit,
    onDismiss: () -> Unit,
    scope: TextFactoryScopeMode = TextFactoryScopeMode.ACTIVE_DOCUMENT,
    presets: List<SavedTextFactoryPreset> = SavedTextFactoryPreset.BUILT_IN_PRESETS,
    onSelectScope: ((TextFactoryScopeMode) -> Unit)? = null,
    onLoadPreset: ((SavedTextFactoryPreset) -> Unit)? = null,
    onSavePreset: ((String) -> Unit)? = null
) {
    var addMenuExpanded by remember { mutableStateOf(false) }
    var presetsMenuExpanded by remember { mutableStateOf(false) }
    var showSavePresetRow by remember { mutableStateOf(false) }
    var presetNameDraft by remember { mutableStateOf("") }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(
                text = stringResource(R.string.text_factory_title),
                style = MaterialTheme.typography.titleLarge
            )
            IconButton(onClick = onDismiss) {
                Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        // Native Material 3 SingleChoiceSegmentedButtonRow for Scope + Presets DropdownMenu
        FlowRow(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            val scopes = TextFactoryScopeMode.entries
            SingleChoiceSegmentedButtonRow {
                scopes.forEachIndexed { idx, mode ->
                    SegmentedButton(
                        selected = scope == mode,
                        onClick = { onSelectScope?.invoke(mode) },
                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = scopes.size)
                    ) {
                        Text(mode.label, fontSize = 11.5.sp, maxLines = 1)
                    }
                }
            }

            Box {
                OutlinedButton(onClick = { presetsMenuExpanded = true }) {
                    Text(stringResource(R.string.tf_presets_count, presets.size))
                }
                DropdownMenu(
                    expanded = presetsMenuExpanded,
                    onDismissRequest = { presetsMenuExpanded = false }
                ) {
                    presets.forEach { preset ->
                        DropdownMenuItem(
                            text = { Text("${preset.name} (${preset.steps.size})") },
                            onClick = {
                                presetsMenuExpanded = false
                                onLoadPreset?.invoke(preset)
                            }
                        )
                    }
                    HorizontalDivider()
                    DropdownMenuItem(
                        text = { Text(stringResource(R.string.tf_save_preset_menu), fontWeight = FontWeight.SemiBold) },
                        onClick = {
                            presetsMenuExpanded = false
                            showSavePresetRow = true
                        }
                    )
                }
            }
        }

        if (showSavePresetRow) {
            Spacer(modifier = Modifier.height(8.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                OutlinedTextField(
                    value = presetNameDraft,
                    onValueChange = { presetNameDraft = it },
                    label = { Text(stringResource(R.string.tf_preset_name)) },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
                Button(
                    onClick = {
                        onSavePreset?.invoke(presetNameDraft)
                        presetNameDraft = ""
                        showSavePresetRow = false
                    },
                    enabled = presetNameDraft.isNotBlank()
                ) {
                    Text(stringResource(R.string.action_save))
                }
                TextButton(onClick = { showSavePresetRow = false }) {
                    Text(stringResource(R.string.action_cancel))
                }
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box {
                OutlinedButton(onClick = { addMenuExpanded = true }) {
                    Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(18.dp))
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(stringResource(R.string.text_factory_add_step))
                }
                DropdownMenu(
                    expanded = addMenuExpanded,
                    onDismissRequest = { addMenuExpanded = false }
                ) {
                    TextOperationType.entries.forEach { opType ->
                        DropdownMenuItem(
                            text = {
                                Column {
                                    Text(
                                        text = stringResource(opType.titleRes),
                                        fontWeight = FontWeight.SemiBold
                                    )
                                    Text(
                                        text = opType.defaultSummary,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            },
                            onClick = {
                                addMenuExpanded = false
                                onAddStep(opType)
                            }
                        )
                    }
                }
            }

            Button(
                onClick = onRunPipeline,
                enabled = steps.any { it.enabled }
            ) {
                Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(18.dp))
                Spacer(modifier = Modifier.width(6.dp))
                Text(stringResource(R.string.text_factory_run_pipeline))
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        if (steps.isEmpty()) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = stringResource(R.string.text_factory_empty),
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        } else {
            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                itemsIndexed(steps, key = { _, step -> step.id }) { index, step ->
                    TextFactoryStepCard(
                        index = index,
                        totalSteps = steps.size,
                        step = step,
                        onUpdateStep = onUpdateStep,
                        onRemoveStep = { onRemoveStep(step.id) },
                        onMoveUp = { onMoveStepUp(step.id) },
                        onMoveDown = { onMoveStepDown(step.id) }
                    )
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
private fun TextFactoryStepCard(
    index: Int,
    totalSteps: Int,
    step: TextFactoryStep,
    onUpdateStep: (TextFactoryStep) -> Unit,
    onRemoveStep: () -> Unit,
    onMoveUp: () -> Unit,
    onMoveDown: () -> Unit
) {
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(modifier = Modifier.padding(12.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Checkbox(
                    checked = step.enabled,
                    onCheckedChange = { onUpdateStep(step.copy(enabled = it)) }
                )
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "${index + 1}. ${stringResource(step.operationType.titleRes)}",
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text(
                        text = step.configurationSummary(),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
                IconButton(onClick = onMoveUp, enabled = index > 0) {
                    Icon(Icons.Default.ArrowUpward, contentDescription = stringResource(R.string.move_step_up))
                }
                IconButton(onClick = onMoveDown, enabled = index < totalSteps - 1) {
                    Icon(Icons.Default.ArrowDownward, contentDescription = stringResource(R.string.move_step_down))
                }
                IconButton(onClick = onRemoveStep) {
                    Icon(Icons.Default.Delete, contentDescription = stringResource(R.string.action_delete))
                }
            }

            Spacer(modifier = Modifier.height(8.dp))

            when (step.operationType) {
                TextOperationType.ZAP_GREMLINS -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        NativeExposedDropdownField(
                            label = stringResource(step.operationType.titleRes),
                            selectedText = step.zapAction.label,
                            options = ZapGremlinsAction.entries,
                            optionLabel = { it.label },
                            onSelect = { onUpdateStep(step.copy(zapAction = it)) }
                        )
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(
                                selected = step.zapControlChars,
                                onClick = { onUpdateStep(step.copy(zapControlChars = !step.zapControlChars)) },
                                label = { Text(stringResource(R.string.tf_control_chars)) }
                            )
                            FilterChip(
                                selected = step.zapNullBytes,
                                onClick = { onUpdateStep(step.copy(zapNullBytes = !step.zapNullBytes)) },
                                label = { Text(stringResource(R.string.tf_null_bytes)) }
                            )
                            FilterChip(
                                selected = step.zapNonAscii,
                                onClick = { onUpdateStep(step.copy(zapNonAscii = !step.zapNonAscii)) },
                                label = { Text(stringResource(R.string.tf_non_ascii)) }
                            )
                        }
                        if (step.zapAction == ZapGremlinsAction.REPLACE_WITH_CHAR) {
                            OutlinedTextField(
                                value = step.zapReplacementChar,
                                onValueChange = { onUpdateStep(step.copy(zapReplacementChar = it.take(4))) },
                                label = { Text(stringResource(R.string.tf_replacement_char)) },
                                singleLine = true,
                                modifier = Modifier.width(220.dp)
                            )
                        }
                    }
                }

                TextOperationType.PROCESS_DUPLICATE_LINES -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        NativeExposedDropdownField(
                            label = stringResource(step.operationType.titleRes),
                            selectedText = step.duplicateMode.label,
                            options = DuplicateLineMode.entries,
                            optionLabel = { it.label },
                            onSelect = { onUpdateStep(step.copy(duplicateMode = it)) }
                        )
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(
                                selected = step.duplicateCaseSensitive,
                                onClick = { onUpdateStep(step.copy(duplicateCaseSensitive = !step.duplicateCaseSensitive)) },
                                label = { Text(stringResource(R.string.opt_case_sensitive)) }
                            )
                            FilterChip(
                                selected = step.duplicateIgnoreLeadingWhitespace,
                                onClick = {
                                    onUpdateStep(step.copy(duplicateIgnoreLeadingWhitespace = !step.duplicateIgnoreLeadingWhitespace))
                                },
                                label = { Text(stringResource(R.string.tf_ignore_leading_ws)) }
                            )
                        }
                    }
                }

                TextOperationType.SORT_LINES -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        NativeExposedDropdownField(
                            label = stringResource(step.operationType.titleRes),
                            selectedText = step.sortDirection.label,
                            options = SortDirection.entries,
                            optionLabel = { it.label },
                            onSelect = { onUpdateStep(step.copy(sortDirection = it)) }
                        )
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(
                                selected = step.sortCaseSensitive,
                                onClick = { onUpdateStep(step.copy(sortCaseSensitive = !step.sortCaseSensitive)) },
                                label = { Text(stringResource(R.string.opt_case_sensitive)) }
                            )
                            FilterChip(
                                selected = step.sortNumeric,
                                onClick = { onUpdateStep(step.copy(sortNumeric = !step.sortNumeric)) },
                                label = { Text(stringResource(R.string.tf_numeric_sort)) }
                            )
                        }
                        OutlinedTextField(
                            value = step.sortRegexPattern,
                            onValueChange = { onUpdateStep(step.copy(sortRegexPattern = it)) },
                            label = { Text(stringResource(R.string.tf_sort_key_regex)) },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth()
                        )
                    }
                }

                TextOperationType.PREFIX_SUFFIX_LINES -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        val actions = PrefixSuffixAction.entries
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            SingleChoiceSegmentedButtonRow {
                                actions.forEachIndexed { idx, act ->
                                    SegmentedButton(
                                        selected = step.prefixSuffixAction == act,
                                        onClick = { onUpdateStep(step.copy(prefixSuffixAction = act)) },
                                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = actions.size)
                                    ) {
                                        Text(act.label, fontSize = 11.5.sp)
                                    }
                                }
                            }
                            FilterChip(
                                selected = step.skipBlankLines,
                                onClick = { onUpdateStep(step.copy(skipBlankLines = !step.skipBlankLines)) },
                                label = { Text(stringResource(R.string.tf_skip_blank_lines)) }
                            )
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            OutlinedTextField(
                                value = step.linePrefix,
                                onValueChange = { onUpdateStep(step.copy(linePrefix = it)) },
                                label = { Text(stringResource(R.string.tf_prefix_label)) },
                                singleLine = true,
                                modifier = Modifier.weight(1f)
                            )
                            OutlinedTextField(
                                value = step.lineSuffix,
                                onValueChange = { onUpdateStep(step.copy(lineSuffix = it)) },
                                label = { Text(stringResource(R.string.tf_suffix_label)) },
                                singleLine = true,
                                modifier = Modifier.weight(1f)
                            )
                        }
                    }
                }

                TextOperationType.CHANGE_CASE -> {
                    NativeExposedDropdownField(
                        label = stringResource(step.operationType.titleRes),
                        selectedText = step.caseMode.label,
                        options = CaseTransformMode.entries,
                        optionLabel = { it.label },
                        onSelect = { onUpdateStep(step.copy(caseMode = it)) }
                    )
                }

                TextOperationType.STRIP_TRAILING_WHITESPACE -> {
                    FilterChip(
                        selected = step.stripWhitespacePreserveBlankLines,
                        onClick = {
                            onUpdateStep(step.copy(stripWhitespacePreserveBlankLines = !step.stripWhitespacePreserveBlankLines))
                        },
                        label = { Text(stringResource(R.string.tf_preserve_blank_lines)) }
                    )
                }

                TextOperationType.ENTAB_DETAB -> {
                    FlowRow(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        val modes = TabConversionMode.entries
                        SingleChoiceSegmentedButtonRow {
                            modes.forEachIndexed { idx, mode ->
                                SegmentedButton(
                                    selected = step.tabConversionMode == mode,
                                    onClick = { onUpdateStep(step.copy(tabConversionMode = mode)) },
                                    shape = SegmentedButtonDefaults.itemShape(index = idx, count = modes.size)
                                ) {
                                    Text(mode.label, fontSize = 11.5.sp)
                                }
                            }
                        }
                        val widths = listOf(2, 4, 8)
                        SingleChoiceSegmentedButtonRow {
                            widths.forEachIndexed { idx, w ->
                                SegmentedButton(
                                    selected = step.tabWidth == w,
                                    onClick = { onUpdateStep(step.copy(tabWidth = w)) },
                                    shape = SegmentedButtonDefaults.itemShape(index = idx, count = widths.size)
                                ) {
                                    Text("$w")
                                }
                            }
                        }
                    }
                }

                TextOperationType.HARD_WRAP_UNWRAP -> {
                    FlowRow(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        val modes = WrapTransformMode.entries
                        SingleChoiceSegmentedButtonRow {
                            modes.forEachIndexed { idx, mode ->
                                SegmentedButton(
                                    selected = step.wrapMode == mode,
                                    onClick = { onUpdateStep(step.copy(wrapMode = mode)) },
                                    shape = SegmentedButtonDefaults.itemShape(index = idx, count = modes.size)
                                ) {
                                    Text(mode.label, fontSize = 11.5.sp)
                                }
                            }
                        }
                        if (step.wrapMode == WrapTransformMode.HARD_WRAP) {
                            val cols = listOf(72, 80, 100, 120)
                            SingleChoiceSegmentedButtonRow {
                                cols.forEachIndexed { idx, col ->
                                    SegmentedButton(
                                        selected = step.wrapColumnWidth == col,
                                        onClick = { onUpdateStep(step.copy(wrapColumnWidth = col)) },
                                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = cols.size)
                                    ) {
                                        Text("$col")
                                    }
                                }
                            }
                        } else {
                            FilterChip(
                                selected = step.wrapPreserveParagraphs,
                                onClick = { onUpdateStep(step.copy(wrapPreserveParagraphs = !step.wrapPreserveParagraphs)) },
                                label = { Text(stringResource(R.string.tf_preserve_paragraphs)) }
                            )
                        }
                    }
                }

                TextOperationType.ADD_REMOVE_LINE_NUMBERS -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        val actions = LineNumberAction.entries
                        SingleChoiceSegmentedButtonRow {
                            actions.forEachIndexed { idx, act ->
                                SegmentedButton(
                                    selected = step.lineNumberAction == act,
                                    onClick = { onUpdateStep(step.copy(lineNumberAction = act)) },
                                    shape = SegmentedButtonDefaults.itemShape(index = idx, count = actions.size)
                                ) {
                                    Text(act.label, fontSize = 11.5.sp)
                                }
                            }
                        }
                        if (step.lineNumberAction == LineNumberAction.ADD_NUMBERS) {
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                OutlinedTextField(
                                    value = step.lineNumberStart.toString(),
                                    onValueChange = { v ->
                                        val parsed = v.filter { it.isDigit() }.toIntOrNull() ?: 1
                                        onUpdateStep(step.copy(lineNumberStart = parsed.coerceAtLeast(0)))
                                    },
                                    label = { Text(stringResource(R.string.tf_start_number)) },
                                    singleLine = true,
                                    modifier = Modifier.weight(1f)
                                )
                                OutlinedTextField(
                                    value = step.lineNumberIncrement.toString(),
                                    onValueChange = { v ->
                                        val parsed = v.filter { it.isDigit() }.toIntOrNull() ?: 1
                                        onUpdateStep(step.copy(lineNumberIncrement = parsed.coerceAtLeast(1)))
                                    },
                                    label = { Text(stringResource(R.string.tf_step_number)) },
                                    singleLine = true,
                                    modifier = Modifier.weight(1f)
                                )
                                OutlinedTextField(
                                    value = step.lineNumberSeparator,
                                    onValueChange = { onUpdateStep(step.copy(lineNumberSeparator = it)) },
                                    label = { Text(stringResource(R.string.tf_separator)) },
                                    singleLine = true,
                                    modifier = Modifier.weight(1f)
                                )
                            }
                        }
                    }
                }

                TextOperationType.EDUCATE_STRAIGHTEN_QUOTES -> {
                    val modes = QuoteTransformMode.entries
                    SingleChoiceSegmentedButtonRow {
                        modes.forEachIndexed { idx, mode ->
                            SegmentedButton(
                                selected = step.quoteMode == mode,
                                onClick = { onUpdateStep(step.copy(quoteMode = mode)) },
                                shape = SegmentedButtonDefaults.itemShape(index = idx, count = modes.size)
                            ) {
                                Text(mode.label, fontSize = 11.5.sp)
                            }
                        }
                    }
                }

                TextOperationType.CANONIZE_REPLACE_TABLE -> {
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(
                                selected = step.canonizeCaseSensitive,
                                onClick = { onUpdateStep(step.copy(canonizeCaseSensitive = !step.canonizeCaseSensitive)) },
                                label = { Text(stringResource(R.string.opt_case_sensitive)) }
                            )
                            FilterChip(
                                selected = step.canonizeWholeWords,
                                onClick = { onUpdateStep(step.copy(canonizeWholeWords = !step.canonizeWholeWords)) },
                                label = { Text(stringResource(R.string.opt_match_words)) }
                            )
                        }
                        OutlinedTextField(
                            value = step.canonizeTableRaw,
                            onValueChange = { onUpdateStep(step.copy(canonizeTableRaw = it)) },
                            label = { Text(stringResource(R.string.tf_canonize_kv_label)) },
                            textStyle = MaterialTheme.typography.labelMedium,
                            minLines = 3,
                            maxLines = 5,
                            modifier = Modifier.fillMaxWidth()
                        )
                    }
                }

                TextOperationType.PROCESS_LINES_CONTAINING -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        NativeExposedDropdownField(
                            label = stringResource(step.operationType.titleRes),
                            selectedText = step.matchingLinesAction.label,
                            options = MatchingLinesAction.entries,
                            optionLabel = { it.label },
                            onSelect = { onUpdateStep(step.copy(matchingLinesAction = it)) }
                        )
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(
                                selected = step.matchingUseRegex,
                                onClick = { onUpdateStep(step.copy(matchingUseRegex = !step.matchingUseRegex)) },
                                label = { Text(stringResource(R.string.opt_grep_regex)) }
                            )
                            FilterChip(
                                selected = step.matchingCaseSensitive,
                                onClick = { onUpdateStep(step.copy(matchingCaseSensitive = !step.matchingCaseSensitive)) },
                                label = { Text(stringResource(R.string.opt_case_sensitive)) }
                            )
                        }
                        OutlinedTextField(
                            value = step.matchingPattern,
                            onValueChange = { onUpdateStep(step.copy(matchingPattern = it)) },
                            label = { Text(stringResource(R.string.find_label)) },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth()
                        )
                    }
                }

                TextOperationType.CONVERT_LINE_ENDINGS -> {
                    val endings = LineEnding.entries
                    SingleChoiceSegmentedButtonRow {
                        endings.forEachIndexed { idx, le ->
                            SegmentedButton(
                                selected = step.targetLineEnding == le,
                                onClick = { onUpdateStep(step.copy(targetLineEnding = le)) },
                                shape = SegmentedButtonDefaults.itemShape(index = idx, count = endings.size)
                            ) {
                                Text(le.displayName, fontSize = 11.5.sp)
                            }
                        }
                    }
                }

                TextOperationType.FORMAT_PRETTIFY -> {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        NativeExposedDropdownField(
                            label = stringResource(step.operationType.titleRes),
                            selectedText = step.formatTarget.label,
                            options = FormatTarget.entries,
                            optionLabel = { it.label },
                            onSelect = { onUpdateStep(step.copy(formatTarget = it)) }
                        )
                        val indents = listOf(2, 4, 8)
                        SingleChoiceSegmentedButtonRow {
                            indents.forEachIndexed { idx, sp ->
                                SegmentedButton(
                                    selected = step.formatIndentSpaces == sp,
                                    onClick = { onUpdateStep(step.copy(formatIndentSpaces = sp)) },
                                    shape = SegmentedButtonDefaults.itemShape(index = idx, count = indents.size)
                                ) {
                                    Text("$sp spaces", fontSize = 11.5.sp)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// =========================================================================
// 3. SIDE-BY-SIDE MYERS DIFF VIEW & DIRECTIONAL MERGE UI
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SideBySideDiffModal(
    isCompactMobile: Boolean,
    documents: List<EditorDocument>,
    diffResult: DiffResult?,
    onSelectLeftDoc: (String) -> Unit,
    onSelectRightDoc: (String) -> Unit,
    onSwapDocs: () -> Unit = {},
    onMergeToLeft: (Int) -> Unit,
    onMergeToRight: (Int) -> Unit,
    onDismiss: () -> Unit
) {
    val content: @Composable () -> Unit = {
        SideBySideDiffBody(
            documents = documents,
            diffResult = diffResult,
            onSelectLeftDoc = onSelectLeftDoc,
            onSelectRightDoc = onSelectRightDoc,
            onSwapDocs = onSwapDocs,
            onMergeToLeft = onMergeToLeft,
            onMergeToRight = onMergeToRight,
            onDismiss = onDismiss
        )
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            Box(modifier = Modifier.fillMaxHeight(0.92f)) {
                content()
            }
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth(0.92f)
                    .fillMaxHeight(0.88f)
            ) {
                content()
            }
        }
    }
}

@Composable
private fun SideBySideDiffBody(
    documents: List<EditorDocument>,
    diffResult: DiffResult?,
    onSelectLeftDoc: (String) -> Unit,
    onSelectRightDoc: (String) -> Unit,
    onSwapDocs: () -> Unit,
    onMergeToLeft: (Int) -> Unit,
    onMergeToRight: (Int) -> Unit,
    onDismiss: () -> Unit
) {
    val palette = GravityEditThemeDefaults.syntaxPalette

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Column {
                Text(
                    text = stringResource(R.string.diff_title),
                    style = MaterialTheme.typography.titleLarge
                )
                if (diffResult != null) {
                    Text(
                        text = if (diffResult.isIdentical) {
                            stringResource(R.string.diff_identical)
                        } else {
                            stringResource(
                                R.string.diff_summary,
                                diffResult.addedCount,
                                diffResult.removedCount,
                                diffResult.modifiedCount
                            )
                        },
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
            }
            IconButton(onClick = onDismiss) {
                Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        // Native Material 3 ExposedDropdownMenuBox Left & Right Document Pickers + Swap IconButton
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            NativeExposedDropdownField(
                label = stringResource(R.string.diff_left_doc),
                selectedText = diffResult?.leftTitle ?: "",
                options = documents,
                optionLabel = { it.title },
                onSelect = { onSelectLeftDoc(it.id) },
                modifier = Modifier.weight(1f)
            )

            FilledTonalIconButton(onClick = onSwapDocs) {
                Icon(Icons.AutoMirrored.Filled.CompareArrows, contentDescription = null)
            }

            NativeExposedDropdownField(
                label = stringResource(R.string.diff_right_doc),
                selectedText = diffResult?.rightTitle ?: "",
                options = documents,
                optionLabel = { it.title },
                onSelect = { onSelectRightDoc(it.id) },
                modifier = Modifier.weight(1f)
            )
        }

        Spacer(modifier = Modifier.height(10.dp))

        if (diffResult != null) {
            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f)
                    .border(1.dp, MaterialTheme.colorScheme.outlineVariant, MaterialTheme.shapes.small)
            ) {
                items(diffResult.rows, key = { it.rowIndex }) { row ->
                    DiffComparisonRowItem(
                        row = row,
                        palette = palette,
                        onMergeToLeft = { onMergeToLeft(row.rowIndex) },
                        onMergeToRight = { onMergeToRight(row.rowIndex) }
                    )
                }
            }
        }
    }
}

@Composable
private fun DiffComparisonRowItem(
    row: DiffRow,
    palette: EditorSyntaxPalette,
    onMergeToLeft: () -> Unit,
    onMergeToRight: () -> Unit
) {
    val leftBg = when (row.changeType) {
        DiffChangeType.EQUAL -> palette.editorBackground
        DiffChangeType.DELETE -> palette.diffRemovedBackground
        DiffChangeType.INSERT -> palette.gutterBackground.copy(alpha = 0.5f)
        DiffChangeType.MODIFY -> palette.diffModifiedBackground
    }
    val rightBg = when (row.changeType) {
        DiffChangeType.EQUAL -> palette.editorBackground
        DiffChangeType.DELETE -> palette.gutterBackground.copy(alpha = 0.5f)
        DiffChangeType.INSERT -> palette.diffAddedBackground
        DiffChangeType.MODIFY -> palette.diffModifiedBackground
    }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .border(0.25.dp, palette.pageGuideColor.copy(alpha = 0.4f)),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(
            modifier = Modifier
                .weight(1f)
                .background(leftBg)
                .padding(horizontal = 6.dp, vertical = 2.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = row.leftLineNumber?.toString()?.padStart(4, ' ') ?: "    ",
                fontFamily = JetBrainsMonoFontFamily,
                fontSize = 11.sp,
                color = palette.gutterText,
                modifier = Modifier.width(34.dp)
            )
            Box(modifier = Modifier.weight(1f).horizontalScroll(rememberScrollState())) {
                Text(
                    text = buildCharHighlightedAnnotatedString(
                        text = row.leftText ?: "",
                        spans = row.leftCharHighlights,
                        highlightColor = palette.diffRemovedHighlight,
                        baseColor = palette.editorForeground
                    ),
                    fontFamily = JetBrainsMonoFontFamily,
                    fontSize = 12.sp,
                    maxLines = 1
                )
            }
        }

        Row(
            modifier = Modifier
                .width(56.dp)
                .background(palette.gutterBackground),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically
        ) {
            if (row.changeType != DiffChangeType.EQUAL) {
                IconButton(
                    onClick = onMergeToLeft,
                    modifier = Modifier.size(24.dp)
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = stringResource(R.string.diff_copy_to_left),
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(15.dp)
                    )
                }
                IconButton(
                    onClick = onMergeToRight,
                    modifier = Modifier.size(24.dp)
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForward,
                        contentDescription = stringResource(R.string.diff_copy_to_right),
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(15.dp)
                    )
                }
            }
        }

        Row(
            modifier = Modifier
                .weight(1f)
                .background(rightBg)
                .padding(horizontal = 6.dp, vertical = 2.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = row.rightLineNumber?.toString()?.padStart(4, ' ') ?: "    ",
                fontFamily = JetBrainsMonoFontFamily,
                fontSize = 11.sp,
                color = palette.gutterText,
                modifier = Modifier.width(34.dp)
            )
            Box(modifier = Modifier.weight(1f).horizontalScroll(rememberScrollState())) {
                Text(
                    text = buildCharHighlightedAnnotatedString(
                        text = row.rightText ?: "",
                        spans = row.rightCharHighlights,
                        highlightColor = palette.diffAddedHighlight,
                        baseColor = palette.editorForeground
                    ),
                    fontFamily = JetBrainsMonoFontFamily,
                    fontSize = 12.sp,
                    maxLines = 1
                )
            }
        }
    }
}

private fun buildCharHighlightedAnnotatedString(
    text: String,
    spans: List<CharDiffSpan>,
    highlightColor: androidx.compose.ui.graphics.Color,
    baseColor: androidx.compose.ui.graphics.Color
): AnnotatedString {
    return buildAnnotatedString {
        append(text)
        addStyle(SpanStyle(color = baseColor), 0, text.length)
        for (span in spans) {
            if (span.isChanged) {
                val s = span.start.coerceIn(0, text.length)
                val e = span.end.coerceIn(s, text.length)
                if (s < e) {
                    addStyle(
                        SpanStyle(background = highlightColor, fontWeight = FontWeight.Bold),
                        s,
                        e
                    )
                }
            }
        }
    }
}

// =========================================================================
// 4. CLIPPINGS & POWERSHELL SNIPPETS PICKER
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ClippingsModal(
    isCompactMobile: Boolean,
    clippings: List<Clipping>,
    searchQuery: String,
    onSearchQueryChange: (String) -> Unit,
    onInsertClipping: (Clipping, String) -> Unit,
    onAddCustomClipping: (name: String, trigger: String, body: String) -> Unit,
    onDeleteCustomClipping: (String) -> Unit = {},
    onDismiss: () -> Unit
) {
    val clipboardManager = LocalClipboardManager.current
    var showCreateForm by remember { mutableStateOf(false) }
    var newName by remember { mutableStateOf("") }
    var newTrigger by remember { mutableStateOf("") }
    var newBody by remember { mutableStateOf("#SELECTION##INSERTION#") }

    val filtered = remember(clippings, searchQuery) {
        ClippingsManager.filterClippings(clippings, searchQuery)
    }

    val content: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(
                    text = stringResource(R.string.clippings_title),
                    style = MaterialTheme.typography.titleLarge
                )
                Row(verticalAlignment = Alignment.CenterVertically) {
                    OutlinedButton(onClick = { showCreateForm = !showCreateForm }) {
                        Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(16.dp))
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(stringResource(R.string.clippings_new))
                    }
                    IconButton(onClick = onDismiss) {
                        Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                    }
                }
            }

            Spacer(modifier = Modifier.height(8.dp))

            if (showCreateForm) {
                OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                    Column(
                        modifier = Modifier.padding(12.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            OutlinedTextField(
                                value = newName,
                                onValueChange = { newName = it },
                                label = { Text(stringResource(R.string.clippings_name_label)) },
                                singleLine = true,
                                modifier = Modifier.weight(1f)
                            )
                            OutlinedTextField(
                                value = newTrigger,
                                onValueChange = { newTrigger = it },
                                label = { Text(stringResource(R.string.clippings_trigger_label)) },
                                singleLine = true,
                                modifier = Modifier.width(130.dp)
                            )
                        }
                        OutlinedTextField(
                            value = newBody,
                            onValueChange = { newBody = it },
                            label = { Text(stringResource(R.string.clippings_body_label)) },
                            textStyle = MaterialTheme.typography.labelMedium,
                            minLines = 3,
                            maxLines = 6,
                            modifier = Modifier.fillMaxWidth()
                        )
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.End
                        ) {
                            TextButton(onClick = { showCreateForm = false }) {
                                Text(stringResource(R.string.action_cancel))
                            }
                            Button(
                                enabled = newName.isNotBlank() && newBody.isNotBlank(),
                                onClick = {
                                    onAddCustomClipping(newName, newTrigger, newBody)
                                    newName = ""
                                    newTrigger = ""
                                    newBody = "#SELECTION##INSERTION#"
                                    showCreateForm = false
                                }
                            ) {
                                Text(stringResource(R.string.action_save))
                            }
                        }
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))
            }

            OutlinedTextField(
                value = searchQuery,
                onValueChange = onSearchQueryChange,
                leadingIcon = { Icon(Icons.Default.Search, contentDescription = null) },
                label = { Text(stringResource(R.string.clippings_search_hint)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(modifier = Modifier.height(10.dp))

            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(filtered, key = { it.id }) { clipping ->
                    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(12.dp)) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = clipping.name,
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.SemiBold
                                    )
                                    Text(
                                        text = "${clipping.category.displayName} • [${clipping.triggerPrefix}]",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                }
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                                ) {
                                    if (!clipping.isBuiltIn) {
                                        IconButton(onClick = { onDeleteCustomClipping(clipping.id) }) {
                                            Icon(
                                                imageVector = Icons.Default.Delete,
                                                contentDescription = stringResource(R.string.cd_delete_clipping),
                                                tint = MaterialTheme.colorScheme.error
                                            )
                                        }
                                    }
                                    Button(
                                        onClick = {
                                            val clipText = clipboardManager.getText()?.text ?: ""
                                            onInsertClipping(clipping, clipText)
                                        }
                                    ) {
                                        Text(stringResource(R.string.action_insert))
                                    }
                                }
                            }
                            Spacer(modifier = Modifier.height(6.dp))
                            Surface(
                                color = MaterialTheme.colorScheme.surfaceContainerLowest,
                                shape = MaterialTheme.shapes.extraSmall,
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(
                                    text = clipping.templateBody,
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 11.5.sp,
                                    maxLines = 5,
                                    overflow = TextOverflow.Ellipsis,
                                    modifier = Modifier.padding(8.dp)
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            Box(modifier = Modifier.fillMaxHeight(0.88f)) {
                content()
            }
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth(0.76f)
                    .fillMaxHeight(0.84f)
            ) {
                content()
            }
        }
    }
}

// =========================================================================
// 5. GO TO LINE NATIVE MATERIAL 3 ALERTDIALOG (Ctrl+G)
// =========================================================================

@Composable
fun GoToLineDialog(
    maxLineCount: Int,
    currentLine: Int,
    onGoToLine: (Int) -> Unit,
    onDismiss: () -> Unit
) {
    var inputText by remember(currentLine) { mutableStateOf(currentLine.toString()) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.go_to_line_title)) },
        text = {
            OutlinedTextField(
                value = inputText,
                onValueChange = { inputText = it.filter { ch -> ch.isDigit() } },
                label = { Text(stringResource(R.string.go_to_line_hint, maxLineCount)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(
                    keyboardType = KeyboardType.Number,
                    imeAction = ImeAction.Done
                ),
                keyboardActions = KeyboardActions(
                    onDone = {
                        val parsed = inputText.toIntOrNull()
                        if (parsed != null) onGoToLine(parsed)
                    }
                ),
                modifier = Modifier.fillMaxWidth()
            )
        },
        confirmButton = {
            Button(
                onClick = {
                    val parsed = inputText.toIntOrNull() ?: currentLine
                    onGoToLine(parsed)
                }
            ) {
                Text(stringResource(R.string.action_go))
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text(stringResource(R.string.action_cancel))
            }
        }
    )
}

// =========================================================================
// 6. SETTINGS MODAL (NATIVE SEGMENTED BUTTONS, EXPOSED DROPDOWN & LISTITEMS)
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsModal(
    themeMode: GravityThemeMode,
    appLocaleTag: String,
    fontSizeSp: Float,
    tabWidth: Int,
    softWrap: Boolean,
    showInvisibles: Boolean,
    showPageGuide80: Boolean,
    showPageGuide120: Boolean,
    enableCodeFolding: Boolean,
    installedVersionName: String,
    autoCheckUpdates: Boolean,
    onSelectTheme: (GravityThemeMode) -> Unit,
    onSelectLanguage: (String) -> Unit,
    onFontSizeChange: (Float) -> Unit,
    onTabWidthChange: (Int) -> Unit,
    onSoftWrapChange: (Boolean) -> Unit,
    onShowInvisiblesChange: (Boolean) -> Unit,
    onPageGuide80Change: (Boolean) -> Unit,
    onPageGuide120Change: (Boolean) -> Unit,
    onCodeFoldingChange: (Boolean) -> Unit,
    onAutoCheckUpdatesChange: (Boolean) -> Unit,
    onOpenUpdateModal: () -> Unit,
    onDismiss: () -> Unit,
    isCompactMobile: Boolean = false
) {
    val content: @Composable () -> Unit = {
        val themeItems = listOf(
            GravityThemeMode.DYNAMIC to stringResource(R.string.theme_dynamic),
            GravityThemeMode.LIGHT to stringResource(R.string.theme_light),
            GravityThemeMode.DARK to stringResource(R.string.theme_dark),
            GravityThemeMode.AMOLED to stringResource(R.string.theme_amoled)
        )

        val localeItems = listOf(
            "system" to stringResource(R.string.lang_system),
            "en" to stringResource(R.string.lang_en),
            "de" to stringResource(R.string.lang_de),
            "es" to stringResource(R.string.lang_es),
            "it" to stringResource(R.string.lang_it),
            "fr" to stringResource(R.string.lang_fr),
            "el" to stringResource(R.string.lang_el)
        )
        val activeLocalePair = localeItems.firstOrNull { (tag, _) ->
            if (tag == "system") {
                appLocaleTag.equals("system", ignoreCase = true) || appLocaleTag.isBlank()
            } else {
                appLocaleTag.startsWith(tag, ignoreCase = true) ||
                    (tag == "el" && appLocaleTag.startsWith("gr", ignoreCase = true))
            }
        } ?: localeItems.first()

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(20.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(R.string.settings_title),
                    style = MaterialTheme.typography.titleLarge
                )
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }

            // 1. Native SingleChoiceSegmentedButtonRow for Color Scheme
            Text(
                text = stringResource(R.string.settings_theme_section),
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary
            )
            SingleChoiceSegmentedButtonRow(modifier = Modifier.fillMaxWidth()) {
                themeItems.forEachIndexed { idx, (mode, label) ->
                    SegmentedButton(
                        selected = themeMode == mode,
                        onClick = { onSelectTheme(mode) },
                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = themeItems.size)
                    ) {
                        Text(label, fontSize = 11.5.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                }
            }

            // 2. Native ExposedDropdownMenuBox for 6-Language Localization
            NativeExposedDropdownField(
                label = stringResource(R.string.settings_language_section),
                selectedText = activeLocalePair.second,
                options = localeItems,
                optionLabel = { it.second },
                onSelect = { onSelectLanguage(it.first) },
                modifier = Modifier.fillMaxWidth()
            )

            HorizontalDivider()

            // 3. Editor Typography & Behavior
            Text(
                text = stringResource(R.string.settings_editor_section),
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary
            )

            Text(
                text = stringResource(R.string.settings_font_size, fontSizeSp.roundToInt()),
                style = MaterialTheme.typography.bodyMedium
            )
            Slider(
                value = fontSizeSp,
                onValueChange = onFontSizeChange,
                valueRange = 10f..24f,
                steps = 13
            )

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = stringResource(R.string.settings_tab_width, tabWidth),
                    style = MaterialTheme.typography.bodyMedium,
                    modifier = Modifier.weight(1f)
                )
                val tabWidths = listOf(2, 4, 8)
                SingleChoiceSegmentedButtonRow {
                    tabWidths.forEachIndexed { idx, w ->
                        SegmentedButton(
                            selected = tabWidth == w,
                            onClick = { onTabWidthChange(w) },
                            shape = SegmentedButtonDefaults.itemShape(index = idx, count = tabWidths.size)
                        ) {
                            Text("$w")
                        }
                    }
                }
            }

            SettingSwitchRow(
                label = stringResource(R.string.soft_wrap),
                checked = softWrap,
                onCheckedChange = onSoftWrapChange
            )
            SettingSwitchRow(
                label = stringResource(R.string.show_invisibles),
                checked = showInvisibles,
                onCheckedChange = onShowInvisiblesChange
            )
            SettingSwitchRow(
                label = stringResource(R.string.page_guide_80),
                checked = showPageGuide80,
                onCheckedChange = onPageGuide80Change
            )
            SettingSwitchRow(
                label = stringResource(R.string.page_guide_120),
                checked = showPageGuide120,
                onCheckedChange = onPageGuide120Change
            )
            SettingSwitchRow(
                label = stringResource(R.string.code_folding),
                checked = enableCodeFolding,
                onCheckedChange = onCodeFoldingChange
            )

            HorizontalDivider()

            // 4. App Updates
            Text(
                text = stringResource(R.string.settings_updates_section, installedVersionName),
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary
            )
            SettingSwitchRow(
                label = stringResource(R.string.settings_auto_check_updates),
                checked = autoCheckUpdates,
                onCheckedChange = onAutoCheckUpdatesChange
            )
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.End
            ) {
                Button(
                    onClick = {
                        onDismiss()
                        onOpenUpdateModal()
                    }
                ) {
                    Text(stringResource(R.string.settings_open_update_center))
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            Box(modifier = Modifier.fillMaxHeight(0.90f)) {
                content()
            }
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth(0.75f)
                    .heightIn(max = 680.dp)
            ) {
                content()
            }
        }
    }
}

@Composable
private fun SettingSwitchRow(
    label: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit
) {
    ListItem(
        headlineContent = { Text(text = label, style = MaterialTheme.typography.bodyMedium) },
        trailingContent = { Switch(checked = checked, onCheckedChange = onCheckedChange) },
        modifier = Modifier.clickable { onCheckedChange(!checked) }
    )
}

// =========================================================================
// 7. PSSCRIPTANALYZER-STYLE LIVE POWERSHELL LINTER & DIAGNOSTICS MODAL
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PowerShellDiagnosticsModal(
    isCompactMobile: Boolean,
    diagnostics: List<PowerShellDiagnostic>,
    onJumpToLine: (Int) -> Unit,
    onApplyQuickFix: (PowerShellDiagnostic) -> Unit,
    onApplyAllQuickFixes: () -> Unit,
    onDismiss: () -> Unit
) {
    val palette = GravityEditThemeDefaults.syntaxPalette
    var selectedSeverityFilter by remember { mutableStateOf<DiagnosticSeverity?>(null) }

    val filteredDiagnostics = remember(diagnostics, selectedSeverityFilter) {
        if (selectedSeverityFilter == null) {
            diagnostics
        } else {
            diagnostics.filter { it.severity == selectedSeverityFilter }
        }
    }

    val errorCount = remember(diagnostics) { diagnostics.count { it.severity == DiagnosticSeverity.ERROR } }
    val warnCount = remember(diagnostics) { diagnostics.count { it.severity == DiagnosticSeverity.WARNING } }
    val infoCount = remember(diagnostics) { diagnostics.count { it.severity == DiagnosticSeverity.INFO } }
    val fixableCount = remember(diagnostics) {
        diagnostics.count { it.quickFixTarget != null && it.quickFixReplacement != null }
    }

    val content: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text(
                        text = stringResource(R.string.diag_title),
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = stringResource(R.string.diag_summary_counts, errorCount, warnCount, infoCount),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (fixableCount > 0) {
                        Button(onClick = onApplyAllQuickFixes) {
                            Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp))
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(stringResource(R.string.diag_fix_all_count, fixableCount))
                        }
                    }
                    IconButton(onClick = onDismiss) {
                        Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                    }
                }
            }

            // Native SingleChoiceSegmentedButtonRow for Severity Filter
            val filterOptions = listOf(
                null to stringResource(R.string.diag_filter_all, diagnostics.size),
                DiagnosticSeverity.ERROR to stringResource(R.string.diag_filter_errors, errorCount),
                DiagnosticSeverity.WARNING to stringResource(R.string.diag_filter_warnings, warnCount),
                DiagnosticSeverity.INFO to stringResource(R.string.diag_filter_info, infoCount)
            )
            SingleChoiceSegmentedButtonRow(modifier = Modifier.fillMaxWidth()) {
                filterOptions.forEachIndexed { idx, (sev, label) ->
                    SegmentedButton(
                        selected = selectedSeverityFilter == sev,
                        onClick = { selectedSeverityFilter = sev },
                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = filterOptions.size)
                    ) {
                        Text(label, fontSize = 11.5.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                }
            }

            HorizontalDivider()

            if (filteredDiagnostics.isEmpty()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(160.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = stringResource(R.string.diag_zero_issues),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
            } else {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(min = 200.dp, max = 440.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    items(filteredDiagnostics, key = { it.id }) { diag ->
                        val badgeColor = when (diag.severity) {
                            DiagnosticSeverity.ERROR -> MaterialTheme.colorScheme.error
                            DiagnosticSeverity.WARNING -> palette.operatorToken
                            DiagnosticSeverity.INFO -> palette.cmdlet
                        }
                        OutlinedCard(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    onJumpToLine(diag.lineNumber)
                                    onDismiss()
                                }
                        ) {
                            ListItem(
                                leadingContent = {
                                    Text(
                                        text = diag.severity.badge,
                                        fontFamily = JetBrainsMonoFontFamily,
                                        fontSize = 10.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = badgeColor
                                    )
                                },
                                headlineContent = {
                                    Text(
                                        text = "${diag.ruleId} • Ln ${diag.lineNumber}, Col ${diag.column}",
                                        fontFamily = JetBrainsMonoFontFamily,
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.SemiBold
                                    )
                                },
                                supportingContent = {
                                    Text(diag.message, style = MaterialTheme.typography.bodySmall)
                                },
                                trailingContent = diag.quickFixLabel?.let { fixLbl ->
                                    {
                                        OutlinedButton(
                                            onClick = { onApplyQuickFix(diag) },
                                            contentPadding = PaddingValues(horizontal = 10.dp, vertical = 4.dp)
                                        ) {
                                            Text(fixLbl, fontSize = 11.sp)
                                        }
                                    }
                                }
                            )
                        }
                    }
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            content()
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .width(760.dp)
                    .padding(16.dp)
            ) {
                content()
            }
        }
    }
}

// =========================================================================
// 8. KEYBOARD-DRIVEN COMMAND PALETTE (NATIVE OUTLINEDTEXTFIELD + LISTITEM)
// =========================================================================

private data class CommandPaletteEntry(
    val id: String,
    val categoryBadge: String,
    val title: String,
    val subtitle: String,
    val shortcutHint: String? = null,
    val action: () -> Unit
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CommandPaletteModal(
    isCompactMobile: Boolean,
    documents: List<EditorDocument>,
    astSymbols: List<AstSymbol>,
    clippings: List<Clipping>,
    onSelectDocument: (String) -> Unit,
    onJumpToSymbol: (AstSymbol) -> Unit,
    onRunQuickTransform: (TextFactoryStep) -> Unit,
    onInsertClipping: (Clipping) -> Unit,
    onOpenToolModal: (String) -> Unit,
    onSelectTheme: (GravityThemeMode) -> Unit,
    onSelectLocale: (String) -> Unit,
    onDismiss: () -> Unit
) {
    var query by remember { mutableStateOf("") }

    val allEntries = remember(documents, astSymbols, clippings) {
        val list = ArrayList<CommandPaletteEntry>()

        documents.forEach { doc ->
            list.add(
                CommandPaletteEntry(
                    id = "doc_${doc.id}",
                    categoryBadge = "FILE",
                    title = "Switch to Tab: ${doc.title}",
                    subtitle = "${doc.language.displayName} • ${doc.lineCount} lines • ${doc.encoding.displayName}",
                    shortcutHint = "Ctrl+P",
                    action = {
                        onSelectDocument(doc.id)
                        onDismiss()
                    }
                )
            )
        }

        astSymbols.forEach { sym ->
            list.add(
                CommandPaletteEntry(
                    id = "ast_${sym.name}_${sym.lineNumber}",
                    categoryBadge = sym.kind.badge.uppercase(),
                    title = "Jump to Symbol: ${sym.signature}",
                    subtitle = "Line ${sym.lineNumber}",
                    shortcutHint = "Ctrl+J",
                    action = {
                        onJumpToSymbol(sym)
                        onDismiss()
                    }
                )
            )
        }

        TextOperationType.entries.forEach { opType ->
            list.add(
                CommandPaletteEntry(
                    id = "tx_${opType.name}",
                    categoryBadge = "BBEDIT",
                    title = "Text Transform: ${opType.name.replace('_', ' ')}",
                    subtitle = opType.defaultSummary,
                    action = {
                        onRunQuickTransform(TextFactoryStep(operationType = opType, enabled = true))
                    }
                )
            )
        }

        list.add(
            CommandPaletteEntry(
                id = "tool_newdoc",
                categoryBadge = "NEW",
                title = "File: New Document (Choose File Type & Extension…)",
                subtitle = "Create .txt, .ps1, .psm1, .psd1, .md, .json, .yaml, .xml, .kt, .py, .sh, .html, or .css",
                shortcutHint = "Ctrl+N",
                action = {
                    onDismiss()
                    onOpenToolModal("newdoc")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_gotoline",
                categoryBadge = "GOTO",
                title = "Navigate: Go to Line…",
                subtitle = "Jump cursor directly to a 1-based line number in the active document",
                shortcutHint = "Ctrl+G",
                action = {
                    onDismiss()
                    onOpenToolModal("gotoline")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_find",
                categoryBadge = "SEARCH",
                title = "Open PCRE Find, Replace & Pattern Playground",
                subtitle = "Regex search, multi-file search, and capture group inspector",
                shortcutHint = "Ctrl+F",
                action = {
                    onDismiss()
                    onOpenToolModal("find")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_multifind",
                categoryBadge = "SEARCH",
                title = "Open Multi-File Project Search & Batch Replace",
                subtitle = "Search across mounted SAF project directory files with glob filters",
                shortcutHint = "Ctrl+Shift+F",
                action = {
                    onDismiss()
                    onOpenToolModal("multifind")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_factory",
                categoryBadge = "PIPELINE",
                title = "Open BBEdit Text Factory Pipeline Builder",
                subtitle = "Chain and reorder multi-step text transformations",
                action = {
                    onDismiss()
                    onOpenToolModal("factory")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_diff",
                categoryBadge = "DIFF",
                title = "Open Side-by-Side Myers Diff & Merge Tool",
                subtitle = "Compare two open documents with character-level highlights",
                action = {
                    onDismiss()
                    onOpenToolModal("diff")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_clippings",
                categoryBadge = "SNIPPETS",
                title = "Open Clippings & PowerShell Snippets Library",
                subtitle = "Browse, search, and create custom #INSERTION# / #SELECTION# templates",
                action = {
                    onDismiss()
                    onOpenToolModal("clippings")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_diagnostics",
                categoryBadge = "LINTER",
                title = "Open PSScriptAnalyzer Live Diagnostics",
                subtitle = "Inspect warnings, errors, and apply one-click Quick Fixes",
                action = {
                    onDismiss()
                    onOpenToolModal("diagnostics")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_settings",
                categoryBadge = "PREFS",
                title = "Open Preferences & Material 3 Appearance",
                subtitle = "Configure themes, 6 UI languages, font size, tab width, soft wrap, and guides",
                action = {
                    onDismiss()
                    onOpenToolModal("settings")
                }
            )
        )
        list.add(
            CommandPaletteEntry(
                id = "tool_update",
                categoryBadge = "UPDATE",
                title = "App: Check for Updates (Google Play Protect Verified)",
                subtitle = "Check GitHub Releases / Google Play channel with SHA-256 verification",
                action = {
                    onDismiss()
                    onOpenToolModal("update")
                }
            )
        )

        clippings.forEach { clip ->
            list.add(
                CommandPaletteEntry(
                    id = "clip_${clip.id}",
                    categoryBadge = "SNIPPET",
                    title = "Insert Clipping: ${clip.name}",
                    subtitle = "${clip.triggerPrefix} — ${clip.description}",
                    action = {
                        onInsertClipping(clip)
                        onDismiss()
                    }
                )
            )
        }

        GravityThemeMode.entries.forEach { mode ->
            list.add(
                CommandPaletteEntry(
                    id = "theme_${mode.name}",
                    categoryBadge = "THEME",
                    title = "Switch Editor Theme: ${mode.name}",
                    subtitle = "Material 3 Color Scheme",
                    action = {
                        onSelectTheme(mode)
                        onDismiss()
                    }
                )
            )
        }

        listOf(
            "system" to "System Default",
            "en" to "English (EN)",
            "de" to "Deutsch (DE)",
            "es" to "Español (ES)",
            "it" to "Italiano (IT)",
            "fr" to "Français (FR)",
            "el" to "Ελληνικά (GR)"
        ).forEach { (tag, label) ->
            list.add(
                CommandPaletteEntry(
                    id = "lang_$tag",
                    categoryBadge = "I18N",
                    title = "Switch UI Language: $label",
                    subtitle = "Instant runtime locale switch via AppCompatDelegate",
                    action = {
                        onSelectLocale(tag)
                        onDismiss()
                    }
                )
            )
        }

        list
    }

    val filteredEntries = remember(allEntries, query) {
        if (query.isBlank()) {
            allEntries
        } else {
            val terms = query.trim().lowercase().split(Regex("""\s+"""))
            allEntries.filter { entry ->
                val haystack = "${entry.categoryBadge} ${entry.title} ${entry.subtitle}".lowercase()
                terms.all { haystack.contains(it) }
            }
        }
    }

    val content: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(R.string.palette_title),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }

            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                leadingIcon = { Icon(Icons.Default.Search, contentDescription = null) },
                placeholder = { Text(stringResource(R.string.palette_search_hint)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                keyboardActions = KeyboardActions(
                    onDone = { filteredEntries.firstOrNull()?.action?.invoke() }
                ),
                modifier = Modifier.fillMaxWidth()
            )

            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(min = 220.dp, max = 420.dp)
            ) {
                items(filteredEntries, key = { it.id }) { item ->
                    ListItem(
                        overlineContent = {
                            Text(
                                text = item.categoryBadge,
                                fontFamily = JetBrainsMonoFontFamily,
                                fontSize = 10.sp,
                                color = MaterialTheme.colorScheme.primary
                            )
                        },
                        headlineContent = {
                            Text(
                                text = item.title,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        },
                        supportingContent = {
                            Text(
                                text = item.subtitle,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        },
                        trailingContent = item.shortcutHint?.let { hint ->
                            {
                                Text(
                                    text = hint,
                                    fontFamily = JetBrainsMonoFontFamily,
                                    fontSize = 11.sp,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        },
                        modifier = Modifier.clickable { item.action() }
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.5f))
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            content()
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .width(720.dp)
                    .padding(16.dp)
            ) {
                content()
            }
        }
    }
}

// =========================================================================
// 9. NEW DOCUMENT DIALOG (NATIVE EXPOSED DROPDOWNS + SEGMENTED BUTTONS)
// =========================================================================

private data class FileTypePreset(
    val id: String,
    val label: String,
    val extension: String,
    val language: SyntaxLanguage,
    val badge: String
)

private val NEW_DOCUMENT_FILE_TYPE_PRESETS: List<FileTypePreset> = listOf(
    FileTypePreset("txt", "Plain Text (.txt)", "txt", SyntaxLanguage.PLAIN_TEXT, "TXT"),
    FileTypePreset("log", "Log File (.log)", "log", SyntaxLanguage.LOG_FILE, "LOG"),
    FileTypePreset("md", "Markdown (.md)", "md", SyntaxLanguage.MARKDOWN, "MD"),
    FileTypePreset("ini", "INI / Config (.ini)", "ini", SyntaxLanguage.INI_CONFIG, "INI"),
    FileTypePreset("toml", "TOML Config (.toml)", "toml", SyntaxLanguage.INI_CONFIG, "TOML"),
    FileTypePreset("json", "JSON (.json)", "json", SyntaxLanguage.JSON, "JSON"),
    FileTypePreset("yaml", "YAML (.yaml)", "yaml", SyntaxLanguage.YAML, "YAML"),
    FileTypePreset("xml", "XML (.xml)", "xml", SyntaxLanguage.XML, "XML"),
    FileTypePreset("html", "HTML (.html)", "html", SyntaxLanguage.HTML_CSS, "HTML"),
    FileTypePreset("css", "CSS (.css)", "css", SyntaxLanguage.HTML_CSS, "CSS"),
    FileTypePreset("sql", "SQL (.sql)", "sql", SyntaxLanguage.SQL, "SQL"),
    FileTypePreset("js", "JavaScript (.js)", "js", SyntaxLanguage.JAVASCRIPT, "JS"),
    FileTypePreset("ts", "TypeScript (.ts)", "ts", SyntaxLanguage.JAVASCRIPT, "TS"),
    FileTypePreset("py", "Python (.py)", "py", SyntaxLanguage.PYTHON, "PY"),
    FileTypePreset("cpp", "C / C++ (.cpp)", "cpp", SyntaxLanguage.C_FAMILY, "CPP"),
    FileTypePreset("swift", "Swift (.swift)", "swift", SyntaxLanguage.SWIFT, "SWIFT"),
    FileTypePreset("kt", "Kotlin (.kt)", "kt", SyntaxLanguage.KOTLIN, "KT"),
    FileTypePreset("sh", "Shell / Bash (.sh)", "sh", SyntaxLanguage.SHELL_BASH, "SH"),
    FileTypePreset("ps1", "PowerShell Script (.ps1)", "ps1", SyntaxLanguage.POWERSHELL, "PS1"),
    FileTypePreset("psm1", "PowerShell Module (.psm1)", "psm1", SyntaxLanguage.POWERSHELL, "PSM1"),
    FileTypePreset("psd1", "PowerShell Manifest (.psd1)", "psd1", SyntaxLanguage.POWERSHELL, "PSD1")
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NewDocumentDialog(
    isCompactMobile: Boolean,
    nextUntitledNumber: Int,
    onCreateDocument: (
        fileName: String,
        language: SyntaxLanguage,
        encoding: DocumentEncoding,
        lineEnding: LineEnding,
        useStarterTemplate: Boolean
    ) -> Unit,
    onDismiss: () -> Unit
) {
    var selectedPreset by remember { mutableStateOf(NEW_DOCUMENT_FILE_TYPE_PRESETS[0]) }
    val initialStem = "Untitled-$nextUntitledNumber"
    val initialFullName = "$initialStem.${NEW_DOCUMENT_FILE_TYPE_PRESETS[0].extension}"
    var fileNameField by remember(nextUntitledNumber) {
        mutableStateOf(
            TextFieldValue(
                text = initialFullName,
                selection = TextRange(0, initialStem.length)
            )
        )
    }
    var selectedEncoding by remember { mutableStateOf(DocumentEncoding.UTF_8) }
    var selectedLineEnding by remember { mutableStateOf(LineEnding.LF) }
    var useStarterTemplate by remember { mutableStateOf(false) }
    val nameFocusRequester = remember { FocusRequester() }

    LaunchedEffect(Unit) {
        runCatching { nameFocusRequester.requestFocus() }
    }

    fun selectPreset(preset: FileTypePreset) {
        selectedPreset = preset
        val currentText = fileNameField.text
        val base = currentText.substringBeforeLast('.', currentText).ifBlank { "Untitled-$nextUntitledNumber" }
        val updatedText = "$base.${preset.extension}"
        fileNameField = TextFieldValue(
            text = updatedText,
            selection = TextRange(0, base.length)
        )
    }

    fun submitCreate() {
        val finalName = fileNameField.text.trim().ifEmpty {
            "Untitled-$nextUntitledNumber.${selectedPreset.extension}"
        }
        val resolvedLanguage = if (finalName.contains('.')) {
            SyntaxLanguage.fromFileName(finalName)
        } else {
            selectedPreset.language
        }
        onCreateDocument(
            finalName,
            resolvedLanguage,
            selectedEncoding,
            selectedLineEnding,
            useStarterTemplate
        )
    }

    val content: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text(
                        text = stringResource(R.string.action_new_file),
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = stringResource(R.string.new_doc_subtitle),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }

            OutlinedTextField(
                value = fileNameField,
                onValueChange = { updated ->
                    fileNameField = updated
                    val typedExt = updated.text.substringAfterLast('.', "").lowercase()
                    val matchedPreset = NEW_DOCUMENT_FILE_TYPE_PRESETS.firstOrNull { it.extension == typedExt }
                    if (matchedPreset != null) {
                        selectedPreset = matchedPreset
                    }
                },
                label = { Text(stringResource(R.string.new_doc_filename_label)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                keyboardActions = KeyboardActions(onDone = { submitCreate() }),
                modifier = Modifier
                    .fillMaxWidth()
                    .focusRequester(nameFocusRequester)
                    .onFocusChanged { focusState ->
                        if (focusState.isFocused && fileNameField.selection.collapsed) {
                            val stemLen = fileNameField.text
                                .substringBeforeLast('.', fileNameField.text)
                                .length
                                .let { if (it > 0) it else fileNameField.text.length }
                            fileNameField = fileNameField.copy(selection = TextRange(0, stemLen))
                        }
                    }
            )

            // Native Material 3 ExposedDropdownMenuBox for File Type & Extension
            NativeExposedDropdownField(
                label = stringResource(R.string.status_language),
                selectedText = selectedPreset.label,
                options = NEW_DOCUMENT_FILE_TYPE_PRESETS,
                optionLabel = { it.label },
                onSelect = { selectPreset(it) },
                modifier = Modifier.fillMaxWidth()
            )

            // Native Material 3 ExposedDropdownMenuBox for Encoding
            NativeExposedDropdownField(
                label = stringResource(R.string.status_encoding),
                selectedText = selectedEncoding.displayName,
                options = DocumentEncoding.entries,
                optionLabel = { it.displayName },
                onSelect = { selectedEncoding = it },
                modifier = Modifier.fillMaxWidth()
            )

            // Native Material 3 SingleChoiceSegmentedButtonRow for Line Ending
            Text(
                text = stringResource(R.string.status_line_ending),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.primary
            )
            val endings = LineEnding.entries
            SingleChoiceSegmentedButtonRow(modifier = Modifier.fillMaxWidth()) {
                endings.forEachIndexed { idx, le ->
                    SegmentedButton(
                        selected = selectedLineEnding == le,
                        onClick = { selectedLineEnding = le },
                        shape = SegmentedButtonDefaults.itemShape(index = idx, count = endings.size)
                    ) {
                        Text(le.badge)
                    }
                }
            }

            // Native Material 3 ListItem + Switch for Starter Template
            ListItem(
                headlineContent = {
                    Text(stringResource(R.string.new_doc_starter_template, selectedPreset.extension))
                },
                supportingContent = {
                    Text(stringResource(R.string.new_doc_starter_subtitle, selectedPreset.language.displayName))
                },
                trailingContent = {
                    Switch(
                        checked = useStarterTemplate,
                        onCheckedChange = { useStarterTemplate = it }
                    )
                },
                modifier = Modifier.clickable { useStarterTemplate = !useStarterTemplate }
            )

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.End,
                verticalAlignment = Alignment.CenterVertically
            ) {
                TextButton(onClick = onDismiss) {
                    Text(stringResource(R.string.action_cancel))
                }
                Spacer(modifier = Modifier.width(8.dp))
                Button(onClick = { submitCreate() }) {
                    Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(16.dp))
                    Spacer(modifier = Modifier.width(6.dp))
                    Text("${stringResource(R.string.action_new_file)} (${selectedPreset.badge})")
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            content()
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .width(560.dp)
                    .padding(16.dp)
            ) {
                content()
            }
        }
    }
}

// =========================================================================
// 10. GOOGLE PLAY PROTECT–COMPATIBLE AUTO-UPDATE CENTER MODAL
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppUpdateModal(
    isCompactMobile: Boolean,
    installedVersionName: String,
    distributionChannel: UpdateDistributionChannel,
    updateStatus: AppUpdateCheckStatus,
    latestRelease: AppReleaseInfo?,
    downloadProgress: Int,
    verifiedSha256: String?,
    errorMessage: String?,
    autoCheckOnStartup: Boolean,
    includePreReleases: Boolean,
    onAutoCheckChange: (Boolean) -> Unit,
    onIncludePreReleasesChange: (Boolean) -> Unit,
    onCheckNow: () -> Unit,
    onDownloadAndInstall: () -> Unit,
    onOpenReleaseInBrowser: () -> Unit,
    onDismiss: () -> Unit
) {
    val content: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text(
                        text = stringResource(R.string.update_center_title),
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = stringResource(R.string.update_center_subtitle),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }

            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.update_active_channel),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.primary
                        )
                        Text(
                            text = "PLAY PROTECT VERIFIED",
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 10.sp,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                    Text(
                        text = distributionChannel.displayName,
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text(
                        text = distributionChannel.policyDescription,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }

            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Column {
                            Text(
                                text = stringResource(R.string.update_installed_version),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = "v$installedVersionName",
                                fontFamily = JetBrainsMonoFontFamily,
                                fontWeight = FontWeight.Bold,
                                fontSize = 14.sp
                            )
                        }
                        Column(horizontalAlignment = Alignment.End) {
                            Text(
                                text = stringResource(R.string.update_latest_release),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = latestRelease?.tagName ?: "v$installedVersionName",
                                fontFamily = JetBrainsMonoFontFamily,
                                fontWeight = FontWeight.Bold,
                                fontSize = 14.sp,
                                color = if (updateStatus == AppUpdateCheckStatus.UPDATE_AVAILABLE) {
                                    MaterialTheme.colorScheme.primary
                                } else {
                                    MaterialTheme.colorScheme.onSurface
                                }
                            )
                        }
                    }

                    val statusLabel = when (updateStatus) {
                        AppUpdateCheckStatus.IDLE ->
                            "Ready to check for signed releases over HTTPS."
                        AppUpdateCheckStatus.CHECKING ->
                            "Querying GitHub Releases HTTPS API…"
                        AppUpdateCheckStatus.UP_TO_DATE ->
                            "✓ GravityEdit v$installedVersionName is up to date."
                        AppUpdateCheckStatus.UPDATE_AVAILABLE ->
                            "⬆ New release ${latestRelease?.tagName ?: ""} is available for verification & installation."
                        AppUpdateCheckStatus.DOWNLOADING ->
                            "Downloading APK over TLS 1.3 HTTPS ($downloadProgress%) & verifying SHA-256…"
                        AppUpdateCheckStatus.READY_TO_INSTALL ->
                            "✓ SHA-256 & APK structure verified. Handed off to Android System PackageInstaller."
                        AppUpdateCheckStatus.ERROR ->
                            errorMessage ?: "Unable to complete update check."
                    }

                    Text(
                        text = statusLabel,
                        style = MaterialTheme.typography.bodySmall,
                        color = if (updateStatus == AppUpdateCheckStatus.ERROR) {
                            MaterialTheme.colorScheme.error
                        } else {
                            MaterialTheme.colorScheme.primary
                        }
                    )

                    if (updateStatus == AppUpdateCheckStatus.CHECKING) {
                        LinearProgressIndicator(modifier = Modifier.fillMaxWidth())
                    } else if (updateStatus == AppUpdateCheckStatus.DOWNLOADING) {
                        LinearProgressIndicator(
                            progress = { (downloadProgress / 100f).coerceIn(0f, 1f) },
                            modifier = Modifier.fillMaxWidth()
                        )
                    }

                    val shaToDisplay = verifiedSha256 ?: latestRelease?.expectedSha256
                    if (!shaToDisplay.isNullOrBlank()) {
                        Text(
                            text = "SHA-256: $shaToDisplay",
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 10.sp,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }

            if (latestRelease != null && latestRelease.releaseNotes.isNotBlank()) {
                Text(
                    text = "Release Notes (${latestRelease.releaseTitle})",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.primary
                )
                OutlinedCard(
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(min = 60.dp, max = 140.dp)
                ) {
                    Text(
                        text = latestRelease.releaseNotes,
                        fontFamily = JetBrainsMonoFontFamily,
                        fontSize = 11.sp,
                        modifier = Modifier
                            .padding(12.dp)
                            .verticalScroll(rememberScrollState())
                    )
                }
            }

            HorizontalDivider()

            SettingSwitchRow(
                label = stringResource(R.string.settings_auto_check_updates),
                checked = autoCheckOnStartup,
                onCheckedChange = onAutoCheckChange
            )
            SettingSwitchRow(
                label = "Beta / Pre-Release",
                checked = includePreReleases,
                onCheckedChange = onIncludePreReleasesChange
            )

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                TextButton(onClick = onOpenReleaseInBrowser) {
                    Text(stringResource(R.string.update_view_github))
                }

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(
                        onClick = onCheckNow,
                        enabled = updateStatus != AppUpdateCheckStatus.CHECKING &&
                            updateStatus != AppUpdateCheckStatus.DOWNLOADING
                    ) {
                        Text(stringResource(R.string.update_check_now))
                    }

                    Button(
                        onClick = onDownloadAndInstall,
                        enabled = updateStatus != AppUpdateCheckStatus.DOWNLOADING
                    ) {
                        Text(
                            when (distributionChannel) {
                                UpdateDistributionChannel.GOOGLE_PLAY_STORE ->
                                    "Update via Google Play"
                                UpdateDistributionChannel.GITHUB_HTTPS_BROWSER_HANDOFF ->
                                    if (updateStatus == AppUpdateCheckStatus.UPDATE_AVAILABLE) {
                                        "Download Update (${latestRelease?.tagName ?: "Latest"})"
                                    } else {
                                        "Open Latest Release"
                                    }
                            }
                        )
                    }
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            content()
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .width(640.dp)
                    .padding(16.dp)
            ) {
                content()
            }
        }
    }
}

// =========================================================================
// 11. BBEDIT COLUMN / RECTANGULAR BLOCK EDIT MODAL
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ColumnBlockEditModal(
    isCompactMobile: Boolean,
    documentContent: String,
    maxLineCount: Int,
    spec: ColumnBlockSpec,
    onUpdateSpec: (ColumnBlockSpec) -> Unit,
    onApply: (action: ColumnEditAction, insertText: String, startNum: Int, stepNum: Int, padWidth: Int) -> Unit,
    onDismiss: () -> Unit
) {
    var selectedAction by remember { mutableStateOf(ColumnEditAction.INSERT_AT_COLUMN) }
    var insertText by remember { mutableStateOf("") }
    var startNumText by remember { mutableStateOf("1") }
    var stepNumText by remember { mutableStateOf("1") }
    var padWidthText by remember { mutableStateOf("0") }

    var startLineStr by remember(spec.startLine) { mutableStateOf(spec.startLine.toString()) }
    var endLineStr by remember(spec.endLine) { mutableStateOf(spec.endLine.toString()) }
    var startColStr by remember(spec.startColumn) { mutableStateOf(spec.startColumn.toString()) }
    var endColStr by remember(spec.endColumn) { mutableStateOf(spec.endColumn.toString()) }

    val extractedPreview = remember(documentContent, spec) {
        com.gravityedit.app.domain.engine.TextTransformEngine.extractColumnBlock(documentContent, spec)
    }

    val body: @Composable () -> Unit = {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(18.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(stringResource(R.string.col_edit_title), style = MaterialTheme.typography.titleLarge)
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = startLineStr,
                    onValueChange = {
                        startLineStr = it
                        it.toIntOrNull()?.let { v -> onUpdateSpec(spec.copy(startLine = v.coerceIn(1, maxLineCount.coerceAtLeast(1)))) }
                    },
                    label = { Text(stringResource(R.string.col_start_line)) },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
                OutlinedTextField(
                    value = endLineStr,
                    onValueChange = {
                        endLineStr = it
                        it.toIntOrNull()?.let { v -> onUpdateSpec(spec.copy(endLine = v.coerceIn(1, maxLineCount.coerceAtLeast(1)))) }
                    },
                    label = { Text(stringResource(R.string.col_end_line)) },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = startColStr,
                    onValueChange = {
                        startColStr = it
                        it.toIntOrNull()?.let { v -> onUpdateSpec(spec.copy(startColumn = v.coerceIn(1, 500))) }
                    },
                    label = { Text(stringResource(R.string.col_start_col)) },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
                OutlinedTextField(
                    value = endColStr,
                    onValueChange = {
                        endColStr = it
                        it.toIntOrNull()?.let { v -> onUpdateSpec(spec.copy(endColumn = v.coerceIn(1, 500))) }
                    },
                    label = { Text(stringResource(R.string.col_end_col)) },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
            }

            // Native Material 3 ExposedDropdownMenuBox for Column Block Action
            NativeExposedDropdownField(
                label = stringResource(R.string.col_edit_title),
                selectedText = selectedAction.label,
                options = ColumnEditAction.entries,
                optionLabel = { it.label },
                onSelect = { selectedAction = it },
                modifier = Modifier.fillMaxWidth()
            )

            if (selectedAction == ColumnEditAction.INSERT_AT_COLUMN || selectedAction == ColumnEditAction.REPLACE_BLOCK) {
                OutlinedTextField(
                    value = insertText,
                    onValueChange = { insertText = it },
                    label = { Text(stringResource(R.string.col_insert_text_label)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
            } else if (selectedAction == ColumnEditAction.NUMBER_COLUMN) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = startNumText,
                        onValueChange = { startNumText = it },
                        label = { Text(stringResource(R.string.tf_start_number)) },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                    OutlinedTextField(
                        value = stepNumText,
                        onValueChange = { stepNumText = it },
                        label = { Text(stringResource(R.string.tf_step_number)) },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                    OutlinedTextField(
                        value = padWidthText,
                        onValueChange = { padWidthText = it },
                        label = { Text(stringResource(R.string.tf_zero_pad)) },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                }
                OutlinedTextField(
                    value = insertText,
                    onValueChange = { insertText = it },
                    label = { Text(stringResource(R.string.tf_separator)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
            }

            Text(stringResource(R.string.col_slice_preview), style = MaterialTheme.typography.labelMedium)
            OutlinedCard(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(min = 48.dp, max = 110.dp)
            ) {
                Text(
                    text = extractedPreview.ifEmpty { "—" },
                    fontFamily = JetBrainsMonoFontFamily,
                    fontSize = 11.5.sp,
                    modifier = Modifier.padding(10.dp)
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.End,
                verticalAlignment = Alignment.CenterVertically
            ) {
                TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) }
                Spacer(modifier = Modifier.width(8.dp))
                Button(
                    onClick = {
                        onApply(
                            selectedAction,
                            insertText,
                            startNumText.toIntOrNull() ?: 1,
                            stepNumText.toIntOrNull() ?: 1,
                            padWidthText.toIntOrNull() ?: 0
                        )
                    }
                ) {
                    Text(stringResource(R.string.col_apply_btn))
                }
            }
        }
    }

    if (isCompactMobile) {
        ModalBottomSheet(
            onDismissRequest = onDismiss,
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
            shape = GravityEditThemeDefaults.sheetShape,
            containerColor = MaterialTheme.colorScheme.surfaceContainerLow
        ) {
            body()
        }
    } else {
        Dialog(
            onDismissRequest = onDismiss,
            properties = DialogProperties(usePlatformDefaultWidth = false)
        ) {
            Surface(
                shape = GravityEditThemeDefaults.dialogShape,
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 6.dp,
                modifier = Modifier
                    .width(620.dp)
                    .padding(16.dp)
            ) {
                body()
            }
        }
    }
}
