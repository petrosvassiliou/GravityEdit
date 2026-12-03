package com.gravityedit.app.domain.model

import androidx.compose.runtime.Immutable
import java.nio.charset.Charset
import java.util.UUID

enum class SyntaxLanguage(
    val displayName: String,
    val extensions: List<String>,
    val singleLineCommentPrefix: String?
) {
    PLAIN_TEXT("Plain Text", listOf("txt", "text", "log", "csv", "ini", "conf"), "#"),
    LOG_FILE("Log File", listOf("log", "out", "err", "trace"), "#"),
    MARKDOWN("Markdown", listOf("md", "markdown"), null),
    INI_CONFIG("INI / Config / TOML", listOf("ini", "conf", "cfg", "toml", "properties"), "#"),
    JSON("JSON", listOf("json", "jsonc"), "//"),
    YAML("YAML", listOf("yaml", "yml"), "#"),
    XML("XML", listOf("xml", "xsd", "svg", "plist", "csproj", "props"), null),
    HTML_CSS("HTML / CSS", listOf("html", "htm", "css"), null),
    SQL("SQL", listOf("sql"), "--"),
    JAVASCRIPT("JavaScript / TypeScript", listOf("js", "mjs", "cjs", "ts", "tsx", "jsx"), "//"),
    PYTHON("Python", listOf("py", "pyw"), "#"),
    C_FAMILY("C / C++ / C#", listOf("c", "h", "cpp", "hpp", "cc", "cs"), "//"),
    SWIFT("Swift", listOf("swift"), "//"),
    KOTLIN("Kotlin", listOf("kt", "kts"), "//"),
    SHELL_BASH("Shell / Bash", listOf("sh", "bash", "zsh", "env"), "#"),
    POWERSHELL("PowerShell", listOf("ps1", "psm1", "psd1"), "#");

    companion object {
        fun fromFileName(fileName: String): SyntaxLanguage {
            val ext = fileName.substringAfterLast('.', "").lowercase()
            if (ext.isEmpty()) return PLAIN_TEXT
            return entries.firstOrNull { it != PLAIN_TEXT && ext in it.extensions } ?: PLAIN_TEXT
        }
    }
}

enum class DocumentEncoding(
    val displayName: String,
    val charsetName: String,
    val hasBom: Boolean = false
) {
    UTF_8("UTF-8", "UTF-8", hasBom = false),
    UTF_8_BOM("UTF-8 BOM", "UTF-8", hasBom = true),
    UTF_16LE("UTF-16LE", "UTF-16LE", hasBom = true),
    UTF_16BE("UTF-16BE", "UTF-16BE", hasBom = true),
    ISO_8859_1("ISO-8859-1", "ISO-8859-1", hasBom = false),
    WINDOWS_1252("Windows-1252", "windows-1252", hasBom = false);

    fun resolveCharset(): Charset = runCatching { Charset.forName(charsetName) }.getOrDefault(Charsets.UTF_8)

    fun encodeBytes(text: String): ByteArray {
        val body = text.toByteArray(resolveCharset())
        return when (this) {
            UTF_8_BOM -> byteArrayOf(0xEF.toByte(), 0xBB.toByte(), 0xBF.toByte()) + body
            UTF_16LE -> byteArrayOf(0xFF.toByte(), 0xFE.toByte()) + body
            UTF_16BE -> byteArrayOf(0xFE.toByte(), 0xFF.toByte()) + body
            else -> body
        }
    }
}

enum class TokenHighlightStyle(val styleNumber: Int, val defaultName: String) {
    STYLE_1(1, "Style 1 (Amber)"),
    STYLE_2(2, "Style 2 (Cyan)"),
    STYLE_3(3, "Style 3 (Green)"),
    STYLE_4(4, "Style 4 (Magenta)"),
    STYLE_5(5, "Style 5 (Orange)")
}

enum class TabColorTag {
    NONE,
    RED,
    ORANGE,
    YELLOW,
    GREEN,
    BLUE,
    PURPLE
}

enum class LineEnding(
    val displayName: String,
    val sequence: String,
    val badge: String
) {
    LF("Unix / Googlebook OS (LF)", "\n", "LF"),
    CRLF("Windows (CRLF)", "\r\n", "CRLF"),
    CR("Classic Mac (CR)", "\r", "CR");

    companion object {
        fun detect(rawText: String): LineEnding {
            val crlfIndex = rawText.indexOf("\r\n")
            if (crlfIndex >= 0) return CRLF
            val crIndex = rawText.indexOf('\r')
            if (crIndex >= 0) return CR
            return LF
        }

        fun normalizeToLf(rawText: String): String {
            return rawText.replace("\r\n", "\n").replace('\r', '\n')
        }

        fun applyLineEnding(normalizedText: String, target: LineEnding): String {
            val lfText = normalizeToLf(normalizedText)
            return when (target) {
                LF -> lfText
                CRLF -> lfText.replace("\n", "\r\n")
                CR -> lfText.replace("\n", "\r")
            }
        }
    }
}

enum class SplitViewMode {
    NONE,
    HORIZONTAL,
    VERTICAL
}

enum class WorkspaceToolPanel {
    DISK_BROWSER,
    OPEN_DOCUMENTS,
    TEXT_FACTORY,
    FIND_REPLACE,
    DIFF_TOOL,
    CLIPPINGS,
    SCRATCHPAD,
    SETTINGS
}

@Immutable
data class EditorSnapshot(
    val content: String,
    val selectionStart: Int,
    val selectionEnd: Int,
    val timestamp: Long = System.currentTimeMillis()
)

enum class FoldKind {
    FUNCTION,
    FILTER,
    WORKFLOW,
    CLASS,
    REGION,
    COMMENT_BLOCK,
    BLOCK
}

@Immutable
data class FoldRegion(
    val id: String,
    val startLine: Int,
    val endLine: Int,
    val label: String,
    val kind: FoldKind
) {
    val lineSpan: Int get() = (endLine - startLine).coerceAtLeast(1)
}

enum class SymbolKind(val badge: String) {
    FUNCTION("fn"),
    FILTER("flt"),
    WORKFLOW("wf"),
    CLASS("cls"),
    CONFIGURATION("cfg"),
    SCRIPTBLOCK("\$sb"),
    PARAM_BLOCK("prm"),
    PIPELINE_BLOCK("pipe"),
    SECTION("#sec"),
    REGION("#reg"),
    CONFIG_VARS("var"),
    DATA_TABLE("tbl"),
    CONTROL_BLOCK("blk");

    val isCallableCommand: Boolean
        get() = this == FUNCTION || this == FILTER || this == WORKFLOW || this == CONFIGURATION
}

@Immutable
data class AstSymbol(
    val name: String,
    val kind: SymbolKind,
    val lineIndex: Int,
    val lineNumber: Int,
    val signature: String,
    val parameters: List<String> = emptyList()
)

@Immutable
data class SelectionStats(
    val hasSelection: Boolean,
    val charCount: Int,
    val wordCount: Int,
    val lineCount: Int
)

@Immutable
data class DiskBrowserNode(
    val uriString: String,
    val name: String,
    val isDirectory: Boolean,
    val depth: Int = 0,
    val isExpanded: Boolean = false,
    val sizeBytes: Long = 0L,
    val lastModified: Long = 0L,
    val children: List<DiskBrowserNode> = emptyList()
)

@Immutable
data class RemoteFileLocation(
    val host: String,
    val port: Int = 22,
    val username: String,
    val remotePath: String,
    val privateKeyPem: String? = null
) {
    val displayBadge: String
        get() {
            val portPart = if (port == 22) "" else ":$port"
            return "sftp://$username@$host$portPart$remotePath"
        }
}

@Immutable
data class EditorDocument(
    val id: String = UUID.randomUUID().toString(),
    val title: String,
    val savedTitle: String = title,
    val uriString: String? = null,
    val remoteLocation: RemoteFileLocation? = null,
    val content: String = "",
    val savedContent: String = "",
    val isScratchpad: Boolean = false,
    val language: SyntaxLanguage = SyntaxLanguage.PLAIN_TEXT,
    val encoding: DocumentEncoding = DocumentEncoding.UTF_8,
    val lineEnding: LineEnding = LineEnding.LF,
    val selectionStart: Int = 0,
    val selectionEnd: Int = 0,
    val scrollLineIndex: Int = 0,
    val foldedStartLines: Set<Int> = emptySet(),
    val bookmarkedLines: Set<Int> = emptySet(),
    val isLiveTailing: Boolean = false,
    val lastKnownDiskModified: Long = 0L,
    val isReadOnly: Boolean = false,
    val isPinned: Boolean = false,
    val tabColorTag: TabColorTag = TabColorTag.NONE,
    val styledTokens: Map<TokenHighlightStyle, Set<String>> = emptyMap(),
    val undoStack: List<EditorSnapshot> = emptyList(),
    val redoStack: List<EditorSnapshot> = emptyList()
) {
    val isLargeFileMode: Boolean
        get() = content.length >= LARGE_FILE_THRESHOLD_CHARS

    fun markToken(token: String, style: TokenHighlightStyle): EditorDocument {
        val cleaned = token.trim('\r', '\n')
        if (cleaned.isEmpty()) return this
        val updated = LinkedHashMap<TokenHighlightStyle, Set<String>>()
        for ((existingStyle, bucket) in styledTokens) {
            val filtered = bucket - cleaned
            if (filtered.isNotEmpty()) {
                updated[existingStyle] = filtered
            }
        }
        updated[style] = (updated[style] ?: emptySet()) + cleaned
        return copy(styledTokens = updated)
    }

    fun clearStyledTokens(style: TokenHighlightStyle? = null): EditorDocument {
        return if (style != null) {
            copy(styledTokens = styledTokens - style)
        } else {
            copy(styledTokens = emptyMap())
        }
    }

    val totalStyledTokenCount: Int
        get() = styledTokens.values.sumOf { it.size }

    fun toggleBookmark(oneBasedLine: Int): EditorDocument {
        val clamped = oneBasedLine.coerceIn(1, lineCount.coerceAtLeast(1))
        val updated = if (clamped in bookmarkedLines) {
            bookmarkedLines - clamped
        } else {
            bookmarkedLines + clamped
        }
        return copy(bookmarkedLines = updated)
    }

    fun nextBookmarkedLine(afterOneBasedLine: Int, wrap: Boolean = true): Int? {
        val sorted = bookmarkedLines.filter { it in 1..lineCount }.sorted()
        if (sorted.isEmpty()) return null
        return sorted.firstOrNull { it > afterOneBasedLine } ?: if (wrap) sorted.first() else null
    }

    fun previousBookmarkedLine(beforeOneBasedLine: Int, wrap: Boolean = true): Int? {
        val sorted = bookmarkedLines.filter { it in 1..lineCount }.sorted()
        if (sorted.isEmpty()) return null
        return sorted.lastOrNull { it < beforeOneBasedLine } ?: if (wrap) sorted.last() else null
    }
    val isDirty: Boolean
        get() = !isScratchpad && (content != savedContent || (uriString != null && title != savedTitle))

    val lines: List<String> by lazy(LazyThreadSafetyMode.PUBLICATION) {
        if (content.isEmpty()) listOf("") else content.split('\n')
    }

    private val cachedMetrics: Pair<Int, Int> by lazy(LazyThreadSafetyMode.PUBLICATION) {
        if (content.isEmpty()) {
            1 to 0
        } else {
            var ln = 1
            var words = 0
            var inWord = false
            for (i in content.indices) {
                val ch = content[i]
                if (ch == '\n') {
                    ln++
                    inWord = false
                } else if (ch.isWhitespace()) {
                    inWord = false
                } else if (!inWord) {
                    inWord = true
                    words++
                }
            }
            ln to words
        }
    }

    val lineCount: Int
        get() = cachedMetrics.first

    val charCount: Int
        get() = content.length

    val wordCount: Int
        get() = cachedMetrics.second

    val safeSelectionStart: Int
        get() = minOf(selectionStart, selectionEnd).coerceIn(0, content.length)

    val safeSelectionEnd: Int
        get() = maxOf(selectionStart, selectionEnd).coerceIn(0, content.length)

    val selectedText: String
        get() = if (safeSelectionStart < safeSelectionEnd) {
            content.substring(safeSelectionStart, safeSelectionEnd)
        } else {
            ""
        }

    fun cursorLineAndColumn(): Pair<Int, Int> {
        if (selectionEnd <= 0 || content.isEmpty()) return 1 to 1
        val cursorOffset = selectionEnd.coerceIn(0, content.length)
        var line = 1
        var lastLineStart = 0
        for (i in 0 until cursorOffset) {
            if (content[i] == '\n') {
                line++
                lastLineStart = i + 1
            }
        }
        val column = (cursorOffset - lastLineStart) + 1
        return line to column
    }

    fun selectionStats(): SelectionStats {
        val start = safeSelectionStart
        val end = safeSelectionEnd
        if (start >= end) {
            return SelectionStats(
                hasSelection = false,
                charCount = 0,
                wordCount = 0,
                lineCount = 0
            )
        }
        val sub = content.substring(start, end)
        val words = WORD_REGEX.findAll(sub).count()
        val linesCount = sub.count { it == '\n' } + 1
        return SelectionStats(
            hasSelection = true,
            charCount = sub.length,
            wordCount = words,
            lineCount = linesCount
        )
    }

    fun lineOffsetRange(lineIndex: Int): IntRange {
        val docLines = lines
        if (docLines.isEmpty()) return 0..0
        val clamped = lineIndex.coerceIn(0, docLines.lastIndex)
        var startOffset = 0
        for (i in 0 until clamped) {
            startOffset += docLines[i].length + 1
        }
        val endOffset = (startOffset + docLines[clamped].length).coerceAtMost(content.length)
        return startOffset..endOffset
    }

    fun lineIndexForOffset(offset: Int): Int {
        val clamped = offset.coerceIn(0, content.length)
        var lineIdx = 0
        for (i in 0 until clamped) {
            if (content[i] == '\n') lineIdx++
        }
        return lineIdx
    }

    companion object {
        const val LARGE_FILE_THRESHOLD_CHARS: Int = 262_144
        private val WORD_REGEX = Regex("""\S+""")

        fun normalizedRenamedTitle(currentTitle: String, userInput: String): String {
            val trimmed = userInput.trim()
            if (trimmed.isEmpty()) return currentTitle
            val curDot = currentTitle.lastIndexOf('.')
            val curExt = if (curDot > 0) currentTitle.substring(curDot + 1) else ""
            val newDot = trimmed.lastIndexOf('.')
            val newExt = if (newDot > 0) trimmed.substring(newDot + 1) else ""
            return if (newExt.isEmpty() && curExt.isNotEmpty()) {
                "$trimmed.$curExt"
            } else {
                trimmed
            }
        }

        fun titleSynchronizedWithLanguage(currentTitle: String, language: SyntaxLanguage): String {
            val trimmed = currentTitle.trim()
            val primaryExt = language.extensions.firstOrNull() ?: "txt"
            if (trimmed.isEmpty()) return "Untitled.$primaryExt"
            val dotIdx = trimmed.lastIndexOf('.')
            val curExt = if (dotIdx > 0) trimmed.substring(dotIdx + 1).lowercase() else ""
            if (curExt.isNotEmpty() && language.extensions.any { it.equals(curExt, ignoreCase = true) }) {
                return trimmed
            }
            val stem = if (dotIdx > 0) trimmed.substring(0, dotIdx).trim() else trimmed
            val safeStem = stem.ifEmpty { trimmed }
            return "$safeStem.$primaryExt"
        }
    }
}
