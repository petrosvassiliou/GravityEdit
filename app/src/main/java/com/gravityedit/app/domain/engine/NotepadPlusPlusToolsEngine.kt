package com.gravityedit.app.domain.engine

import com.gravityedit.app.domain.model.CaseTransformMode
import com.gravityedit.app.domain.model.DocumentHashDigest
import com.gravityedit.app.domain.model.DuplicateLineMode
import com.gravityedit.app.domain.model.EditorDocument
import com.gravityedit.app.domain.model.LineEnding
import com.gravityedit.app.domain.model.MacroAction
import com.gravityedit.app.domain.model.MacroQuickOperation
import com.gravityedit.app.domain.model.RecordedMacro
import com.gravityedit.app.domain.model.SearchOptions
import com.gravityedit.app.domain.model.SortDirection
import java.math.BigInteger
import java.security.MessageDigest
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.util.Locale
import kotlin.math.abs

object NotepadPlusPlusToolsEngine {

    // =========================================================================
    // 1. CRYPTOGRAPHIC HASHES (MD5 / SHA-1 / SHA-256 / SHA-512)
    // =========================================================================

    fun computeHashes(text: String): DocumentHashDigest =
        computeHashes(text.toByteArray(Charsets.UTF_8))

    fun computeHashes(bytes: ByteArray): DocumentHashDigest {
        fun digestHex(algorithm: String): String {
            val digest = MessageDigest.getInstance(algorithm).digest(bytes)
            val sb = StringBuilder(digest.size * 2)
            for (b in digest) {
                sb.append(String.format(Locale.US, "%02x", b.toInt() and 0xFF))
            }
            return sb.toString()
        }
        return DocumentHashDigest(
            byteCount = bytes.size,
            md5 = digestHex("MD5"),
            sha1 = digestHex("SHA-1"),
            sha256 = digestHex("SHA-256"),
            sha512 = digestHex("SHA-512")
        )
    }

    // =========================================================================
    // 2. UNIX EPOCH <-> ISO-8601 DATE/TIME CONVERTER
    // =========================================================================

    private val NUMERIC_EPOCH_REGEX = Regex("""^[+-]?\d+(\.\d+)?$""")
    private val LOCAL_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS z", Locale.US)

    fun convertTimestampOrDate(
        rawInput: String,
        zoneId: ZoneId = ZoneId.systemDefault()
    ): String {
        val trimmed = rawInput.trim()
        if (trimmed.isEmpty()) return ""

        if (NUMERIC_EPOCH_REGEX.matches(trimmed)) {
            val numeric = trimmed.toDoubleOrNull()
            if (numeric != null) {
                val isMillis = abs(numeric) >= 100_000_000_000.0
                val epochMillis = if (isMillis) numeric.toLong() else (numeric * 1_000.0).toLong()
                val instant = Instant.ofEpochMilli(epochMillis)
                val epochSec = instant.epochSecond
                return listOf(
                    "ISO-8601 (UTC):   ${DateTimeFormatter.ISO_INSTANT.format(instant)}",
                    "Local Date/Time:  ${LOCAL_FMT.format(instant.atZone(zoneId))}",
                    "Epoch (seconds):  $epochSec",
                    "Epoch (millis):   ${instant.toEpochMilli()}"
                ).joinToString("\n")
            }
        }

        val parsed = parseFlexibleInstant(trimmed, zoneId) ?: return trimmed
        return listOf(
            "Epoch (seconds):  ${parsed.epochSecond}",
            "Epoch (millis):   ${parsed.toEpochMilli()}",
            "ISO-8601 (UTC):   ${DateTimeFormatter.ISO_INSTANT.format(parsed)}",
            "Local Date/Time:  ${LOCAL_FMT.format(parsed.atZone(zoneId))}"
        ).joinToString("\n")
    }

    private fun parseFlexibleInstant(text: String, defaultZone: ZoneId): Instant? {
        runCatching { return Instant.parse(text) }
        runCatching { return DateTimeFormatter.ISO_OFFSET_DATE_TIME.parse(text, Instant::from) }
        val localPatterns = listOf(
            "yyyy-MM-dd HH:mm:ss.SSS",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ss"
        )
        for (pattern in localPatterns) {
            val fmt = DateTimeFormatter.ofPattern(pattern, Locale.US)
            val dt = runCatching { LocalDateTime.parse(text, fmt) }.getOrNull()
            if (dt != null) return dt.atZone(defaultZone).toInstant()
        }
        val d = runCatching { LocalDate.parse(text, DateTimeFormatter.ISO_LOCAL_DATE) }.getOrNull()
        if (d != null) return d.atStartOfDay(ZoneOffset.UTC).toInstant()
        return null
    }

    // =========================================================================
    // 3. ASCII <-> HEX & NUMBER BASE CONVERTERS
    // =========================================================================

    fun asciiToHex(
        text: String,
        uppercase: Boolean = true,
        separator: String = " "
    ): String {
        val fmt = if (uppercase) "%02X" else "%02x"
        return text.toByteArray(Charsets.UTF_8)
            .joinToString(separator) { b -> String.format(Locale.US, fmt, b.toInt() and 0xFF) }
    }

    fun hexToAscii(hexInput: String): String {
        var cleaned = hexInput
            .replace("0x", "", ignoreCase = true)
            .replace(Regex("[^0-9A-Fa-f]"), "")
        if (cleaned.isEmpty()) return ""
        if (cleaned.length % 2 != 0) cleaned = "0$cleaned"
        val out = ByteArray(cleaned.length / 2)
        var i = 0
        while (i < cleaned.length) {
            out[i / 2] = cleaned.substring(i, i + 2).toInt(16).toByte()
            i += 2
        }
        return String(out, Charsets.UTF_8)
    }

    fun convertNumberBase(rawInput: String): String {
        val cleaned = rawInput.trim().replace("_", "")
        if (cleaned.isEmpty()) return ""
        val lower = cleaned.lowercase(Locale.US)
        val parsed: BigInteger? = runCatching {
            when {
                lower.startsWith("0x") -> BigInteger(lower.substring(2), 16)
                lower.startsWith("0b") -> BigInteger(lower.substring(2), 2)
                lower.startsWith("0o") -> BigInteger(lower.substring(2), 8)
                lower.all { it.isDigit() || it == '+' || it == '-' } -> BigInteger(lower, 10)
                else -> BigInteger(lower, 16)
            }
        }.getOrNull()

        if (parsed == null) return rawInput
        val nonNeg = if (parsed.signum() < 0) parsed.and(BigInteger("FFFFFFFFFFFFFFFF", 16)) else parsed
        val rawBin = nonNeg.toString(2)
        val padLen = ((rawBin.length + 3) / 4) * 4
        val groupedBin = rawBin.padStart(padLen, '0').chunked(4).joinToString(" ")
        return listOf(
            "DEC: ${parsed.toString(10)}",
            "HEX: 0x${nonNeg.toString(16).uppercase(Locale.US)}",
            "BIN: 0b$groupedBin",
            "OCT: 0o${nonNeg.toString(8)}"
        ).joinToString("\n")
    }

    // =========================================================================
    // 4. JSON / XML MINIFY, JSON ESCAPE/UNESCAPE & HTML ENTITIES
    // =========================================================================

    fun minifyJson(text: String): String {
        val trimmed = text.trim()
        if (trimmed.isEmpty()) return text
        val sb = StringBuilder(trimmed.length)
        var inString = false
        var i = 0
        while (i < trimmed.length) {
            val ch = trimmed[i]
            if (inString) {
                sb.append(ch)
                if (ch == '\\' && i + 1 < trimmed.length) {
                    sb.append(trimmed[i + 1])
                    i += 2
                    continue
                }
                if (ch == '"') inString = false
            } else {
                if (ch == '"') {
                    inString = true
                    sb.append(ch)
                } else if (!ch.isWhitespace()) {
                    sb.append(ch)
                }
            }
            i++
        }
        return sb.toString()
    }

    fun minifyXml(text: String): String {
        val normalized = LineEnding.normalizeToLf(text).trim()
        if (normalized.isEmpty()) return text
        return normalized
            .replace(Regex(">\\s+<"), "><")
            .split('\n')
            .joinToString("") { it.trim() }
    }

    fun jsonEscape(text: String): String {
        val sb = StringBuilder(text.length + 8)
        for (ch in text) {
            when (ch) {
                '"' -> sb.append("\\\"")
                '\\' -> sb.append("\\\\")
                '\b' -> sb.append("\\b")
                '\u000C' -> sb.append("\\f")
                '\n' -> sb.append("\\n")
                '\r' -> sb.append("\\r")
                '\t' -> sb.append("\\t")
                else -> {
                    if (ch.code in 0x00..0x1F) {
                        sb.append(String.format(Locale.US, "\\u%04X", ch.code))
                    } else {
                        sb.append(ch)
                    }
                }
            }
        }
        return sb.toString()
    }

    fun jsonUnescape(text: String): String {
        var working = text.trim()
        if (working.length >= 2 && working.startsWith('"') && working.endsWith('"')) {
            working = working.substring(1, working.length - 1)
        }
        val sb = StringBuilder(working.length)
        var i = 0
        while (i < working.length) {
            val ch = working[i]
            if (ch == '\\' && i + 1 < working.length) {
                when (val next = working[i + 1]) {
                    '"' -> { sb.append('"'); i += 2 }
                    '\\' -> { sb.append('\\'); i += 2 }
                    '/' -> { sb.append('/'); i += 2 }
                    'b' -> { sb.append('\b'); i += 2 }
                    'f' -> { sb.append('\u000C'); i += 2 }
                    'n' -> { sb.append('\n'); i += 2 }
                    'r' -> { sb.append('\r'); i += 2 }
                    't' -> { sb.append('\t'); i += 2 }
                    'u' -> {
                        if (i + 6 <= working.length) {
                            val code = working.substring(i + 2, i + 6).toIntOrNull(16)
                            if (code != null) {
                                sb.append(code.toChar())
                                i += 6
                                continue
                            }
                        }
                        sb.append(ch)
                        i++
                    }
                    else -> { sb.append(next); i += 2 }
                }
            } else {
                sb.append(ch)
                i++
            }
        }
        return sb.toString()
    }

    fun htmlEntitiesEncode(text: String): String = buildString(text.length) {
        for (ch in text) {
            when (ch) {
                '&' -> append("&amp;")
                '<' -> append("&lt;")
                '>' -> append("&gt;")
                '"' -> append("&quot;")
                '\'' -> append("&#39;")
                else -> append(ch)
            }
        }
    }

    fun htmlEntitiesDecode(text: String): String =
        text.replace("&lt;", "<")
            .replace("&gt;", ">")
            .replace("&quot;", "\"")
            .replace("&#39;", "'")
            .replace("&apos;", "'")
            .replace("&nbsp;", " ")
            .replace("&amp;", "&")

    // =========================================================================
    // 5. 16-BYTE HEX / BYTE INSPECTOR (HEX DUMP)
    // =========================================================================

    fun formatHexDump(
        bytes: ByteArray,
        maxBytes: Int = 65_536
    ): String {
        val bom = when {
            bytes.size >= 3 &&
                (bytes[0].toInt() and 0xFF) == 0xEF &&
                (bytes[1].toInt() and 0xFF) == 0xBB &&
                (bytes[2].toInt() and 0xFF) == 0xBF -> "UTF-8 BOM (EF BB BF)"
            bytes.size >= 2 &&
                (bytes[0].toInt() and 0xFF) == 0xFF &&
                (bytes[1].toInt() and 0xFF) == 0xFE -> "UTF-16LE BOM (FF FE)"
            bytes.size >= 2 &&
                (bytes[0].toInt() and 0xFF) == 0xFE &&
                (bytes[1].toInt() and 0xFF) == 0xFF -> "UTF-16BE BOM (FE FF)"
            else -> "None"
        }

        val inspectedCount = minOf(bytes.size, maxBytes.coerceAtLeast(16))
        val lines = ArrayList<String>((inspectedCount / 16) + 4)
        var header = "Bytes: ${bytes.size}  |  BOM: $bom"
        if (bytes.size > inspectedCount) {
            header += "  |  Showing first $inspectedCount bytes"
        }
        lines.add(header)
        lines.add("Offset    00 01 02 03 04 05 06 07  08 09 0A 0B 0C 0D 0E 0F  |ASCII           |")
        lines.add("-".repeat(78))

        if (inspectedCount == 0) {
            lines.add("00000000                                                    |                |")
            return lines.joinToString("\n")
        }

        var offset = 0
        while (offset < inspectedCount) {
            val rowEnd = minOf(offset + 16, inspectedCount)
            val leftHex = ArrayList<String>(8)
            val rightHex = ArrayList<String>(8)
            val ascii = StringBuilder(16)

            for (idx in 0 until (rowEnd - offset)) {
                val b = bytes[offset + idx].toInt() and 0xFF
                val hex = String.format(Locale.US, "%02X", b)
                if (idx < 8) leftHex.add(hex) else rightHex.add(hex)
                if (b in 0x20..0x7E) ascii.append(b.toChar()) else ascii.append('.')
            }
            while (leftHex.size < 8) leftHex.add("  ")
            while (rightHex.size < 8) rightHex.add("  ")
            while (ascii.length < 16) ascii.append(' ')

            lines.add(
                String.format(
                    Locale.US,
                    "%08X  %s  %s  |%s|",
                    offset,
                    leftHex.joinToString(" "),
                    rightHex.joinToString(" "),
                    ascii.toString()
                )
            )
            offset += 16
        }
        return lines.joinToString("\n")
    }

    // =========================================================================
    // 6. NOTEPAD++ MACRO REPLAY ENGINE & STARTER MACROS
    // =========================================================================

    val builtInMacros: List<RecordedMacro> = listOf(
        RecordedMacro(
            id = "macro-extract-error-warn-lines",
            name = "Filter Error & Warning Log Lines",
            actions = listOf(
                MacroAction.operation(MacroQuickOperation.TRIM_TRAILING_WHITESPACE),
                MacroAction.bookmarkMatching(
                    SearchOptions(
                        query = """\b(ERROR|WARN|WARNING|FATAL|CRITICAL)\b""",
                        caseSensitive = false,
                        grepRegex = true
                    )
                ),
                MacroAction.operation(MacroQuickOperation.KEEP_ONLY_BOOKMARKED_LINES),
                MacroAction.operation(MacroQuickOperation.CLEAR_BOOKMARKS)
            ),
            isBuiltIn = true
        ),
        RecordedMacro(
            id = "macro-clean-dedup-natural-sort",
            name = "Trim, Remove Blank Lines, Deduplicate & Natural Sort",
            actions = listOf(
                MacroAction.operation(MacroQuickOperation.TRIM_BOTH_WHITESPACE),
                MacroAction.operation(MacroQuickOperation.REMOVE_BLANK_LINES),
                MacroAction.operation(MacroQuickOperation.DEDUPLICATE_LINES),
                MacroAction.operation(MacroQuickOperation.SORT_NATURAL_ASCENDING)
            ),
            isBuiltIn = true
        ),
        RecordedMacro(
            id = "macro-normalize-csv-whitespace",
            name = "Normalize Delimited Columns & Trim Lines",
            actions = listOf(
                MacroAction.replaceAll(
                    SearchOptions(
                        query = """[ \t]*,[ \t]*""",
                        replacement = ", ",
                        grepRegex = true
                    )
                ),
                MacroAction.operation(MacroQuickOperation.TRIM_TRAILING_WHITESPACE),
                MacroAction.operation(MacroQuickOperation.REMOVE_EMPTY_LINES)
            ),
            isBuiltIn = true
        )
    )

    fun replayMacro(
        macro: RecordedMacro,
        document: EditorDocument,
        repeatCount: Int = 1,
        untilEndOfFile: Boolean = false,
        tabWidth: Int = 4
    ): Pair<EditorDocument, Int> {
        if (document.isReadOnly || macro.actions.isEmpty()) {
            return document to 0
        }

        var doc = document
        val maxIterations = if (untilEndOfFile) {
            (doc.lineCount + 8).coerceIn(1, 2_000)
        } else {
            repeatCount.coerceIn(1, 2_000)
        }

        var executed = 0
        repeat(maxIterations) {
            val beforeContent = doc.content
            val beforeStart = doc.selectionStart
            val beforeEnd = doc.selectionEnd
            val beforeBookmarks = doc.bookmarkedLines

            for (action in macro.actions) {
                doc = applySingleAction(action, doc, tabWidth.coerceAtLeast(1))
            }
            executed++

            if (untilEndOfFile) {
                val unchanged = doc.content == beforeContent &&
                    doc.selectionStart == beforeStart &&
                    doc.selectionEnd == beforeEnd &&
                    doc.bookmarkedLines == beforeBookmarks
                if (unchanged || doc.safeSelectionEnd >= doc.content.length) {
                    return doc to executed
                }
            }
        }
        return doc to executed
    }

    private fun applySingleAction(
        action: MacroAction,
        doc: EditorDocument,
        tabWidth: Int
    ): EditorDocument {
        action.quickOperation?.let { op ->
            return applyQuickOperation(op, doc, tabWidth)
        }
        action.replaceOptions?.let { replaceOpts ->
            val (updated, count) = FindReplaceEngine.replaceAll(
                doc.content,
                replaceOpts.copy(searchInSelectionOnly = false)
            )
            return if (count > 0) clampSelection(doc.copy(content = updated)) else doc
        }
        action.bookmarkMatchOptions?.let { bmOpts ->
            val matched = TextTransformEngine.bookmarkLinesMatching(doc.content, bmOpts)
            return doc.copy(bookmarkedLines = doc.bookmarkedLines + matched)
        }
        action.factorySteps?.takeIf { it.isNotEmpty() }?.let { steps ->
            val res = TextTransformEngine.executePipelineSync(doc.content, steps)
            return clampSelection(
                doc.copy(
                    content = res.transformedText,
                    lineEnding = res.targetLineEnding ?: doc.lineEnding
                )
            )
        }
        return doc
    }

    private fun applyQuickOperation(
        op: MacroQuickOperation,
        doc: EditorDocument,
        tabWidth: Int
    ): EditorDocument {
        val selStart = doc.safeSelectionStart
        val selEnd = doc.safeSelectionEnd

        return when (op) {
            MacroQuickOperation.DUPLICATE_LINE -> {
                val lineIdx = doc.lineIndexForOffset(selStart)
                val lines = doc.lines.toMutableList()
                if (lineIdx !in lines.indices) return doc
                lines.add(lineIdx + 1, lines[lineIdx])
                val updated = doc.copy(content = lines.joinToString("\n"))
                val nextStart = updated.lineOffsetRange((lineIdx + 1).coerceAtMost(updated.lineCount - 1)).first
                updated.copy(selectionStart = nextStart, selectionEnd = nextStart)
            }

            MacroQuickOperation.DELETE_LINE -> {
                val lineIdx = doc.lineIndexForOffset(selStart)
                val lines = doc.lines.toMutableList()
                if (lines.size <= 1) {
                    doc.copy(content = "", selectionStart = 0, selectionEnd = 0)
                } else {
                    lines.removeAt(lineIdx.coerceIn(0, lines.lastIndex))
                    val updated = doc.copy(content = lines.joinToString("\n"))
                    val nextStart = updated.lineOffsetRange(lineIdx.coerceAtMost(updated.lineCount - 1)).first
                    updated.copy(selectionStart = nextStart, selectionEnd = nextStart)
                }
            }

            MacroQuickOperation.MOVE_LINE_UP -> {
                val (text, s, e) = TextTransformEngine.moveLines(doc.content, selStart, selEnd, moveUp = true)
                doc.copy(content = text, selectionStart = s, selectionEnd = e)
            }

            MacroQuickOperation.MOVE_LINE_DOWN -> {
                val (text, s, e) = TextTransformEngine.moveLines(doc.content, selStart, selEnd, moveUp = false)
                doc.copy(content = text, selectionStart = s, selectionEnd = e)
            }

            MacroQuickOperation.JOIN_LINES -> {
                if (selEnd > selStart) {
                    val joined = TextTransformEngine.joinLines(doc.selectedText)
                    val newText = doc.content.substring(0, selStart) + joined + doc.content.substring(selEnd)
                    doc.copy(content = newText, selectionStart = selStart, selectionEnd = selStart + joined.length)
                } else {
                    val lineIdx = doc.lineIndexForOffset(selStart)
                    val lines = doc.lines.toMutableList()
                    if (lineIdx + 1 >= lines.size) return doc
                    lines[lineIdx] = TextTransformEngine.joinLines(lines[lineIdx] + "\n" + lines[lineIdx + 1])
                    lines.removeAt(lineIdx + 1)
                    clampSelection(doc.copy(content = lines.joinToString("\n")))
                }
            }

            MacroQuickOperation.TOGGLE_COMMENT -> {
                val prefix = doc.language.singleLineCommentPrefix ?: "#"
                val lineIdx = doc.lineIndexForOffset(selStart)
                val lines = doc.lines.toMutableList()
                if (lineIdx !in lines.indices) return doc
                val trimmed = lines[lineIdx].trim()
                lines[lineIdx] = if (trimmed.startsWith(prefix)) {
                    lines[lineIdx].replaceFirst("$prefix ", "").let {
                        if (it == lines[lineIdx]) lines[lineIdx].replaceFirst(prefix, "") else it
                    }
                } else {
                    "$prefix ${lines[lineIdx]}"
                }
                clampSelection(doc.copy(content = lines.joinToString("\n")))
            }

            MacroQuickOperation.INDENT_SELECTION -> {
                val pad = " ".repeat(tabWidth)
                val lineIdx = doc.lineIndexForOffset(selStart)
                val lines = doc.lines.toMutableList()
                if (lineIdx !in lines.indices) return doc
                lines[lineIdx] = pad + lines[lineIdx]
                clampSelection(doc.copy(content = lines.joinToString("\n")))
            }

            MacroQuickOperation.OUTDENT_SELECTION -> {
                val lineIdx = doc.lineIndexForOffset(selStart)
                val lines = doc.lines.toMutableList()
                if (lineIdx !in lines.indices) return doc
                var line = lines[lineIdx]
                if (line.startsWith('\t')) {
                    line = line.substring(1)
                } else {
                    var removed = 0
                    while (removed < tabWidth && line.startsWith(' ')) {
                        line = line.substring(1)
                        removed++
                    }
                }
                lines[lineIdx] = line
                clampSelection(doc.copy(content = lines.joinToString("\n")))
            }

            MacroQuickOperation.TRIM_TRAILING_WHITESPACE ->
                clampSelection(doc.copy(content = TextTransformEngine.stripTrailingWhitespace(doc.content)))

            MacroQuickOperation.TRIM_LEADING_WHITESPACE ->
                clampSelection(doc.copy(content = TextTransformEngine.trimLeadingWhitespace(doc.content)))

            MacroQuickOperation.TRIM_BOTH_WHITESPACE ->
                clampSelection(doc.copy(content = TextTransformEngine.trimLeadingAndTrailingWhitespace(doc.content)))

            MacroQuickOperation.REMOVE_EMPTY_LINES ->
                clampSelection(doc.copy(content = TextTransformEngine.removeEmptyLines(doc.content, includeWhitespaceOnly = false)))

            MacroQuickOperation.REMOVE_BLANK_LINES ->
                clampSelection(doc.copy(content = TextTransformEngine.removeEmptyLines(doc.content, includeWhitespaceOnly = true)))

            MacroQuickOperation.EOL_TO_SPACE ->
                clampSelection(doc.copy(content = TextTransformEngine.eolToSpace(doc.content)))

            MacroQuickOperation.COLLAPSE_BLANK_AND_EOL ->
                clampSelection(doc.copy(content = TextTransformEngine.removeUnnecessaryBlankAndEol(doc.content)))

            MacroQuickOperation.SORT_ASCENDING ->
                clampSelection(doc.copy(content = TextTransformEngine.sortLines(doc.content, SortDirection.ASCENDING, caseSensitive = false, numeric = false)))

            MacroQuickOperation.SORT_DESCENDING ->
                clampSelection(doc.copy(content = TextTransformEngine.sortLines(doc.content, SortDirection.DESCENDING, caseSensitive = false, numeric = false)))

            MacroQuickOperation.SORT_NATURAL_ASCENDING ->
                clampSelection(doc.copy(content = TextTransformEngine.sortLinesNatural(doc.content, ascending = true)))

            MacroQuickOperation.SORT_NATURAL_DESCENDING ->
                clampSelection(doc.copy(content = TextTransformEngine.sortLinesNatural(doc.content, ascending = false)))

            MacroQuickOperation.DEDUPLICATE_LINES ->
                clampSelection(
                    doc.copy(
                        content = TextTransformEngine.processDuplicateLines(
                            doc.content,
                            DuplicateLineMode.LEAVE_ONE,
                            caseSensitive = true,
                            ignoreLeadingWhitespace = false
                        ).first
                    )
                )

            MacroQuickOperation.UPPERCASE -> applyCaseTransform(CaseTransformMode.UPPERCASE, doc)
            MacroQuickOperation.LOWERCASE -> applyCaseTransform(CaseTransformMode.LOWERCASE, doc)
            MacroQuickOperation.TITLE_CASE -> applyCaseTransform(CaseTransformMode.TITLE_CASE, doc)
            MacroQuickOperation.INVERT_CASE -> applyCaseTransform(CaseTransformMode.INVERT_CASE, doc)

            MacroQuickOperation.DELETE_BOOKMARKED_LINES -> {
                val (updated, _) = TextTransformEngine.deleteBookmarkedLines(doc.content, doc.bookmarkedLines)
                clampSelection(doc.copy(content = updated, bookmarkedLines = emptySet()))
            }

            MacroQuickOperation.KEEP_ONLY_BOOKMARKED_LINES -> {
                if (doc.bookmarkedLines.isEmpty()) doc else {
                    val (updated, kept) = TextTransformEngine.keepOnlyBookmarkedLines(doc.content, doc.bookmarkedLines)
                    val newBm = if (kept > 0) (1..kept).toSet() else emptySet()
                    clampSelection(doc.copy(content = updated, bookmarkedLines = newBm))
                }
            }

            MacroQuickOperation.INVERT_BOOKMARKS ->
                doc.copy(bookmarkedLines = TextTransformEngine.invertBookmarks(doc.lineCount, doc.bookmarkedLines))

            MacroQuickOperation.CLEAR_BOOKMARKS ->
                doc.copy(bookmarkedLines = emptySet())

            MacroQuickOperation.ADVANCE_NEXT_LINE -> {
                val lineIdx = doc.lineIndexForOffset(selStart)
                if (lineIdx + 1 < doc.lineCount) {
                    val nextStart = doc.lineOffsetRange(lineIdx + 1).first
                    doc.copy(selectionStart = nextStart, selectionEnd = nextStart)
                } else {
                    val end = doc.content.length
                    doc.copy(selectionStart = end, selectionEnd = end)
                }
            }
        }
    }

    private fun applyCaseTransform(mode: CaseTransformMode, doc: EditorDocument): EditorDocument {
        val s = doc.safeSelectionStart
        val e = doc.safeSelectionEnd
        return if (s < e) {
            val transformed = TextTransformEngine.changeCase(doc.selectedText, mode)
            val updated = doc.content.substring(0, s) + transformed + doc.content.substring(e)
            doc.copy(content = updated, selectionStart = s, selectionEnd = s + transformed.length)
        } else {
            clampSelection(doc.copy(content = TextTransformEngine.changeCase(doc.content, mode)))
        }
    }

    private fun clampSelection(doc: EditorDocument): EditorDocument {
        val len = doc.content.length
        return doc.copy(
            selectionStart = doc.selectionStart.coerceIn(0, len),
            selectionEnd = doc.selectionEnd.coerceIn(0, len)
        )
    }
}
