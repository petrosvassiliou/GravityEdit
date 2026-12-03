package com.gravityedit.app.ui.components

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bookmark
import androidx.compose.material.icons.filled.Brush
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.RadioButtonChecked
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.gravityedit.app.R
import com.gravityedit.app.domain.engine.NotepadPlusPlusToolsEngine
import com.gravityedit.app.domain.model.EditorDocument
import com.gravityedit.app.domain.model.GutterLineChangeKind
import com.gravityedit.app.domain.model.LineEnding
import com.gravityedit.app.domain.model.MacroAction
import com.gravityedit.app.domain.model.MacroQuickOperation
import com.gravityedit.app.domain.model.RecordedMacro
import com.gravityedit.app.domain.model.SearchMatch
import com.gravityedit.app.domain.model.SearchOptions
import com.gravityedit.app.domain.model.TabColorTag
import com.gravityedit.app.domain.model.TokenHighlightStyle
import com.gravityedit.app.ui.theme.GravityEditThemeDefaults
import com.gravityedit.app.ui.theme.JetBrainsMonoFontFamily

fun TabColorTag.composeColor(): Color? = when (this) {
    TabColorTag.NONE -> null
    TabColorTag.RED -> Color(0xFFE53935)
    TabColorTag.ORANGE -> Color(0xFFFB8C00)
    TabColorTag.YELLOW -> Color(0xFFFDD835)
    TabColorTag.GREEN -> Color(0xFF43A047)
    TabColorTag.BLUE -> Color(0xFF1E88E5)
    TabColorTag.PURPLE -> Color(0xFF8E24AA)
}

fun TokenHighlightStyle.composeSwatchColor(): Color = when (this) {
    TokenHighlightStyle.STYLE_1 -> Color(0xFFFFC107)
    TokenHighlightStyle.STYLE_2 -> Color(0xFF00BCD4)
    TokenHighlightStyle.STYLE_3 -> Color(0xFF4CAF50)
    TokenHighlightStyle.STYLE_4 -> Color(0xFFE91E63)
    TokenHighlightStyle.STYLE_5 -> Color(0xFFFF9800)
}

// =========================================================================
// 1. COMPACT INLINE FIND & REPLACE BAR (Ctrl+F)
// =========================================================================

@Composable
fun InlineFindReplaceBar(
    searchOptions: SearchOptions,
    matchCount: Int,
    currentMatchIndex: Int,
    showReplaceRow: Boolean,
    onToggleReplaceRow: () -> Unit,
    onUpdateOptions: (SearchOptions) -> Unit,
    onFindNext: () -> Unit,
    onFindPrev: () -> Unit,
    onReplaceCurrent: () -> Unit,
    onReplaceAll: () -> Unit,
    onReplaceOpenTabs: () -> Unit,
    onBookmarkMatching: () -> Unit,
    onMarkStyle: (TokenHighlightStyle) -> Unit,
    onClearStyles: () -> Unit,
    onOpenAdvancedModal: () -> Unit,
    onClose: () -> Unit
) {
    var styleMenuExpanded by remember { mutableStateOf(false) }

    Surface(
        color = MaterialTheme.colorScheme.surfaceContainer,
        tonalElevation = 2.dp,
        modifier = Modifier.fillMaxWidth()
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 8.dp, vertical = 6.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                IconButton(
                    onClick = onToggleReplaceRow,
                    modifier = Modifier.size(30.dp)
                ) {
                    Icon(
                        imageVector = if (showReplaceRow) Icons.Default.ExpandMore else Icons.Default.ChevronRight,
                        contentDescription = stringResource(R.string.replace_label),
                        modifier = Modifier.size(18.dp)
                    )
                }

                OutlinedTextField(
                    value = searchOptions.query,
                    onValueChange = { onUpdateOptions(searchOptions.copy(query = it)) },
                    placeholder = { Text(stringResource(R.string.find_label), fontSize = 12.sp) },
                    singleLine = true,
                    textStyle = MaterialTheme.typography.bodySmall.copy(
                        fontFamily = JetBrainsMonoFontFamily,
                        fontSize = 12.5.sp
                    ),
                    modifier = Modifier.weight(1f)
                )

                val badge = if (matchCount == 0) {
                    "0"
                } else {
                    "${(currentMatchIndex.coerceAtLeast(0) + 1).coerceAtMost(matchCount)}/$matchCount"
                }
                Text(
                    text = badge,
                    fontFamily = JetBrainsMonoFontFamily,
                    fontSize = 11.sp,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )

                FilterChip(
                    selected = searchOptions.caseSensitive,
                    onClick = { onUpdateOptions(searchOptions.copy(caseSensitive = !searchOptions.caseSensitive)) },
                    label = { Text("Aa", fontFamily = JetBrainsMonoFontFamily, fontSize = 11.sp) }
                )

                FilterChip(
                    selected = searchOptions.grepRegex,
                    onClick = { onUpdateOptions(searchOptions.copy(grepRegex = !searchOptions.grepRegex)) },
                    label = { Text(".*", fontFamily = JetBrainsMonoFontFamily, fontSize = 11.sp) }
                )

                IconButton(onClick = onFindPrev, modifier = Modifier.size(30.dp)) {
                    Icon(Icons.Default.ExpandLess, contentDescription = stringResource(R.string.btn_find_prev))
                }
                IconButton(onClick = onFindNext, modifier = Modifier.size(30.dp)) {
                    Icon(Icons.Default.ExpandMore, contentDescription = stringResource(R.string.btn_find_next))
                }

                IconButton(onClick = onBookmarkMatching, modifier = Modifier.size(30.dp)) {
                    Icon(
                        Icons.Default.Bookmark,
                        contentDescription = stringResource(R.string.action_bookmark_matching),
                        modifier = Modifier.size(18.dp)
                    )
                }

                Box {
                    IconButton(onClick = { styleMenuExpanded = true }, modifier = Modifier.size(30.dp)) {
                        Icon(
                            Icons.Default.Brush,
                            contentDescription = stringResource(R.string.action_style_tokens),
                            modifier = Modifier.size(18.dp)
                        )
                    }
                    DropdownMenu(
                        expanded = styleMenuExpanded,
                        onDismissRequest = { styleMenuExpanded = false }
                    ) {
                        TokenHighlightStyle.entries.forEach { style ->
                            DropdownMenuItem(
                                leadingIcon = {
                                    Box(
                                        modifier = Modifier
                                            .size(12.dp)
                                            .background(style.composeSwatchColor(), CircleShape)
                                    )
                                },
                                text = { Text(stringResource(R.string.action_mark_style_fmt, style.styleNumber)) },
                                onClick = {
                                    styleMenuExpanded = false
                                    onMarkStyle(style)
                                }
                            )
                        }
                        HorizontalDivider()
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_clear_all_styles)) },
                            onClick = {
                                styleMenuExpanded = false
                                onClearStyles()
                            }
                        )
                    }
                }

                IconButton(onClick = onOpenAdvancedModal, modifier = Modifier.size(30.dp)) {
                    Icon(
                        Icons.Default.Tune,
                        contentDescription = stringResource(R.string.action_advanced_find),
                        modifier = Modifier.size(18.dp)
                    )
                }

                IconButton(onClick = onClose, modifier = Modifier.size(30.dp)) {
                    Icon(
                        Icons.Default.Close,
                        contentDescription = stringResource(R.string.action_close),
                        modifier = Modifier.size(18.dp)
                    )
                }
            }

            if (showReplaceRow) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Spacer(modifier = Modifier.width(30.dp))
                    OutlinedTextField(
                        value = searchOptions.replacement,
                        onValueChange = { onUpdateOptions(searchOptions.copy(replacement = it)) },
                        placeholder = { Text(stringResource(R.string.replace_label), fontSize = 12.sp) },
                        singleLine = true,
                        textStyle = MaterialTheme.typography.bodySmall.copy(
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 12.5.sp
                        ),
                        modifier = Modifier.weight(1f)
                    )
                    OutlinedButton(onClick = onReplaceCurrent) {
                        Text(stringResource(R.string.btn_replace), fontSize = 11.5.sp)
                    }
                    FilledTonalButton(onClick = onReplaceAll) {
                        Text(stringResource(R.string.btn_replace_all), fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = onReplaceOpenTabs) {
                        Text(stringResource(R.string.tab_open_tabs), fontSize = 11.5.sp)
                    }
                }
            }
        }
    }
}

// =========================================================================
// 2. RIGHT-EDGE DOCUMENT MAP / MINIMAP
// =========================================================================

@Composable
fun DocumentMapMinimap(
    document: EditorDocument,
    matches: List<SearchMatch>,
    gutterChanges: Map<Int, GutterLineChangeKind>,
    scrollTopFraction: Float,
    scrollSpanFraction: Float,
    isDark: Boolean,
    onJumpToFraction: (Float) -> Unit,
    modifier: Modifier = Modifier
) {
    val lines = remember(document.content) { document.lines }
    val matchLines = remember(matches) { matches.map { it.lineNumber }.toSet() }
    val primaryColor = MaterialTheme.colorScheme.primary
    val bgColor = if (isDark) Color(0x28000000) else Color(0x12000000)
    val lineDensityColor = if (isDark) Color.White.copy(alpha = 0.24f) else Color.Black.copy(alpha = 0.22f)

    Canvas(
        modifier = modifier
            .width(72.dp)
            .fillMaxHeight()
            .background(bgColor)
            .pointerInput(document.id, lines.size) {
                detectTapGestures { offset ->
                    if (size.height > 0) {
                        onJumpToFraction((offset.y / size.height).coerceIn(0f, 1f))
                    }
                }
            }
            .pointerInput(document.id, lines.size) {
                detectVerticalDragGestures { change, _ ->
                    change.consume()
                    if (size.height > 0) {
                        onJumpToFraction((change.position.y / size.height).coerceIn(0f, 1f))
                    }
                }
            }
    ) {
        val totalLines = lines.size.coerceAtLeast(1)
        val maxSamples = minOf(totalLines, (size.height / 3f).toInt().coerceAtLeast(36))
        val step = totalLines.toFloat() / maxSamples.toFloat()
        val barAreaWidth = (size.width - 14.dp.toPx()).coerceAtLeast(16f)

        for (sIdx in 0 until maxSamples) {
            val lineIdx = (sIdx * step).toInt().coerceIn(0, totalLines - 1)
            val oneBased = lineIdx + 1
            val line = lines[lineIdx]
            val y = (sIdx.toFloat() / maxSamples.toFloat()) * size.height

            val trimmed = line.dropWhile { it == ' ' || it == '\t' }
            val indentCols = (line.length - trimmed.length).coerceAtMost(24)
            val textCols = trimmed.length.coerceAtMost(72)
            if (textCols > 0) {
                val xStart = 5.dp.toPx() + (indentCols / 80f) * barAreaWidth
                val w = ((textCols / 80f) * barAreaWidth).coerceAtLeast(3.dp.toPx())
                drawRect(
                    color = lineDensityColor,
                    topLeft = Offset(xStart.coerceAtMost(size.width - 8f), y),
                    size = Size(w.coerceAtMost((size.width - xStart - 6f).coerceAtLeast(2f)), 1.8.dp.toPx())
                )
            }

            if (document.styledTokens.isNotEmpty()) {
                for ((style, tokens) in document.styledTokens) {
                    if (tokens.any { it.isNotEmpty() && line.contains(it, ignoreCase = true) }) {
                        drawRect(
                            color = style.composeSwatchColor(),
                            topLeft = Offset(size.width - 6.dp.toPx(), y),
                            size = Size(5.dp.toPx(), 2.6.dp.toPx())
                        )
                        break
                    }
                }
            }

            if (oneBased in matchLines) {
                drawRect(
                    color = Color(0xFFFFD54F),
                    topLeft = Offset(size.width - 11.dp.toPx(), y),
                    size = Size(4.dp.toPx(), 2.6.dp.toPx())
                )
            }

            if (oneBased in document.bookmarkedLines) {
                drawRect(
                    color = primaryColor,
                    topLeft = Offset(1.dp.toPx(), y),
                    size = Size(4.dp.toPx(), 2.8.dp.toPx())
                )
            } else {
                val change = gutterChanges[oneBased]
                if (change != null) {
                    val c = if (change == GutterLineChangeKind.ADDED) Color(0xFF2EA043) else Color(0xFFD29922)
                    drawRect(
                        color = c,
                        topLeft = Offset(1.dp.toPx(), y),
                        size = Size(3.dp.toPx(), 2.4.dp.toPx())
                    )
                }
            }
        }

        val clampedSpan = scrollSpanFraction.coerceIn(0.06f, 1f)
        val lensHeight = (clampedSpan * size.height).coerceAtLeast(18.dp.toPx())
        val lensY = (scrollTopFraction.coerceIn(0f, 1f) * size.height)
            .coerceIn(0f, (size.height - lensHeight).coerceAtLeast(0f))
        drawRoundRect(
            color = primaryColor.copy(alpha = if (isDark) 0.18f else 0.14f),
            topLeft = Offset(1.dp.toPx(), lensY),
            size = Size(size.width - 2.dp.toPx(), lensHeight),
            cornerRadius = CornerRadius(3.dp.toPx(), 3.dp.toPx())
        )
        drawRoundRect(
            color = primaryColor.copy(alpha = 0.48f),
            topLeft = Offset(1.dp.toPx(), lensY),
            size = Size(size.width - 2.dp.toPx(), lensHeight),
            cornerRadius = CornerRadius(3.dp.toPx(), 3.dp.toPx()),
            style = Stroke(width = 1.dp.toPx())
        )
    }
}

// =========================================================================
// 3. NOTEPAD++ MACRO RECORDER & MULTI-RUN MODAL
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MacroManagerModal(
    isCompactMobile: Boolean,
    isRecording: Boolean,
    recordedActions: List<MacroAction>,
    savedMacros: List<RecordedMacro>,
    onToggleRecording: () -> Unit,
    onClearRecorded: () -> Unit,
    onRemoveRecordedStep: (String) -> Unit,
    onAppendOperation: (MacroQuickOperation) -> Unit,
    onSaveMacro: (String) -> Unit,
    onPlayCurrentOrLast: (repeatCount: Int, untilEof: Boolean) -> Unit,
    onRunSavedMacro: (RecordedMacro, repeatCount: Int, untilEof: Boolean) -> Unit,
    onDeleteCustomMacro: (String) -> Unit,
    onDismiss: () -> Unit
) {
    val body: @Composable () -> Unit = {
        MacroManagerModalContent(
            isRecording = isRecording,
            recordedActions = recordedActions,
            savedMacros = savedMacros,
            onToggleRecording = onToggleRecording,
            onClearRecorded = onClearRecorded,
            onRemoveRecordedStep = onRemoveRecordedStep,
            onAppendOperation = onAppendOperation,
            onSaveMacro = onSaveMacro,
            onPlayCurrentOrLast = onPlayCurrentOrLast,
            onRunSavedMacro = onRunSavedMacro,
            onDeleteCustomMacro = onDeleteCustomMacro,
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
            Box(modifier = Modifier.fillMaxHeight(0.90f)) { body() }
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
                    .fillMaxWidth(0.80f)
                    .fillMaxHeight(0.84f)
            ) {
                body()
            }
        }
    }
}

@Composable
private fun MacroManagerModalContent(
    isRecording: Boolean,
    recordedActions: List<MacroAction>,
    savedMacros: List<RecordedMacro>,
    onToggleRecording: () -> Unit,
    onClearRecorded: () -> Unit,
    onRemoveRecordedStep: (String) -> Unit,
    onAppendOperation: (MacroQuickOperation) -> Unit,
    onSaveMacro: (String) -> Unit,
    onPlayCurrentOrLast: (repeatCount: Int, untilEof: Boolean) -> Unit,
    onRunSavedMacro: (RecordedMacro, repeatCount: Int, untilEof: Boolean) -> Unit,
    onDeleteCustomMacro: (String) -> Unit,
    onDismiss: () -> Unit
) {
    var macroName by remember { mutableStateOf("") }
    var repeatCountText by remember { mutableStateOf("5") }
    var untilEndOfFile by remember { mutableStateOf(false) }
    var selectedOp by remember { mutableStateOf(MacroQuickOperation.TRIM_TRAILING_WHITESPACE) }

    val parsedRepeat = repeatCountText.toIntOrNull()?.coerceIn(1, 2000) ?: 1

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(
                    text = stringResource(R.string.macro_modal_title),
                    style = MaterialTheme.typography.titleLarge
                )
                if (isRecording) {
                    Text(
                        text = "● ${stringResource(R.string.macro_rec_badge)}",
                        color = MaterialTheme.colorScheme.error,
                        fontWeight = FontWeight.Bold
                    )
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                Button(onClick = onToggleRecording) {
                    Icon(
                        imageVector = if (isRecording) Icons.Default.Stop else Icons.Default.RadioButtonChecked,
                        contentDescription = null,
                        modifier = Modifier.size(16.dp)
                    )
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                        if (isRecording) {
                            stringResource(R.string.action_stop_macro_rec)
                        } else {
                            stringResource(R.string.action_start_macro_rec)
                        }
                    )
                }
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, contentDescription = stringResource(R.string.action_close))
                }
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = repeatCountText,
                onValueChange = { repeatCountText = it.filter { ch -> ch.isDigit() }.take(4) },
                label = { Text(stringResource(R.string.macro_repeat_count)) },
                enabled = !untilEndOfFile,
                singleLine = true,
                modifier = Modifier.width(120.dp)
            )
            Row(verticalAlignment = Alignment.CenterVertically) {
                Checkbox(checked = untilEndOfFile, onCheckedChange = { untilEndOfFile = it })
                Text(stringResource(R.string.macro_until_eof), style = MaterialTheme.typography.bodyMedium)
            }
            Spacer(modifier = Modifier.weight(1f))
            FilledTonalButton(
                onClick = { onPlayCurrentOrLast(parsedRepeat, untilEndOfFile) }
            ) {
                Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(16.dp))
                Spacer(modifier = Modifier.width(4.dp))
                Text(stringResource(R.string.action_play_macro))
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Box(modifier = Modifier.weight(1f)) {
                NativeExposedDropdownField(
                    label = stringResource(R.string.action_macro_menu),
                    selectedText = selectedOp.displayTitle,
                    options = MacroQuickOperation.entries.toList(),
                    optionLabel = { it.displayTitle },
                    onSelect = { selectedOp = it }
                )
            }
            OutlinedButton(onClick = { onAppendOperation(selectedOp) }) {
                Text("+ Step")
            }
            if (recordedActions.isNotEmpty()) {
                TextButton(onClick = onClearRecorded) {
                    Text(stringResource(R.string.action_clear_bookmarks).substringBefore(' '))
                }
            }
        }

        if (recordedActions.isNotEmpty()) {
            Surface(
                shape = RoundedCornerShape(10.dp),
                color = MaterialTheme.colorScheme.surfaceContainerLow,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(110.dp)
            ) {
                LazyColumn(modifier = Modifier.fillMaxSize()) {
                    itemsIndexed(recordedActions, key = { _, a -> a.id }) { idx, act ->
                        ListItem(
                            headlineContent = { Text("${idx + 1}. ${act.summaryLabel}", fontSize = 12.5.sp) },
                            trailingContent = {
                                IconButton(onClick = { onRemoveRecordedStep(act.id) }, modifier = Modifier.size(28.dp)) {
                                    Icon(Icons.Default.Delete, contentDescription = null, modifier = Modifier.size(16.dp))
                                }
                            }
                        )
                    }
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                OutlinedTextField(
                    value = macroName,
                    onValueChange = { macroName = it },
                    placeholder = { Text("Macro name…") },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
                Button(
                    onClick = {
                        onSaveMacro(macroName)
                        macroName = ""
                    },
                    enabled = macroName.isNotBlank()
                ) {
                    Text(stringResource(R.string.action_save))
                }
            }
        }

        HorizontalDivider()

        LazyColumn(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            items(savedMacros, key = { it.id }) { macro ->
                ListItem(
                    headlineContent = { Text(macro.name, fontWeight = FontWeight.SemiBold) },
                    supportingContent = { Text("${macro.actions.size} steps", fontSize = 11.5.sp) },
                    trailingContent = {
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                            FilledTonalButton(
                                onClick = { onRunSavedMacro(macro, parsedRepeat, untilEndOfFile) }
                            ) {
                                Text(stringResource(R.string.action_play_macro))
                            }
                            if (!macro.isBuiltIn) {
                                IconButton(onClick = { onDeleteCustomMacro(macro.id) }) {
                                    Icon(Icons.Default.Delete, contentDescription = null)
                                }
                            }
                        }
                    }
                )
            }
        }
    }
}

// =========================================================================
// 4. CONVERTER, HASH & 16-BYTE HEX INSPECTOR MODAL
// =========================================================================

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ConverterHashHexModal(
    isCompactMobile: Boolean,
    activeDocument: EditorDocument?,
    onInsertIntoDocument: (String) -> Unit,
    onDismiss: () -> Unit
) {
    val body: @Composable () -> Unit = {
        ConverterHashHexModalContent(
            activeDocument = activeDocument,
            onInsertIntoDocument = onInsertIntoDocument,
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
            Box(modifier = Modifier.fillMaxHeight(0.92f)) { body() }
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
                    .fillMaxHeight(0.86f)
            ) {
                body()
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun ConverterHashHexModalContent(
    activeDocument: EditorDocument?,
    onInsertIntoDocument: (String) -> Unit,
    onDismiss: () -> Unit
) {
    val context = LocalContext.current
    var selectedTab by remember { mutableIntStateOf(0) }
    val initialSource = remember(activeDocument?.id) {
        val doc = activeDocument
        when {
            doc == null -> ""
            doc.selectedText.isNotEmpty() -> doc.selectedText
            else -> doc.content.take(32_768)
        }
    }
    var inputSample by remember { mutableStateOf(initialSource) }
    var convertedOutput by remember {
        mutableStateOf(NotepadPlusPlusToolsEngine.convertTimestampOrDate(initialSource))
    }
    var hexSelectionOnly by remember { mutableStateOf(false) }

    fun copyToClipboard(label: String, text: String) {
        val cm = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return
        cm.setPrimaryClip(ClipData.newPlainText(label, text))
    }

    val hashes = remember(inputSample) {
        NotepadPlusPlusToolsEngine.computeHashes(inputSample)
    }

    val hexDump = remember(activeDocument, hexSelectionOnly) {
        val doc = activeDocument ?: return@remember ""
        val raw = if (hexSelectionOnly && doc.selectedText.isNotEmpty()) {
            doc.selectedText
        } else {
            LineEnding.applyLineEnding(doc.content, doc.lineEnding)
        }
        NotepadPlusPlusToolsEngine.formatHexDump(doc.encoding.encodeBytes(raw))
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(
                text = stringResource(R.string.converter_modal_title),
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
                text = { Text(stringResource(R.string.tab_hashes_converters)) }
            )
            Tab(
                selected = selectedTab == 1,
                onClick = { selectedTab = 1 },
                text = { Text(stringResource(R.string.tab_hex_inspector)) }
            )
        }

        if (selectedTab == 0) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = inputSample,
                    onValueChange = { inputSample = it },
                    label = { Text("Input (${hashes.byteCount} UTF-8 bytes)") },
                    textStyle = MaterialTheme.typography.bodySmall.copy(
                        fontFamily = JetBrainsMonoFontFamily,
                        fontSize = 12.sp
                    ),
                    maxLines = 4,
                    modifier = Modifier.fillMaxWidth()
                )

                Surface(
                    shape = RoundedCornerShape(10.dp),
                    color = MaterialTheme.colorScheme.surfaceContainerLow,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(
                        modifier = Modifier.padding(10.dp),
                        verticalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        HashDigestRow("MD5", hashes.md5, onCopy = { copyToClipboard("MD5", hashes.md5) }, onInsert = { onInsertIntoDocument(hashes.md5) })
                        HashDigestRow("SHA-1", hashes.sha1, onCopy = { copyToClipboard("SHA-1", hashes.sha1) }, onInsert = { onInsertIntoDocument(hashes.sha1) })
                        HashDigestRow("SHA-256", hashes.sha256, onCopy = { copyToClipboard("SHA-256", hashes.sha256) }, onInsert = { onInsertIntoDocument(hashes.sha256) })
                        HashDigestRow("SHA-512", hashes.sha512, onCopy = { copyToClipboard("SHA-512", hashes.sha512) }, onInsert = { onInsertIntoDocument(hashes.sha512) })
                    }
                }

                FlowRow(
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.convertTimestampOrDate(inputSample) }) {
                        Text("Epoch ↔ ISO-8601", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.convertNumberBase(inputSample) }) {
                        Text("DEC / HEX / BIN", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.asciiToHex(inputSample) }) {
                        Text("ASCII → Hex", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.hexToAscii(inputSample) }) {
                        Text("Hex → ASCII", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.minifyJson(inputSample) }) {
                        Text("JSON Minify", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.minifyXml(inputSample) }) {
                        Text("XML Minify", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.jsonEscape(inputSample) }) {
                        Text("JSON Escape", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.jsonUnescape(inputSample) }) {
                        Text("JSON Unescape", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.htmlEntitiesEncode(inputSample) }) {
                        Text("HTML Encode", fontSize = 11.5.sp)
                    }
                    OutlinedButton(onClick = { convertedOutput = NotepadPlusPlusToolsEngine.htmlEntitiesDecode(inputSample) }) {
                        Text("HTML Decode", fontSize = 11.5.sp)
                    }
                }

                OutlinedTextField(
                    value = convertedOutput,
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("Output") },
                    textStyle = MaterialTheme.typography.bodySmall.copy(
                        fontFamily = JetBrainsMonoFontFamily,
                        fontSize = 12.sp
                    ),
                    maxLines = 6,
                    modifier = Modifier.fillMaxWidth()
                )

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.End
                ) {
                    OutlinedButton(
                        onClick = { copyToClipboard("Converted", convertedOutput) },
                        enabled = convertedOutput.isNotEmpty()
                    ) {
                        Icon(Icons.Default.ContentCopy, contentDescription = null, modifier = Modifier.size(16.dp))
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(stringResource(R.string.action_copy))
                    }
                    Spacer(modifier = Modifier.width(8.dp))
                    Button(
                        onClick = { onInsertIntoDocument(convertedOutput) },
                        enabled = convertedOutput.isNotEmpty()
                    ) {
                        Text(stringResource(R.string.action_insert_into_doc))
                    }
                }
            }
        } else {
            Column(
                modifier = Modifier.fillMaxSize(),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    FilterChip(
                        selected = hexSelectionOnly,
                        onClick = { hexSelectionOnly = !hexSelectionOnly },
                        label = { Text(stringResource(R.string.opt_selection_only)) }
                    )
                    OutlinedButton(onClick = { copyToClipboard("HexDump", hexDump) }) {
                        Icon(Icons.Default.ContentCopy, contentDescription = null, modifier = Modifier.size(16.dp))
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(stringResource(R.string.action_copy))
                    }
                }

                Surface(
                    shape = RoundedCornerShape(8.dp),
                    color = MaterialTheme.colorScheme.surfaceContainerLowest,
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f)
                        .border(1.dp, MaterialTheme.colorScheme.outlineVariant, RoundedCornerShape(8.dp))
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .verticalScroll(rememberScrollState())
                            .horizontalScroll(rememberScrollState())
                            .padding(10.dp)
                    ) {
                        Text(
                            text = hexDump,
                            fontFamily = JetBrainsMonoFontFamily,
                            fontSize = 11.5.sp
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun HashDigestRow(
    label: String,
    value: String,
    onCopy: () -> Unit,
    onInsert: () -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            text = label,
            fontFamily = JetBrainsMonoFontFamily,
            fontWeight = FontWeight.Bold,
            fontSize = 11.sp,
            modifier = Modifier.width(58.dp)
        )
        Text(
            text = value,
            fontFamily = JetBrainsMonoFontFamily,
            fontSize = 11.sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f)
        )
        TextButton(onClick = onCopy) {
            Text(stringResource(R.string.action_copy), fontSize = 11.sp)
        }
        TextButton(onClick = onInsert) {
            Text("+", fontWeight = FontWeight.Bold)
        }
    }
}
