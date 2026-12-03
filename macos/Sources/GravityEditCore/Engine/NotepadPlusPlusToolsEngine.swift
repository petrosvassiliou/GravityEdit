import CryptoKit
import Foundation

public enum NotepadPlusPlusToolsEngine {

    // MARK: - 1. Cryptographic Hashes (MD5 / SHA-1 / SHA-256 / SHA-512)

    public static func computeHashes(
        of text: String,
        encoding: DocumentEncoding = .utf8
    ) -> DocumentHashDigest {
        let data = Data(text.utf8)
        return computeHashes(data: data)
    }

    public static func computeHashes(data: Data) -> DocumentHashDigest {
        let md5 = Insecure.MD5.hash(data: data).map { String(format: "%02x", $0) }.joined()
        let sha1 = Insecure.SHA1.hash(data: data).map { String(format: "%02x", $0) }.joined()
        let sha256 = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        let sha512 = SHA512.hash(data: data).map { String(format: "%02x", $0) }.joined()
        return DocumentHashDigest(
            byteCount: data.count,
            md5: md5,
            sha1: sha1,
            sha256: sha256,
            sha512: sha512
        )
    }

    // MARK: - 2. Unix Epoch <-> ISO-8601 Date/Time Converter

    public static func convertTimestampOrDate(
        _ rawInput: String,
        timeZone: TimeZone = .current
    ) -> String {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let utcFormatter = ISO8601DateFormatter()
        utcFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        utcFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let localFormatter = DateFormatter()
        localFormatter.locale = Locale(identifier: "en_US_POSIX")
        localFormatter.timeZone = timeZone
        localFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS ZZZZ"

        // Case A: Numeric Unix Epoch (seconds or milliseconds)
        if let numericVal = Double(trimmed), trimmed.range(of: #"^[+-]?\d+(\.\d+)?$"#, options: .regularExpression) != nil {
            let isMilliseconds = abs(numericVal) >= 100_000_000_000
            let seconds = isMilliseconds ? (numericVal / 1_000.0) : numericVal
            let date = Date(timeIntervalSince1970: seconds)
            let epochSec = Int64(seconds.rounded(.towardZero))
            let epochMillis = Int64((seconds * 1_000.0).rounded())
            return [
                "ISO-8601 (UTC):   \(utcFormatter.string(from: date))",
                "Local Date/Time:  \(localFormatter.string(from: date))",
                "Epoch (seconds):  \(epochSec)",
                "Epoch (millis):   \(epochMillis)"
            ].joined(separator: "\n")
        }

        // Case B: ISO-8601 or common log date string -> Unix Epoch
        if let parsedDate = parseFlexibleDate(trimmed, defaultTimeZone: timeZone) {
            let seconds = parsedDate.timeIntervalSince1970
            let epochSec = Int64(seconds.rounded(.towardZero))
            let epochMillis = Int64((seconds * 1_000.0).rounded())
            return [
                "Epoch (seconds):  \(epochSec)",
                "Epoch (millis):   \(epochMillis)",
                "ISO-8601 (UTC):   \(utcFormatter.string(from: parsedDate))",
                "Local Date/Time:  \(localFormatter.string(from: parsedDate))"
            ].joined(separator: "\n")
        }

        return trimmed
    }

    private static func parseFlexibleDate(_ text: String, defaultTimeZone: TimeZone) -> Date? {
        let isoFrac = ISO8601DateFormatter()
        isoFrac.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = isoFrac.date(from: text) { return d }

        let isoPlain = ISO8601DateFormatter()
        isoPlain.formatOptions = [.withInternetDateTime]
        if let d = isoPlain.date(from: text) { return d }

        let patterns = [
            "yyyy-MM-dd HH:mm:ss.SSS",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd"
        ]
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = defaultTimeZone
        for pattern in patterns {
            df.dateFormat = pattern
            if let d = df.date(from: text) { return d }
        }
        return nil
    }

    // MARK: - 3. ASCII <-> Hex & Number Base Converters

    public static func asciiToHex(
        _ text: String,
        uppercase: Bool = true,
        separator: String = " "
    ) -> String {
        let fmt = uppercase ? "%02X" : "%02x"
        return Data(text.utf8).map { String(format: fmt, $0) }.joined(separator: separator)
    }

    public static func hexToAscii(_ hexInput: String) -> String {
        var cleaned = hexInput
            .replacingOccurrences(of: "0x", with: "", options: .caseInsensitive)
            .replacingOccurrences(of: #"[^0-9A-Fa-f]"#, with: "", options: .regularExpression)
        guard !cleaned.isEmpty else { return "" }
        if cleaned.count % 2 != 0 {
            cleaned = "0" + cleaned
        }
        var bytes: [UInt8] = []
        bytes.reserveCapacity(cleaned.count / 2)
        var idx = cleaned.startIndex
        while idx < cleaned.endIndex {
            let next = cleaned.index(idx, offsetBy: 2)
            if let byte = UInt8(cleaned[idx..<next], radix: 16) {
                bytes.append(byte)
            }
            idx = next
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    public static func convertNumberBase(_ rawInput: String) -> String {
        let cleaned = rawInput
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "_", with: "")
        guard !cleaned.isEmpty else { return "" }

        let lower = cleaned.lowercased()
        let parsedValue: UInt64?
        if lower.hasPrefix("0x") {
            parsedValue = UInt64(lower.dropFirst(2), radix: 16)
        } else if lower.hasPrefix("0b") {
            parsedValue = UInt64(lower.dropFirst(2), radix: 2)
        } else if lower.hasPrefix("0o") {
            parsedValue = UInt64(lower.dropFirst(2), radix: 8)
        } else if let u = UInt64(lower, radix: 10) {
            parsedValue = u
        } else if let s = Int64(lower, radix: 10) {
            parsedValue = UInt64(bitPattern: s)
        } else {
            parsedValue = UInt64(lower, radix: 16)
        }

        guard let value = parsedValue else { return rawInput }
        let decString = String(value, radix: 10)
        let hexString = "0x" + String(value, radix: 16).uppercased()
        let octString = "0o" + String(value, radix: 8)
        let rawBin = String(value, radix: 2)
        let paddedLen = ((rawBin.count + 3) / 4) * 4
        let paddedBin = String(repeating: "0", count: max(0, paddedLen - rawBin.count)) + rawBin
        var groupedBin: [String] = []
        var bIdx = paddedBin.startIndex
        while bIdx < paddedBin.endIndex {
            let next = paddedBin.index(bIdx, offsetBy: min(4, paddedBin.distance(from: bIdx, to: paddedBin.endIndex)))
            groupedBin.append(String(paddedBin[bIdx..<next]))
            bIdx = next
        }

        return [
            "DEC: \(decString)",
            "HEX: \(hexString)",
            "BIN: 0b\(groupedBin.joined(separator: " "))",
            "OCT: \(octString)"
        ].joined(separator: "\n")
    }

    // MARK: - 4. JSON / XML Minify, JSON Escape/Unescape & HTML Entities

    public static func minifyJSON(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return text }
        if let data = trimmed.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]),
           let compact = try? JSONSerialization.data(withJSONObject: obj, options: [.sortedKeys]),
           let str = String(data: compact, encoding: .utf8) {
            return str
        }
        return text
    }

    public static func minifyXML(_ text: String) -> String {
        let normalized = LineEnding.normalizeToLf(text).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return text }
        let collapsedBetweenTags = normalized.replacingOccurrences(
            of: #">\s+<"#,
            with: "><",
            options: .regularExpression
        )
        return collapsedBetweenTags
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined()
    }

    public static func jsonEscape(_ text: String) -> String {
        var out = ""
        out.reserveCapacity(text.count + 8)
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x22: out += "\\\""
            case 0x5C: out += "\\\\"
            case 0x08: out += "\\b"
            case 0x0C: out += "\\f"
            case 0x0A: out += "\\n"
            case 0x0D: out += "\\r"
            case 0x09: out += "\\t"
            case 0x00...0x1F:
                out += String(format: "\\u%04X", scalar.value)
            default:
                out.unicodeScalars.append(scalar)
            }
        }
        return out
    }

    public static func jsonUnescape(_ text: String) -> String {
        var candidate = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !(candidate.hasPrefix("\"") && candidate.hasSuffix("\"") && candidate.count >= 2) {
            candidate = "\"\(candidate)\""
        }
        if let data = candidate.data(using: .utf8),
           let decoded = try? JSONDecoder().decode(String.self, from: data) {
            return decoded
        }
        return text
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "\\r", with: "\r")
            .replacingOccurrences(of: "\\t", with: "\t")
            .replacingOccurrences(of: "\\\"", with: "\"")
            .replacingOccurrences(of: "\\\\", with: "\\")
    }

    public static func htmlEntitiesEncode(_ text: String) -> String {
        var out = ""
        out.reserveCapacity(text.count)
        for ch in text {
            switch ch {
            case "&": out += "&amp;"
            case "<": out += "&lt;"
            case ">": out += "&gt;"
            case "\"": out += "&quot;"
            case "'": out += "&#39;"
            default: out.append(ch)
            }
        }
        return out
    }

    public static func htmlEntitiesDecode(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
    }

    // MARK: - 5. 16-Byte Hex / Byte Inspector (Hex Dump)

    public static func formatHexDump(
        _ data: Data,
        maxBytes: Int = 65_536
    ) -> String {
        let bomDescription: String
        if data.starts(with: [0xEF, 0xBB, 0xBF]) {
            bomDescription = "UTF-8 BOM (EF BB BF)"
        } else if data.starts(with: [0xFF, 0xFE]) {
            bomDescription = "UTF-16LE BOM (FF FE)"
        } else if data.starts(with: [0xFE, 0xFF]) {
            bomDescription = "UTF-16BE BOM (FE FF)"
        } else {
            bomDescription = "None"
        }

        let inspectedCount = min(data.count, max(16, maxBytes))
        let slice = Array(data.prefix(inspectedCount))

        var lines: [String] = []
        lines.reserveCapacity((slice.count / 16) + 4)
        var header = "Bytes: \(data.count)  |  BOM: \(bomDescription)"
        if data.count > inspectedCount {
            header += "  |  Showing first \(inspectedCount) bytes"
        }
        lines.append(header)
        lines.append("Offset    00 01 02 03 04 05 06 07  08 09 0A 0B 0C 0D 0E 0F  |ASCII           |")
        lines.append(String(repeating: "-", count: 78))

        if slice.isEmpty {
            lines.append("00000000                                                    |                |")
            return lines.joined(separator: "\n")
        }

        var offset = 0
        while offset < slice.count {
            let rowEnd = min(offset + 16, slice.count)
            let rowBytes = slice[offset..<rowEnd]

            var leftHex: [String] = []
            var rightHex: [String] = []
            var asciiChars = ""
            for (idx, b) in rowBytes.enumerated() {
                let hex = String(format: "%02X", b)
                if idx < 8 {
                    leftHex.append(hex)
                } else {
                    rightHex.append(hex)
                }
                if b >= 0x20 && b <= 0x7E {
                    asciiChars.append(Character(UnicodeScalar(b)))
                } else {
                    asciiChars.append(".")
                }
            }
            while leftHex.count < 8 { leftHex.append("  ") }
            while rightHex.count < 8 { rightHex.append("  ") }
            if asciiChars.count < 16 {
                asciiChars += String(repeating: " ", count: 16 - asciiChars.count)
            }

            let rowLine = String(
                format: "%08X  %@  %@  |%@|",
                offset,
                leftHex.joined(separator: " "),
                rightHex.joined(separator: " "),
                asciiChars
            )
            lines.append(rowLine)
            offset += 16
        }

        return lines.joined(separator: "\n")
    }

    // MARK: - 6. Notepad++ Macro Replay Engine & Starter Macros

    public static let builtInMacros: [RecordedMacro] = [
        RecordedMacro(
            id: "macro-extract-error-warn-lines",
            name: "Filter Error & Warning Log Lines",
            actions: [
                .operation(.trimTrailingWhitespace),
                .bookmarkMatching(SearchOptions(query: #"\b(ERROR|WARN|WARNING|FATAL|CRITICAL)\b"#, caseSensitive: false, grepRegex: true)),
                .operation(.keepOnlyBookmarkedLines),
                .operation(.clearBookmarks)
            ],
            isBuiltIn: true
        ),
        RecordedMacro(
            id: "macro-clean-dedup-natural-sort",
            name: "Trim, Remove Blank Lines, Deduplicate & Natural Sort",
            actions: [
                .operation(.trimBothWhitespace),
                .operation(.removeBlankLines),
                .operation(.deduplicateLines),
                .operation(.sortNaturalAscending)
            ],
            isBuiltIn: true
        ),
        RecordedMacro(
            id: "macro-normalize-csv-whitespace",
            name: "Normalize Delimited Columns & Trim Lines",
            actions: [
                .replaceAll(SearchOptions(query: #"[ \t]*,[ \t]*"#, replacement: ", ", grepRegex: true)),
                .operation(.trimTrailingWhitespace),
                .operation(.removeEmptyLines)
            ],
            isBuiltIn: true
        )
    ]

    public static func replayMacro(
        _ macro: RecordedMacro,
        on document: EditorDocument,
        repeatCount: Int = 1,
        untilEndOfFile: Bool = false,
        tabWidth: Int = 4
    ) -> (updatedDocument: EditorDocument, iterationsExecuted: Int) {
        guard !document.isReadOnly, !macro.actions.isEmpty else {
            return (document, 0)
        }

        var doc = document
        let maxIterations = untilEndOfFile
            ? min(max(1, doc.lineCount + 8), 2_000)
            : min(max(1, repeatCount), 2_000)

        var executed = 0
        for _ in 0..<maxIterations {
            let beforeContent = doc.content
            let beforeStart = doc.selectionStart
            let beforeEnd = doc.selectionEnd
            let beforeBookmarks = doc.bookmarkedLines

            for action in macro.actions {
                applySingleAction(action, to: &doc, tabWidth: max(1, tabWidth))
            }
            executed += 1

            if untilEndOfFile {
                let nsLen = (doc.content as NSString).length
                let unchanged = (doc.content == beforeContent
                    && doc.selectionStart == beforeStart
                    && doc.selectionEnd == beforeEnd
                    && doc.bookmarkedLines == beforeBookmarks)
                if unchanged || doc.safeSelectionEnd >= nsLen {
                    break
                }
            }
        }

        return (doc, executed)
    }

    private static func applySingleAction(
        _ action: MacroAction,
        to doc: inout EditorDocument,
        tabWidth: Int
    ) {
        if let op = action.quickOperation {
            applyQuickOperation(op, to: &doc, tabWidth: tabWidth)
            return
        }

        if let replaceOpts = action.replaceOptions {
            var opts = replaceOpts
            opts.searchInSelectionOnly = false
            if case .success(let rep) = FindReplaceEngine.replaceAllMatches(in: doc.content, options: opts),
               rep.replacedCount > 0 {
                doc.content = rep.updatedText
                clampSelection(&doc)
            }
            return
        }

        if let bookmarkOpts = action.bookmarkMatchOptions {
            let matched = TextTransformEngine.bookmarkLinesMatching(doc.content, options: bookmarkOpts)
            doc.bookmarkedLines.formUnion(matched)
            return
        }

        if let steps = action.factorySteps, !steps.isEmpty {
            let res = TextTransformEngine.executePipeline(
                inputText: doc.content,
                steps: steps,
                documentLanguage: doc.language
            )
            doc.content = res.transformedText
            if let targetLE = res.targetLineEnding {
                doc.lineEnding = targetLE
            }
            clampSelection(&doc)
        }
    }

    private static func applyQuickOperation(
        _ op: MacroQuickOperation,
        to doc: inout EditorDocument,
        tabWidth: Int
    ) {
        let selRange = NSRange(
            location: doc.safeSelectionStart,
            length: max(0, doc.safeSelectionEnd - doc.safeSelectionStart)
        )

        switch op {
        case .duplicateLine:
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            var lines = doc.lines
            guard lineIdx < lines.count else { return }
            let copy = lines[lineIdx]
            lines.insert(copy, at: lineIdx + 1)
            doc.content = lines.joined(separator: "\n")
            let nextRange = doc.nsRangeForLineIndex(min(lineIdx + 1, doc.lineCount - 1))
            doc.selectionStart = nextRange.location
            doc.selectionEnd = nextRange.location

        case .deleteLine:
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            var lines = doc.lines
            guard !lines.isEmpty else { return }
            if lines.count == 1 {
                doc.content = ""
                doc.selectionStart = 0
                doc.selectionEnd = 0
            } else {
                lines.remove(at: min(lineIdx, lines.count - 1))
                doc.content = lines.joined(separator: "\n")
                let targetIdx = min(lineIdx, doc.lineCount - 1)
                let nextRange = doc.nsRangeForLineIndex(targetIdx)
                doc.selectionStart = nextRange.location
                doc.selectionEnd = nextRange.location
            }

        case .moveLineUp:
            let moved = TextTransformEngine.moveLines(doc.content, selectionRange: selRange, moveUp: true)
            doc.content = moved.updatedText
            doc.selectionStart = moved.newSelection.location
            doc.selectionEnd = NSMaxRange(moved.newSelection)

        case .moveLineDown:
            let moved = TextTransformEngine.moveLines(doc.content, selectionRange: selRange, moveUp: false)
            doc.content = moved.updatedText
            doc.selectionStart = moved.newSelection.location
            doc.selectionEnd = NSMaxRange(moved.newSelection)

        case .joinLines:
            if selRange.length > 0 {
                let ns = doc.content as NSString
                let sub = ns.substring(with: selRange)
                let joined = TextTransformEngine.joinLines(sub)
                doc.content = ns.replacingCharacters(in: selRange, with: joined)
                doc.selectionStart = selRange.location
                doc.selectionEnd = selRange.location + (joined as NSString).length
            } else {
                let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
                var lines = doc.lines
                guard lineIdx + 1 < lines.count else { return }
                let merged = TextTransformEngine.joinLines(lines[lineIdx] + "\n" + lines[lineIdx + 1])
                lines[lineIdx] = merged
                lines.remove(at: lineIdx + 1)
                doc.content = lines.joined(separator: "\n")
                clampSelection(&doc)
            }

        case .toggleComment:
            let prefix = doc.language.singleLineCommentPrefix ?? "#"
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            var lines = doc.lines
            guard lineIdx < lines.count else { return }
            let trimmed = lines[lineIdx].trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix(prefix) {
                if let r = lines[lineIdx].range(of: prefix + " ") {
                    lines[lineIdx].removeSubrange(r)
                } else if let r = lines[lineIdx].range(of: prefix) {
                    lines[lineIdx].removeSubrange(r)
                }
            } else {
                lines[lineIdx] = "\(prefix) " + lines[lineIdx]
            }
            doc.content = lines.joined(separator: "\n")
            clampSelection(&doc)

        case .indentSelection:
            let pad = String(repeating: " ", count: tabWidth)
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            var lines = doc.lines
            guard lineIdx < lines.count else { return }
            lines[lineIdx] = pad + lines[lineIdx]
            doc.content = lines.joined(separator: "\n")
            clampSelection(&doc)

        case .outdentSelection:
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            var lines = doc.lines
            guard lineIdx < lines.count else { return }
            var line = lines[lineIdx]
            if line.hasPrefix("\t") {
                line.removeFirst()
            } else {
                var removed = 0
                while removed < tabWidth && line.first == " " {
                    line.removeFirst()
                    removed += 1
                }
            }
            lines[lineIdx] = line
            doc.content = lines.joined(separator: "\n")
            clampSelection(&doc)

        case .trimTrailingWhitespace:
            doc.content = TextTransformEngine.stripTrailingWhitespace(doc.content)
            clampSelection(&doc)

        case .trimLeadingWhitespace:
            doc.content = TextTransformEngine.trimLeadingWhitespace(doc.content)
            clampSelection(&doc)

        case .trimBothWhitespace:
            doc.content = TextTransformEngine.trimLeadingAndTrailingWhitespace(doc.content)
            clampSelection(&doc)

        case .removeEmptyLines:
            doc.content = TextTransformEngine.removeEmptyLines(doc.content, includeWhitespaceOnly: false)
            clampSelection(&doc)

        case .removeBlankLines:
            doc.content = TextTransformEngine.removeEmptyLines(doc.content, includeWhitespaceOnly: true)
            clampSelection(&doc)

        case .eolToSpace:
            doc.content = TextTransformEngine.eolToSpace(doc.content)
            clampSelection(&doc)

        case .collapseBlankAndEol:
            doc.content = TextTransformEngine.removeUnnecessaryBlankAndEol(doc.content)
            clampSelection(&doc)

        case .sortAscending:
            doc.content = TextTransformEngine.sortLines(doc.content, direction: .ascending, caseSensitive: false, numeric: false)
            clampSelection(&doc)

        case .sortDescending:
            doc.content = TextTransformEngine.sortLines(doc.content, direction: .descending, caseSensitive: false, numeric: false)
            clampSelection(&doc)

        case .sortNaturalAscending:
            doc.content = TextTransformEngine.sortLinesNatural(doc.content, ascending: true)
            clampSelection(&doc)

        case .sortNaturalDescending:
            doc.content = TextTransformEngine.sortLinesNatural(doc.content, ascending: false)
            clampSelection(&doc)

        case .deduplicateLines:
            doc.content = TextTransformEngine.processDuplicateLines(
                doc.content,
                mode: .leaveOne,
                caseSensitive: true,
                ignoreLeadingWhitespace: false
            ).remainingText
            clampSelection(&doc)

        case .upperCase:
            applyCaseTransform(.uppercase, to: &doc)

        case .lowerCase:
            applyCaseTransform(.lowercase, to: &doc)

        case .titleCase:
            applyCaseTransform(.titleCase, to: &doc)

        case .invertCase:
            applyCaseTransform(.invertCase, to: &doc)

        case .deleteBookmarkedLines:
            let res = TextTransformEngine.deleteBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
            doc.content = res.updatedText
            doc.bookmarkedLines.removeAll()
            clampSelection(&doc)

        case .keepOnlyBookmarkedLines:
            guard !doc.bookmarkedLines.isEmpty else { return }
            let res = TextTransformEngine.keepOnlyBookmarkedLines(doc.content, bookmarkedLines: doc.bookmarkedLines)
            doc.content = res.updatedText
            doc.bookmarkedLines = Set(1...max(1, res.keptCount))
            clampSelection(&doc)

        case .invertBookmarks:
            doc.bookmarkedLines = TextTransformEngine.invertBookmarks(
                lineCount: doc.lineCount,
                bookmarkedLines: doc.bookmarkedLines
            )

        case .clearBookmarks:
            doc.bookmarkedLines.removeAll()

        case .advanceNextLine:
            let lineIdx = doc.lineIndexForUTF16Offset(doc.safeSelectionStart)
            if lineIdx + 1 < doc.lineCount {
                let nextRange = doc.nsRangeForLineIndex(lineIdx + 1)
                doc.selectionStart = nextRange.location
                doc.selectionEnd = nextRange.location
            } else {
                let len = (doc.content as NSString).length
                doc.selectionStart = len
                doc.selectionEnd = len
            }
        }
    }

    private static func applyCaseTransform(_ mode: CaseTransformMode, to doc: inout EditorDocument) {
        let start = doc.safeSelectionStart
        let end = doc.safeSelectionEnd
        if start < end {
            let ns = doc.content as NSString
            let range = NSRange(location: start, length: end - start)
            let transformed = TextTransformEngine.changeCase(ns.substring(with: range), mode: mode)
            doc.content = ns.replacingCharacters(in: range, with: transformed)
            doc.selectionStart = start
            doc.selectionEnd = start + (transformed as NSString).length
        } else {
            doc.content = TextTransformEngine.changeCase(doc.content, mode: mode)
            clampSelection(&doc)
        }
    }

    private static func clampSelection(_ doc: inout EditorDocument) {
        let len = (doc.content as NSString).length
        doc.selectionStart = min(max(0, doc.selectionStart), len)
        doc.selectionEnd = min(max(0, doc.selectionEnd), len)
    }
}
