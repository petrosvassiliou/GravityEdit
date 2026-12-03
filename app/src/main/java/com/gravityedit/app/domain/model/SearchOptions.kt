package com.gravityedit.app.domain.model

import androidx.compose.runtime.Immutable

@Immutable
data class SearchOptions(
    val query: String = "",
    val replacement: String = "",
    val caseSensitive: Boolean = false,
    val matchEntireWords: Boolean = false,
    val grepRegex: Boolean = true,
    val wrapAround: Boolean = true,
    val searchInSelectionOnly: Boolean = false,
    val multiLine: Boolean = true,
    val dotMatchesAll: Boolean = false,
    val fileFilter: String = "*.ps1;*.psm1;*.psd1;*.json;*.txt;*.md;*.xml"
)

@Immutable
data class CaptureGroupMatch(
    val groupIndex: Int,
    val groupName: String?,
    val value: String,
    val range: IntRange
)

@Immutable
data class SearchMatch(
    val matchIndex: Int,
    val range: IntRange,
    val matchedText: String,
    val lineNumber: Int,
    val columnNumber: Int,
    val linePreview: String,
    val captureGroups: List<CaptureGroupMatch> = emptyList()
)

@Immutable
data class MultiFileSearchMatch(
    val uriString: String,
    val fileName: String,
    val relativePath: String,
    val matches: List<SearchMatch>
) {
    val totalMatches: Int get() = matches.size
}

@Immutable
data class PatternPlaygroundEvaluation(
    val isValidRegex: Boolean,
    val errorMessage: String? = null,
    val matches: List<SearchMatch> = emptyList(),
    val replacementPreview: String = "",
    val executionTimeMicros: Long = 0L
)

@Immutable
data class MultiFileReplaceLineChange(
    val lineNumber: Int,
    val beforeLine: String,
    val afterLine: String
)

@Immutable
data class MultiFileReplacePreviewItem(
    val uriString: String,
    val fileName: String,
    val relativePath: String,
    val replacementCount: Int,
    val lineChanges: List<MultiFileReplaceLineChange>,
    val isSelected: Boolean = true
)

@Immutable
data class OpenDocumentSearchGroup(
    val documentId: String,
    val documentTitle: String,
    val uriString: String? = null,
    val isReadOnly: Boolean = false,
    val matches: List<SearchMatch>
) {
    val totalMatches: Int get() = matches.size
}

enum class MacroQuickOperation(val displayTitle: String) {
    DUPLICATE_LINE("Duplicate Current Line"),
    DELETE_LINE("Delete Current Line"),
    MOVE_LINE_UP("Move Line Up"),
    MOVE_LINE_DOWN("Move Line Down"),
    JOIN_LINES("Join Lines"),
    TOGGLE_COMMENT("Toggle Line Comment"),
    INDENT_SELECTION("Indent Line / Selection"),
    OUTDENT_SELECTION("Outdent Line / Selection"),
    TRIM_TRAILING_WHITESPACE("Trim Trailing Whitespace"),
    TRIM_LEADING_WHITESPACE("Trim Leading Whitespace"),
    TRIM_BOTH_WHITESPACE("Trim Leading & Trailing Whitespace"),
    REMOVE_EMPTY_LINES("Remove Empty Lines"),
    REMOVE_BLANK_LINES("Remove Blank / Whitespace Lines"),
    EOL_TO_SPACE("EOL to Space"),
    COLLAPSE_BLANK_AND_EOL("Remove Unnecessary Blank & EOL"),
    SORT_ASCENDING("Sort Lines Ascending"),
    SORT_DESCENDING("Sort Lines Descending"),
    SORT_NATURAL_ASCENDING("Sort Lines Naturally (A → Z)"),
    SORT_NATURAL_DESCENDING("Sort Lines Naturally (Z → A)"),
    DEDUPLICATE_LINES("Deduplicate Lines"),
    UPPERCASE("UPPERCASE"),
    LOWERCASE("lowercase"),
    TITLE_CASE("Title Case"),
    INVERT_CASE("iNVERT cASE"),
    DELETE_BOOKMARKED_LINES("Delete Bookmarked Lines"),
    KEEP_ONLY_BOOKMARKED_LINES("Keep Only Bookmarked Lines"),
    INVERT_BOOKMARKS("Invert Bookmarks"),
    CLEAR_BOOKMARKS("Clear All Bookmarks"),
    ADVANCE_NEXT_LINE("Move Cursor to Next Line")
}

@Immutable
data class MacroAction(
    val id: String = java.util.UUID.randomUUID().toString(),
    val quickOperation: MacroQuickOperation? = null,
    val replaceOptions: SearchOptions? = null,
    val bookmarkMatchOptions: SearchOptions? = null,
    val factorySteps: List<TextFactoryStep>? = null,
    val summaryLabel: String
) {
    companion object {
        fun operation(op: MacroQuickOperation) = MacroAction(
            quickOperation = op,
            summaryLabel = op.displayTitle
        )

        fun replaceAll(options: SearchOptions) = MacroAction(
            replaceOptions = options,
            summaryLabel = "Replace All \"${options.query}\" → \"${options.replacement}\""
        )

        fun bookmarkMatching(options: SearchOptions) = MacroAction(
            bookmarkMatchOptions = options,
            summaryLabel = "Bookmark Lines Matching \"${options.query}\""
        )

        fun pipeline(steps: List<TextFactoryStep>, label: String = "Text Factory Pipeline") = MacroAction(
            factorySteps = steps,
            summaryLabel = label
        )
    }
}

@Immutable
data class RecordedMacro(
    val id: String = java.util.UUID.randomUUID().toString(),
    val name: String,
    val actions: List<MacroAction>,
    val isBuiltIn: Boolean = false
)

@Immutable
data class DocumentHashDigest(
    val byteCount: Int,
    val md5: String,
    val sha1: String,
    val sha256: String,
    val sha512: String
)
