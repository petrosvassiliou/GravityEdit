import AppKit
import GravityEditCore
import SwiftUI

// MARK: - Custom AppKit NSTextView with Page Guides, Current-Line Highlight, Invisibles & Auto-Indent

public final class GravityCodeTextView: NSTextView {
    /// Finite upper bound (`1.0e7 < 2^24`) per Apple TextKit 1 documentation so CoreGraphics & CALayer
    /// tile backing stores never overflow IEEE-754 Float32 (`DBL_MAX` causes blank layer rendering).
    public static let maxLayoutDimension: CGFloat = 10_000_000

    public var strongTextStorage: NSTextStorage?
    public var syntaxColors: EditorSyntaxColors = .tahoeMidnight
    public var drawPageGuides: Bool = true
    public var drawCurrentLine: Bool = true
    public var drawInvisibles: Bool = false
    public var configuredTabWidth: Int = 4
    public var onTriggerCompletion: (() -> Void)?
    public var onAcceptCompletionKey: (() -> Bool)?
    public var onMoveCompletionSelection: ((Int) -> Bool)?
    public var onDismissCompletion: (() -> Void)?
    public var onFocusGained: (() -> Void)?

    public override func becomeFirstResponder() -> Bool {
        let ok = super.becomeFirstResponder()
        if ok { onFocusGained?() }
        return ok
    }

    public override func mouseDown(with event: NSEvent) {
        onFocusGained?()
        onDismissCompletion?()
        super.mouseDown(with: event)
    }

    public override func keyDown(with event: NSEvent) {
        let keyCode = event.keyCode
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        // Option+Space (49) or F5 (96): manually trigger PowerShell completion
        if (keyCode == 49 && flags == .option) || keyCode == 96 {
            onTriggerCompletion?()
            return
        }

        // Escape (53): dismiss completion if open
        if keyCode == 53 {
            onDismissCompletion?()
        }

        // Up (126) / Down (125) arrow navigation when completion list is open
        if keyCode == 125, flags.isEmpty, onMoveCompletionSelection?(1) == true {
            return
        }
        if keyCode == 126, flags.isEmpty, onMoveCompletionSelection?(-1) == true {
            return
        }

        // Tab (48) or Return (36) when completion popup has active item
        if keyCode == 48 && flags.isEmpty {
            if onAcceptCompletionKey?() == true {
                return
            }
            let spaces = String(repeating: " ", count: max(1, configuredTabWidth))
            insertText(spaces, replacementRange: selectedRange())
            return
        }

        // Smart auto-indent on Return (36)
        if keyCode == 36 && flags.isEmpty {
            if onAcceptCompletionKey?() == true {
                return
            }
            let ns = string as NSString
            let sel = selectedRange()
            let lineRange = ns.lineRange(for: NSRange(location: sel.location, length: 0))
            let linePrefixLen = max(0, sel.location - lineRange.location)
            let beforeCursor = ns.substring(with: NSRange(location: lineRange.location, length: linePrefixLen))
            let leadingWS = String(beforeCursor.prefix(while: { $0 == " " || $0 == "\t" }))
            let trimmedBefore = beforeCursor.trimmingCharacters(in: .whitespaces)
            let extraIndent = (trimmedBefore.hasSuffix("{") || trimmedBefore.hasSuffix("("))
                ? String(repeating: " ", count: max(1, configuredTabWidth))
                : ""
            insertText("\n" + leadingWS + extraIndent, replacementRange: sel)
            return
        }

        super.keyDown(with: event)
    }

    public override func insertText(_ insertString: Any, replacementRange: NSRange) {
        let ranges = selectedRanges.map(\.rangeValue)
        if ranges.count > 1, let str = (insertString as? String) ?? (insertString as? NSAttributedString)?.string {
            let sortedDescending = ranges.sorted { $0.location > $1.location }
            if shouldChangeText(inRanges: ranges as [NSValue], replacementStrings: Array(repeating: str, count: ranges.count)) {
                textStorage?.beginEditing()
                for r in sortedDescending {
                    textStorage?.replaceCharacters(in: r, with: str)
                }
                textStorage?.endEditing()
                didChangeText()
                // Advance multi-cursors cleanly across lines
                let strLen = (str as NSString).length
                var cumulativeDelta = 0
                var newRanges: [NSValue] = []
                for r in ranges.sorted(by: { $0.location < $1.location }) {
                    let newLoc = r.location + cumulativeDelta + strLen
                    newRanges.append(NSValue(range: NSRange(location: newLoc, length: 0)))
                    cumulativeDelta += strLen - r.length
                }
                setSelectedRanges(newRanges, affinity: .downstream, stillSelecting: false)
                return
            }
        }
        super.insertText(insertString, replacementRange: replacementRange)
    }

    public override func deleteBackward(_ sender: Any?) {
        let ranges = selectedRanges.map(\.rangeValue)
        if ranges.count > 1 {
            let nsLen = (string as NSString).length
            let deleteRanges: [NSRange] = ranges.compactMap { r in
                if r.length > 0 { return r }
                if r.location > 0 && r.location <= nsLen {
                    return NSRange(location: r.location - 1, length: 1)
                }
                return nil
            }
            if !deleteRanges.isEmpty,
               shouldChangeText(inRanges: deleteRanges as [NSValue], replacementStrings: Array(repeating: "", count: deleteRanges.count)) {
                textStorage?.beginEditing()
                for r in deleteRanges.sorted(by: { $0.location > $1.location }) {
                    textStorage?.replaceCharacters(in: r, with: "")
                }
                textStorage?.endEditing()
                didChangeText()
                var cumulativeRemoved = 0
                var newRanges: [NSValue] = []
                for r in deleteRanges.sorted(by: { $0.location < $1.location }) {
                    let newLoc = max(0, r.location - cumulativeRemoved)
                    newRanges.append(NSValue(range: NSRange(location: newLoc, length: 0)))
                    cumulativeRemoved += r.length
                }
                setSelectedRanges(newRanges, affinity: .downstream, stillSelecting: false)
                return
            }
        }
        super.deleteBackward(sender)
    }

    public override func drawBackground(in rect: NSRect) {
        super.drawBackground(in: rect)

        guard let lm = layoutManager, let tc = textContainer else { return }

        // 1. Current line highlight
        if drawCurrentLine {
            let ns = string as NSString
            let selLoc = min(selectedRange().location, ns.length)
            var lineRect: NSRect
            if ns.length == 0 {
                lineRect = NSRect(x: 0, y: 0, width: bounds.width, height: (font?.pointSize ?? 13.5) * 1.45)
            } else if selLoc == ns.length && ns.character(at: ns.length - 1) == 10 && !lm.extraLineFragmentRect.isEmpty {
                lineRect = lm.extraLineFragmentRect
            } else {
                let lineCharRange = ns.lineRange(for: NSRange(location: selLoc, length: 0))
                let glyphRange = lm.glyphRange(forCharacterRange: lineCharRange, actualCharacterRange: nil)
                lineRect = lm.boundingRect(forGlyphRange: glyphRange, in: tc)
            }
            if lineRect.height < 14 {
                lineRect.size.height = (font?.pointSize ?? 13.5) * 1.45
            }
            let highlightRect = NSRect(
                x: bounds.minX,
                y: lineRect.minY + textContainerOrigin.y,
                width: bounds.width,
                height: lineRect.height
            )
            if highlightRect.intersects(rect) {
                syntaxColors.currentLineHighlight.setFill()
                highlightRect.fill()
            }
        }

        // 2. 80-col & 120-col Page Guide hairlines
        if drawPageGuides, let editorFont = font {
            let charWidth = ("M" as NSString).size(withAttributes: [.font: editorFont]).width
            let originX = textContainerOrigin.x + textContainerInset.width + tc.lineFragmentPadding
            syntaxColors.pageGuideHairline.setStroke()

            for col in [80, 120] {
                let x = round(originX + CGFloat(col) * charWidth) + 0.5
                if x >= rect.minX - 2 && x <= rect.maxX + 2 {
                    let path = NSBezierPath()
                    path.lineWidth = 1.0
                    path.move(to: NSPoint(x: x, y: rect.minY))
                    path.line(to: NSPoint(x: x, y: rect.maxY))
                    path.stroke()
                }
            }
        }
    }

    public override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard drawInvisibles,
              let lm = layoutManager,
              let tc = textContainer,
              let editorFont = font else {
            return
        }

        let visibleGlyphs = lm.glyphRange(forBoundingRect: dirtyRect, in: tc)
        let charRange = lm.characterRange(forGlyphRange: visibleGlyphs, actualGlyphRange: nil)
        let ns = string as NSString
        let maxEnd = min(ns.length, charRange.location + charRange.length)
        guard charRange.location < maxEnd else { return }

        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: max(9, editorFont.pointSize - 2), weight: .regular),
            .foregroundColor: syntaxColors.invisibles
        ]

        var idx = charRange.location
        while idx < maxEnd {
            let ch = ns.character(at: idx)
            let symbol: NSString?
            switch ch {
            case 32: symbol = "·"
            case 9:  symbol = "⇥"
            case 10: symbol = "¬"
            default: symbol = nil
            }
            if let sym = symbol {
                let gIdx = lm.glyphIndexForCharacter(at: idx)
                let frag = lm.lineFragmentRect(forGlyphAt: gIdx, effectiveRange: nil)
                let loc = lm.location(forGlyphAt: gIdx)
                let pt = NSPoint(
                    x: frag.minX + loc.x + textContainerOrigin.x,
                    y: frag.minY + textContainerOrigin.y + 1
                )
                sym.draw(at: pt, withAttributes: attrs)
            }
            idx += 1
        }
    }
}

// MARK: - Synchronized Gutter (Line Numbers + PSScriptAnalyzer Dots + Code Folding Chevrons)

public final class GravityLineNumberRulerView: NSRulerView {
    public var syntaxColors: EditorSyntaxColors = .tahoeMidnight
    public var editorFontSize: CGFloat = 13.5
    public var foldRegionsByStartLine: [Int: FoldRegion] = [:]
    public var foldedStartLines: Set<Int> = []
    public var bookmarkedLines: Set<Int> = []
    public var diagnosticsByLine: [Int: DiagnosticSeverity] = [:]
    public var gutterChangesByLine: [Int: GutterLineChangeKind] = [:]
    public var onToggleFoldAtLine: ((Int) -> Void)?
    public var onToggleBookmarkAtLine: ((Int) -> Void)?

    public init(textView: NSTextView) {
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        self.clientView = textView
        self.ruleThickness = 58
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func mouseDown(with event: NSEvent) {
        guard let textView = clientView as? NSTextView,
              let lm = textView.layoutManager,
              let tc = textView.textContainer else {
            super.mouseDown(with: event)
            return
        }

        let localPt = convert(event.locationInWindow, from: nil)
        let ns = textView.string as NSString
        guard ns.length > 0, lm.numberOfGlyphs > 0 else {
            if localPt.x < ruleThickness - 20 {
                onToggleBookmarkAtLine?(1)
                needsDisplay = true
                return
            }
            super.mouseDown(with: event)
            return
        }

        let textPt = NSPoint(
            x: 4,
            y: localPt.y + textView.visibleRect.minY - textView.textContainerOrigin.y
        )
        let glyphIdx = lm.glyphIndex(for: textPt, in: tc)
        guard glyphIdx < lm.numberOfGlyphs else {
            super.mouseDown(with: event)
            return
        }
        let lineRect = lm.lineFragmentRect(forGlyphAt: glyphIdx, effectiveRange: nil)
        guard textPt.y >= lineRect.minY && textPt.y <= lineRect.maxY else {
            super.mouseDown(with: event)
            return
        }

        let charIdx = lm.characterIndexForGlyph(at: glyphIdx)
        var lineIdx = 0
        var i = 0
        let limit = min(charIdx, ns.length)
        while i < limit {
            if ns.character(at: i) == 10 { lineIdx += 1 }
            i += 1
        }

        // Rightmost 20pt column is the code-folding chevron hit zone; left area toggles line bookmark
        if localPt.x >= ruleThickness - 20 {
            if foldRegionsByStartLine[lineIdx] != nil {
                onToggleFoldAtLine?(lineIdx)
                needsDisplay = true
            }
        } else {
            onToggleBookmarkAtLine?(lineIdx + 1)
            needsDisplay = true
        }
    }

    public override func drawHashMarksAndLabels(in rect: NSRect) {
        syntaxColors.gutterBackground.setFill()
        rect.fill()

        syntaxColors.gutterSeparator.setStroke()
        let sep = NSBezierPath()
        sep.lineWidth = 1.0
        sep.move(to: NSPoint(x: bounds.maxX - 0.5, y: rect.minY))
        sep.line(to: NSPoint(x: bounds.maxX - 0.5, y: rect.maxY))
        sep.stroke()

        guard let textView = clientView as? NSTextView,
              let lm = textView.layoutManager,
              let tc = textView.textContainer else {
            return
        }

        let visibleRect = textView.visibleRect
        let ns = textView.string as NSString
        let activeCharLoc = min(textView.selectedRange().location, ns.length)

        let numberFont = NSFont.monospacedDigitSystemFont(ofSize: max(10, editorFontSize - 2), weight: .regular)
        let activeFont = NSFont.monospacedDigitSystemFont(ofSize: max(10, editorFontSize - 2), weight: .semibold)
        let chevronFont = NSFont.systemFont(ofSize: max(10, editorFontSize - 2), weight: .bold)

        if ns.length == 0 {
            let numStr: NSString = "1"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: activeFont,
                .foregroundColor: syntaxColors.gutterActiveLineNumber
            ]
            let sz = numStr.size(withAttributes: attrs)
            numStr.draw(at: NSPoint(x: ruleThickness - 22 - sz.width, y: textView.textContainerInset.height), withAttributes: attrs)
            return
        }

        var activeOneBasedLine = 1
        var cursorScan = 0
        while cursorScan < activeCharLoc && cursorScan < ns.length {
            if ns.character(at: cursorScan) == 10 {
                activeOneBasedLine += 1
            }
            cursorScan += 1
        }

        let visibleGlyphRange = lm.glyphRange(forBoundingRect: visibleRect, in: tc)
        let firstVisibleChar = lm.characterIndexForGlyph(at: visibleGlyphRange.location)

        // Count lines before firstVisibleChar
        var lineNumber = 1
        var scanIdx = 0
        while scanIdx < firstVisibleChar && scanIdx < ns.length {
            if ns.character(at: scanIdx) == 10 { lineNumber += 1 }
            scanIdx += 1
        }

        var glyphIdx = visibleGlyphRange.location
        let maxGlyph = NSMaxRange(visibleGlyphRange)

        while glyphIdx < maxGlyph {
            let charIdx = lm.characterIndexForGlyph(at: glyphIdx)
            let lineCharRange = ns.lineRange(for: NSRange(location: charIdx, length: 0))
            let lineGlyphRange = lm.glyphRange(forCharacterRange: lineCharRange, actualCharacterRange: nil)
            let isFirstWrappedFragment = (glyphIdx == lineGlyphRange.location)

            var effectiveGlyphRange = NSRange(location: 0, length: 0)
            let lineRect = lm.lineFragmentRect(forGlyphAt: glyphIdx, effectiveRange: &effectiveGlyphRange)
            let yInRuler = lineRect.minY + textView.textContainerOrigin.y - visibleRect.minY

            if isFirstWrappedFragment {
                let zeroBasedLine = lineNumber - 1
                // Skip drawing hidden interior lines of folded blocks
                let isHiddenByFold = foldedStartLines.contains { foldStart in
                    guard let reg = foldRegionsByStartLine[foldStart] else { return false }
                    return zeroBasedLine > reg.startLine && zeroBasedLine <= reg.endLine
                }

                if !isHiddenByFold {
                    let isActiveLine = (lineNumber == activeOneBasedLine)
                    let numStr = "\(lineNumber)" as NSString
                    let attrs: [NSAttributedString.Key: Any] = [
                        .font: isActiveLine ? activeFont : numberFont,
                        .foregroundColor: isActiveLine ? syntaxColors.gutterActiveLineNumber : syntaxColors.gutterLineNumber
                    ]
                    let sz = numStr.size(withAttributes: attrs)
                    let drawY = yInRuler + max(0, (lineRect.height - sz.height) * 0.5)
                    numStr.draw(at: NSPoint(x: ruleThickness - 20 - sz.width, y: drawY), withAttributes: attrs)

                    // Bookmark ribbon badge on left edge
                    if bookmarkedLines.contains(lineNumber) {
                        NSColor.controlAccentColor.setFill()
                        let bmRect = NSRect(x: 2, y: yInRuler + (lineRect.height - 10) * 0.5, width: 4, height: 10)
                        NSBezierPath(roundedRect: bmRect, xRadius: 1.5, yRadius: 1.5).fill()
                    }

                    // Diagnostic severity dot on left edge
                    if let sev = diagnosticsByLine[lineNumber] {
                        let dotColor: NSColor
                        switch sev {
                        case .error: dotColor = .systemRed
                        case .warning: dotColor = .systemOrange
                        case .info: dotColor = .systemCyan
                        }
                        dotColor.setFill()
                        let dotX: CGFloat = bookmarkedLines.contains(lineNumber) ? 8 : 5
                        let dotRect = NSRect(x: dotX, y: yInRuler + (lineRect.height - 6) * 0.5, width: 6, height: 6)
                        NSBezierPath(ovalIn: dotRect).fill()
                    }

                    // Clickable code-folding chevron
                    if foldRegionsByStartLine[zeroBasedLine] != nil {
                        let isFolded = foldedStartLines.contains(zeroBasedLine)
                        let chev: NSString = isFolded ? "▸" : "▾"
                        let chevAttrs: [NSAttributedString.Key: Any] = [
                            .font: chevronFont,
                            .foregroundColor: isFolded ? NSColor.controlAccentColor : syntaxColors.gutterLineNumber
                        ]
                        let cSize = chev.size(withAttributes: chevAttrs)
                        chev.draw(
                            at: NSPoint(x: ruleThickness - 15, y: yInRuler + max(0, (lineRect.height - cSize.height) * 0.5)),
                            withAttributes: chevAttrs
                        )
                    }

                    // v1.5.0 Live Git / Baseline Gutter Change Bar (right edge of gutter)
                    if let changeKind = gutterChangesByLine[lineNumber] {
                        switch changeKind {
                        case .added:
                            NSColor.systemGreen.setFill()
                            let barRect = NSRect(x: bounds.maxX - 3.2, y: yInRuler + 1.0, width: 2.5, height: max(2.0, lineRect.height - 2.0))
                            NSBezierPath(roundedRect: barRect, xRadius: 1.0, yRadius: 1.0).fill()
                        case .modified:
                            NSColor.systemOrange.setFill()
                            let barRect = NSRect(x: bounds.maxX - 3.2, y: yInRuler + 1.0, width: 2.5, height: max(2.0, lineRect.height - 2.0))
                            NSBezierPath(roundedRect: barRect, xRadius: 1.0, yRadius: 1.0).fill()
                        case .deletedBelow:
                            NSColor.systemRed.setFill()
                            let delRect = NSRect(x: bounds.maxX - 5.5, y: yInRuler + max(0.0, lineRect.height - 3.0), width: 5.0, height: 3.0)
                            NSBezierPath(roundedRect: delRect, xRadius: 1.0, yRadius: 1.0).fill()
                        }
                    }
                }
                lineNumber += 1
            }

            glyphIdx = max(glyphIdx + 1, NSMaxRange(effectiveGlyphRange))
        }

        // Draw trailing empty line number when document ends with '\n'
        if ns.length > 0, ns.character(at: ns.length - 1) == 10, !lm.extraLineFragmentRect.isEmpty {
            let extraRect = lm.extraLineFragmentRect
            let yInRuler = extraRect.minY + textView.textContainerOrigin.y - visibleRect.minY
            if yInRuler + extraRect.height >= rect.minY && yInRuler <= rect.maxY {
                let isActiveLine = (lineNumber == activeOneBasedLine)
                let numStr = "\(lineNumber)" as NSString
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: isActiveLine ? activeFont : numberFont,
                    .foregroundColor: isActiveLine ? syntaxColors.gutterActiveLineNumber : syntaxColors.gutterLineNumber
                ]
                let sz = numStr.size(withAttributes: attrs)
                let drawY = yInRuler + max(0, (extraRect.height - sz.height) * 0.5)
                numStr.draw(at: NSPoint(x: ruleThickness - 20 - sz.width, y: drawY), withAttributes: attrs)
            }
        }
    }
}

// MARK: - SwiftUI Representable Wrapper + Liquid Glass Inline Completion Overlay

public struct MacCodeEditorView: View {
    public let document: EditorDocument
    public let openDocumentIds: Set<String>
    public let astSymbols: [AstSymbol]
    public let foldRegions: [FoldRegion]
    public let diagnostics: [PowerShellDiagnostic]
    public let gutterChangesByLine: [Int: GutterLineChangeKind]
    public let themeMode: AppearanceThemeMode
    public let fontSize: Double
    public let tabWidth: Int
    public let softWrap: Bool
    public let showLineNumbers: Bool
    public let showInvisibles: Bool
    public let showPageGuides: Bool
    public let highlightCurrentLine: Bool
    public let scrollJumpRequest: ScrollJumpRequest?
    public let onContentChange: (String, NSRange) -> Void
    public let onSelectionChange: (NSRange) -> Void
    public let onToggleFold: (Int) -> Void
    public let onToggleBookmark: (Int) -> Void
    public let onMultiRangesChange: ([NSRange]) -> Void
    public let onScrollViewportChange: (Double, Double) -> Void
    public let onFocusGained: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var completions: [PowerShellCompletionItem] = []
    @State private var selectedCompletionIndex: Int = 0
    @State private var completionAcceptNonce: UUID? = nil

    public init(
        document: EditorDocument,
        openDocumentIds: Set<String> = [],
        astSymbols: [AstSymbol],
        foldRegions: [FoldRegion],
        diagnostics: [PowerShellDiagnostic],
        gutterChangesByLine: [Int: GutterLineChangeKind] = [:],
        themeMode: AppearanceThemeMode,
        fontSize: Double,
        tabWidth: Int,
        softWrap: Bool,
        showLineNumbers: Bool,
        showInvisibles: Bool,
        showPageGuides: Bool,
        highlightCurrentLine: Bool,
        scrollJumpRequest: ScrollJumpRequest?,
        onContentChange: @escaping (String, NSRange) -> Void,
        onSelectionChange: @escaping (NSRange) -> Void,
        onToggleFold: @escaping (Int) -> Void,
        onToggleBookmark: @escaping (Int) -> Void = { _ in },
        onMultiRangesChange: @escaping ([NSRange]) -> Void = { _ in },
        onScrollViewportChange: @escaping (Double, Double) -> Void = { _, _ in },
        onFocusGained: @escaping () -> Void
    ) {
        self.document = document
        self.openDocumentIds = openDocumentIds
        self.astSymbols = astSymbols
        self.foldRegions = foldRegions
        self.diagnostics = diagnostics
        self.gutterChangesByLine = gutterChangesByLine
        self.themeMode = themeMode
        self.fontSize = fontSize
        self.tabWidth = tabWidth
        self.softWrap = softWrap
        self.showLineNumbers = showLineNumbers
        self.showInvisibles = showInvisibles
        self.showPageGuides = showPageGuides
        self.highlightCurrentLine = highlightCurrentLine
        self.scrollJumpRequest = scrollJumpRequest
        self.onContentChange = onContentChange
        self.onSelectionChange = onSelectionChange
        self.onToggleFold = onToggleFold
        self.onToggleBookmark = onToggleBookmark
        self.onMultiRangesChange = onMultiRangesChange
        self.onScrollViewportChange = onScrollViewportChange
        self.onFocusGained = onFocusGained
    }

    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            MacCodeEditorRepresentable(
                document: document,
                openDocumentIds: openDocumentIds,
                astSymbols: astSymbols,
                foldRegions: foldRegions,
                diagnostics: diagnostics,
                gutterChangesByLine: gutterChangesByLine,
                syntaxColors: EditorSyntaxColors.resolve(mode: themeMode, systemDark: colorScheme == .dark),
                fontSize: CGFloat(fontSize),
                tabWidth: tabWidth,
                softWrap: softWrap,
                showLineNumbers: showLineNumbers,
                showInvisibles: showInvisibles,
                showPageGuides: showPageGuides,
                highlightCurrentLine: highlightCurrentLine,
                scrollJumpRequest: scrollJumpRequest,
                completions: $completions,
                selectedCompletionIndex: $selectedCompletionIndex,
                completionAcceptNonce: $completionAcceptNonce,
                onContentChange: onContentChange,
                onSelectionChange: onSelectionChange,
                onToggleFold: onToggleFold,
                onToggleBookmark: onToggleBookmark,
                onMultiRangesChange: onMultiRangesChange,
                onScrollViewportChange: onScrollViewportChange,
                onFocusGained: onFocusGained
            )

            // Native macOS Inline PowerShell Auto-Completion Popover Panel
            if !completions.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("PowerShell Completions (Tab / Return to insert • Esc to dismiss)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)

                    Divider()

                    ForEach(Array(completions.enumerated()), id: \.element.id) { idx, item in
                        let isSelected = (idx == selectedCompletionIndex)
                        Button {
                            selectedCompletionIndex = idx
                            completionAcceptNonce = UUID()
                        } label: {
                            HStack(spacing: 8) {
                                Text(item.kind.badge)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(isSelected ? .white : Color.accentColor)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(
                                        (isSelected ? Color.white.opacity(0.22) : Color.accentColor.opacity(0.15)),
                                        in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    )
                                Text(item.label)
                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(isSelected ? .white : .primary)
                                Spacer(minLength: 12)
                                Text(item.detail)
                                    .font(.caption2)
                                    .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(isSelected ? Color.accentColor : Color.clear)
                            )
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: 480)
                .padding(6)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
                .padding(.leading, 68)
                .padding(.bottom, 14)
            }
        }
        .onChange(of: document.id) { _, _ in
            if !completions.isEmpty {
                completions = []
                selectedCompletionIndex = 0
            }
        }
    }
}

// MARK: - Clipped AppKit Host Container & Per-Document Warm Deck (Zero-Latency Tab Switching)

public final class GravityEditorContainerView: NSView {
    public let scrollView: NSScrollView
    public let textView: GravityCodeTextView
    public let rulerView: GravityLineNumberRulerView
    public var softWrap: Bool = false
    fileprivate var needsInitialWindowScrollSync: Bool = true
    fileprivate var slotCoordinator: MacCodeEditorRepresentable.SlotCoordinator?

    public init(
        frame: NSRect,
        scrollView: NSScrollView,
        textView: GravityCodeTextView,
        rulerView: GravityLineNumberRulerView,
        softWrap: Bool
    ) {
        self.scrollView = scrollView
        self.textView = textView
        self.rulerView = rulerView
        self.softWrap = softWrap
        super.init(frame: frame)
        self.wantsLayer = true
        self.clipsToBounds = true
        scrollView.frame = self.bounds
        scrollView.autoresizingMask = [.width, .height]
        addSubview(scrollView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// True unobscured viewport size inside `NSClipView` after subtracting `contentInsets`
    /// (macOS 26 Tahoe applies `contentInsets.left = ruleThickness` when `verticalRulerView` is visible).
    public var visibleViewportSize: NSSize {
        let raw = scrollView.contentSize
        let insets = scrollView.contentView.contentInsets
        return NSSize(
            width: max(0, raw.width - insets.left - insets.right),
            height: max(0, raw.height - insets.top - insets.bottom)
        )
    }

    /// Unscrolled top-left origin (`(-contentInsets.left, -contentInsets.top)`) so column 0 of `NSTextView`
    /// sits flush to the right of `GravityLineNumberRulerView` rather than underneath it.
    public var homeScrollOrigin: NSPoint {
        let insets = scrollView.contentView.contentInsets
        return NSPoint(x: -insets.left, y: -insets.top)
    }

    public func scrollToHomeOrigin() {
        let clipView = scrollView.contentView
        let desired = NSRect(origin: homeScrollOrigin, size: clipView.bounds.size)
        let constrained = clipView.constrainBoundsRect(desired)
        if abs(clipView.bounds.origin.x - constrained.origin.x) > 0.5 ||
           abs(clipView.bounds.origin.y - constrained.origin.y) > 0.5 {
            clipView.scroll(to: constrained.origin)
            scrollView.reflectScrolledClipView(clipView)
        }
    }

    public func clampHorizontalScrollIfRangeFitsViewport(_ range: NSRange) {
        let clipView = scrollView.contentView
        let viewportW = visibleViewportSize.width
        guard viewportW > 80 else { return }

        var rangeRightX: CGFloat = 0
        if let lm = textView.layoutManager, let _ = textView.textContainer {
            let nsLen = (textView.string as NSString).length
            if nsLen > 0, lm.numberOfGlyphs > 0 {
                let probeChar = min(
                    max(0, range.length > 0 ? NSMaxRange(range) - 1 : range.location),
                    nsLen - 1
                )
                let glyphIdx = min(lm.glyphIndexForCharacter(at: probeChar), lm.numberOfGlyphs - 1)
                let frag = lm.lineFragmentRect(forGlyphAt: glyphIdx, effectiveRange: nil)
                let loc = lm.location(forGlyphAt: glyphIdx)
                rangeRightX = frag.minX + loc.x + textView.textContainerOrigin.x + 24
            }
        }

        if rangeRightX <= viewportW {
            let desired = NSRect(
                origin: NSPoint(x: homeScrollOrigin.x, y: clipView.bounds.origin.y),
                size: clipView.bounds.size
            )
            let constrained = clipView.constrainBoundsRect(desired)
            if abs(clipView.bounds.origin.x - constrained.origin.x) > 0.5 {
                clipView.scroll(to: constrained.origin)
                scrollView.reflectScrolledClipView(clipView)
            }
        }
    }

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            needsLayout = true
        }
    }

    public override func layout() {
        super.layout()
        if scrollView.frame != bounds {
            scrollView.frame = bounds
        }
        scrollView.layoutSubtreeIfNeeded()
        syncTextViewGeometry()

        if needsInitialWindowScrollSync, window != nil, bounds.width > 360 {
            needsInitialWindowScrollSync = false
            let sel = textView.selectedRange()
            if sel.location == 0 && sel.length == 0 {
                scrollToHomeOrigin()
            } else {
                textView.scrollRangeToVisible(sel)
                clampHorizontalScrollIfRangeFitsViewport(sel)
            }
        }
    }

    public func syncTextViewGeometry() {
        let cs = visibleViewportSize
        guard cs.width > 10, cs.height > 10 else { return }

        if textView.minSize != cs {
            textView.minSize = cs
        }

        let maxDim = GravityCodeTextView.maxLayoutDimension
        if let tc = textView.textContainer {
            let targetWidth = softWrap
                ? max(120, cs.width - textView.textContainerInset.width * 2)
                : maxDim
            if abs(tc.containerSize.width - targetWidth) > 0.5 ||
               abs(tc.containerSize.height - maxDim) > 0.5 {
                tc.containerSize = NSSize(width: targetWidth, height: maxDim)
            }
        }

        var targetFrame = textView.frame
        var changed = false
        if targetFrame.origin != .zero {
            targetFrame.origin = .zero
            changed = true
        }
        if softWrap {
            if abs(targetFrame.size.width - cs.width) > 0.5 {
                targetFrame.size.width = cs.width
                changed = true
            }
        } else if targetFrame.size.width < cs.width || targetFrame.size.width > maxDim {
            targetFrame.size.width = cs.width
            changed = true
        }
        if targetFrame.size.height < cs.height || targetFrame.size.height > maxDim {
            targetFrame.size.height = cs.height
            changed = true
        }
        if changed {
            textView.frame = targetFrame
        }
    }
}

/// Hosts warm per-document `GravityEditorContainerView` instances so switching between open tabs
/// is an instant `O(1)` visibility swap (`< 0.1 ms`) that preserves scroll offset, syntax layout, and `NSUndoManager`.
public final class GravityEditorDeckView: NSView {
    fileprivate var slots: [String: GravityEditorContainerView] = [:]
    fileprivate var activeDocumentId: String = ""

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        self.wantsLayer = true
        self.clipsToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layout() {
        super.layout()
        if let active = slots[activeDocumentId] {
            if active.frame != bounds {
                active.frame = bounds
            }
            active.syncTextViewGeometry()
        }
    }
}

private struct MacCodeEditorRepresentable: NSViewRepresentable {
    let document: EditorDocument
    let openDocumentIds: Set<String>
    let astSymbols: [AstSymbol]
    let foldRegions: [FoldRegion]
    let diagnostics: [PowerShellDiagnostic]
    let gutterChangesByLine: [Int: GutterLineChangeKind]
    let syntaxColors: EditorSyntaxColors
    let fontSize: CGFloat
    let tabWidth: Int
    let softWrap: Bool
    let showLineNumbers: Bool
    let showInvisibles: Bool
    let showPageGuides: Bool
    let highlightCurrentLine: Bool
    let scrollJumpRequest: ScrollJumpRequest?
    @Binding var completions: [PowerShellCompletionItem]
    @Binding var selectedCompletionIndex: Int
    @Binding var completionAcceptNonce: UUID?
    let onContentChange: (String, NSRange) -> Void
    let onSelectionChange: (NSRange) -> Void
    let onToggleFold: (Int) -> Void
    let onToggleBookmark: (Int) -> Void
    let onMultiRangesChange: ([NSRange]) -> Void
    let onScrollViewportChange: (Double, Double) -> Void
    let onFocusGained: () -> Void

    func makeNSView(context: Context) -> GravityEditorDeckView {
        let deck = GravityEditorDeckView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
        syncDeck(deck)
        return deck
    }

    func updateNSView(_ deckView: GravityEditorDeckView, context: Context) {
        syncDeck(deckView)
    }

    @MainActor
    private func syncDeck(_ deck: GravityEditorDeckView) {
        // 1. Evict closed document slots immediately
        if !openDocumentIds.isEmpty {
            for slotId in Array(deck.slots.keys) where !openDocumentIds.contains(slotId) && slotId != document.id {
                if let removed = deck.slots.removeValue(forKey: slotId) {
                    removed.removeFromSuperview()
                }
            }
        }

        // 2. Fetch warm slot or create once for newly visited document
        let isNewSlot: Bool
        let slot: GravityEditorContainerView
        if let existing = deck.slots[document.id] {
            isNewSlot = false
            slot = existing
        } else {
            isNewSlot = true
            slot = makeContainerSlot(initialBounds: deck.bounds)
            slot.frame = deck.bounds
            slot.autoresizingMask = [.width, .height]
            deck.addSubview(slot)
            deck.slots[document.id] = slot
        }

        // 3. Instant O(1) visibility switch when changing active document tab
        if deck.activeDocumentId != document.id {
            let prevSlot = deck.slots[deck.activeDocumentId]
            let currentResponder = deck.window?.firstResponder
            let shouldTransferFocus = (currentResponder === prevSlot?.textView) || (currentResponder === deck.window)

            prevSlot?.isHidden = true
            if slot.frame != deck.bounds {
                slot.frame = deck.bounds
            }
            slot.isHidden = false
            slot.needsLayout = true
            deck.activeDocumentId = document.id

            slot.slotCoordinator?.parent = self
            slot.slotCoordinator?.applyFullUpdate(from: self, forceRestyle: isNewSlot)
            if isNewSlot {
                slot.layoutSubtreeIfNeeded()
            }

            if shouldTransferFocus {
                deck.window?.makeFirstResponder(slot.textView)
            }
        } else {
            slot.slotCoordinator?.parent = self
            slot.slotCoordinator?.applyFullUpdate(from: self, forceRestyle: isNewSlot)
        }
    }

    @MainActor
    private func makeContainerSlot(initialBounds: NSRect) -> GravityEditorContainerView {
        let maxDim = GravityCodeTextView.maxLayoutDimension
        let coordinator = SlotCoordinator(parent: self)

        let initRect = NSRect(
            x: 0,
            y: 0,
            width: max(320, initialBounds.width),
            height: max(240, initialBounds.height)
        )
        let scrollView = NSScrollView(frame: initRect)
        scrollView.wantsLayer = true
        scrollView.clipsToBounds = true
        scrollView.automaticallyAdjustsContentInsets = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = !softWrap
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = true
        scrollView.contentView.clipsToBounds = true

        let initialContentSize = NSSize(
            width: max(320, scrollView.contentSize.width),
            height: max(240, scrollView.contentSize.height)
        )

        // Explicitly construct TextKit 1 stack (NSTextStorage -> NSLayoutManager -> NSTextContainer)
        // using finite IEEE-754 Float32-safe bounds (`1.0e7`) per Apple AppKit documentation.
        let textStorage = NSTextStorage()
        let layoutManager = FoldingAwareLayoutManager()
        layoutManager.allowsNonContiguousLayout = false
        textStorage.addLayoutManager(layoutManager)

        let containerSize = NSSize(
            width: softWrap ? max(120, initialContentSize.width - 12) : maxDim,
            height: maxDim
        )
        let textContainer = NSTextContainer(containerSize: containerSize)
        textContainer.widthTracksTextView = softWrap
        textContainer.heightTracksTextView = false
        textContainer.lineFragmentPadding = 8
        layoutManager.addTextContainer(textContainer)

        let textView = GravityCodeTextView(
            frame: NSRect(origin: .zero, size: initialContentSize),
            textContainer: textContainer
        )
        textView.delegate = coordinator
        layoutManager.delegate = coordinator

        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.usesFindBar = false
        textView.drawsBackground = true
        textView.alignment = .left
        textView.font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.textColor = syntaxColors.plainText
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.isGrammarCheckingEnabled = false
        textView.smartInsertDeleteEnabled = false

        textView.minSize = initialContentSize
        textView.maxSize = NSSize(width: maxDim, height: maxDim)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = !softWrap
        textView.autoresizingMask = softWrap ? [.width] : [.width, .height]
        textView.textContainerInset = NSSize(width: 6, height: 10)

        scrollView.documentView = textView

        let ruler = GravityLineNumberRulerView(textView: textView)
        ruler.wantsLayer = true
        ruler.clipsToBounds = true
        ruler.onToggleFoldAtLine = { [weak coordinator] startLine in
            coordinator?.parent.onToggleFold(startLine)
        }
        ruler.onToggleBookmarkAtLine = { [weak coordinator] oneBasedLine in
            coordinator?.parent.onToggleBookmark(oneBasedLine)
        }
        scrollView.verticalRulerView = ruler
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = showLineNumbers

        // Observe clipView bounds & frame so the line-number gutter and minSize stay synchronized
        scrollView.contentView.postsBoundsChangedNotifications = true
        scrollView.contentView.postsFrameChangedNotifications = true
        NotificationCenter.default.addObserver(
            coordinator,
            selector: #selector(SlotCoordinator.clipViewBoundsOrFrameDidChange(_:)),
            name: NSView.boundsDidChangeNotification,
            object: scrollView.contentView
        )
        NotificationCenter.default.addObserver(
            coordinator,
            selector: #selector(SlotCoordinator.clipViewBoundsOrFrameDidChange(_:)),
            name: NSView.frameDidChangeNotification,
            object: scrollView.contentView
        )

        let container = GravityEditorContainerView(
            frame: initRect,
            scrollView: scrollView,
            textView: textView,
            rulerView: ruler,
            softWrap: softWrap
        )

        textView.strongTextStorage = textStorage
        container.slotCoordinator = coordinator
        coordinator.textStorage = textStorage
        coordinator.containerView = container
        coordinator.textView = textView
        coordinator.rulerView = ruler

        textView.onFocusGained = { [weak coordinator] in
            coordinator?.parent.onFocusGained()
        }
        textView.onTriggerCompletion = { [weak coordinator] in
            coordinator?.recomputeCompletions(forceShow: true)
        }
        textView.onDismissCompletion = { [weak coordinator] in
            coordinator?.dismissCompletions()
        }
        textView.onMoveCompletionSelection = { [weak coordinator] delta in
            coordinator?.moveCompletionSelection(delta: delta) ?? false
        }
        textView.onAcceptCompletionKey = { [weak coordinator] in
            coordinator?.acceptSelectedCompletionIfOpen() ?? false
        }

        return container
    }

    // MARK: - Per-Document Slot Coordinator

    @MainActor
    final class SlotCoordinator: NSObject, NSTextViewDelegate, NSLayoutManagerDelegate {
        var parent: MacCodeEditorRepresentable
        var textStorage: NSTextStorage?
        weak var containerView: GravityEditorContainerView?
        weak var textView: GravityCodeTextView?
        weak var rulerView: GravityLineNumberRulerView?

        var isProgrammaticUpdate = false
        private var hasPopulatedInitialContent = false
        private var lastStyledLanguage: SyntaxLanguage = .powershell
        private var lastFontSize: CGFloat = 0
        private var lastThemeCanvasColor: NSColor? = nil
        private var lastFoldedLines: Set<Int> = []
        private var lastStyledTokens: [TokenHighlightStyle: Set<String>] = [:]
        private var lastReportedScrollTop: Double = -1
        private var lastReportedScrollSpan: Double = -1
        private var lastJumpId: UUID? = nil
        private var lastCompletionAcceptNonce: UUID? = nil
        private var foldedCharRanges: [NSRange] = []
        private var lastViewportStyledWindow: NSRange = NSRange(location: NSNotFound, length: 0)

        init(parent: MacCodeEditorRepresentable) {
            self.parent = parent
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        @objc func clipViewBoundsOrFrameDidChange(_ notification: Notification) {
            containerView?.syncTextViewGeometry()
            if let tv = textView, (tv.string as NSString).length > 260_000 {
                refreshLargeFileViewportHighlightingIfNeeded(tv: tv)
            }
            reportScrollViewportIfNeeded()
            rulerView?.needsDisplay = true
            textView?.needsDisplay = true
        }

        private func reportScrollViewportIfNeeded() {
            guard let tv = textView, let scroll = tv.enclosingScrollView else { return }
            let docHeight = max(1.0, tv.frame.height)
            let visHeight = max(1.0, containerView?.visibleViewportSize.height ?? scroll.contentSize.height)
            let rawTop = max(0.0, scroll.contentView.bounds.origin.y + scroll.contentView.contentInsets.top)
            let topFrac = min(1.0, max(0.0, Double(rawTop / docHeight)))
            let spanFrac = min(1.0, max(0.04, Double(visHeight / docHeight)))
            if abs(topFrac - lastReportedScrollTop) > 0.005 || abs(spanFrac - lastReportedScrollSpan) > 0.01 {
                lastReportedScrollTop = topFrac
                lastReportedScrollSpan = spanFrac
                let cb = parent.onScrollViewportChange
                DispatchQueue.main.async {
                    cb(topFrac, spanFrac)
                }
            }
        }

        func applyFullUpdate(from state: MacCodeEditorRepresentable, forceRestyle: Bool) {
            guard let tv = textView, let scroll = tv.enclosingScrollView, let ruler = rulerView else { return }
            let maxDim = GravityCodeTextView.maxLayoutDimension

            // Handle mouse-click acceptance from SwiftUI completion overlay
            if let nonce = state.completionAcceptNonce, nonce != lastCompletionAcceptNonce {
                lastCompletionAcceptNonce = nonce
                _ = acceptSelectedCompletionIfOpen()
            }

            let isFirstLoad = !hasPopulatedInitialContent
            let textDiffers = isFirstLoad || (tv.string != state.document.content)
            let styleConfigChanged = forceRestyle
                || isFirstLoad
                || state.document.language != lastStyledLanguage
                || state.fontSize != lastFontSize
                || state.syntaxColors.canvasBackground != lastThemeCanvasColor
                || state.document.foldedStartLines != lastFoldedLines
                || state.document.styledTokens != lastStyledTokens

            // Update appearance & Read-Only lock
            let editorFont = NSFont.monospacedSystemFont(ofSize: state.fontSize, weight: .regular)
            if tv.isEditable != (!state.document.isReadOnly) {
                tv.isEditable = !state.document.isReadOnly
            }
            tv.syntaxColors = state.syntaxColors
            tv.backgroundColor = state.syntaxColors.canvasBackground
            tv.textColor = state.syntaxColors.plainText
            tv.insertionPointColor = state.syntaxColors.plainText
            if tv.font != editorFont {
                tv.font = editorFont
            }
            tv.drawPageGuides = state.showPageGuides
            tv.drawCurrentLine = state.highlightCurrentLine
            tv.drawInvisibles = state.showInvisibles
            tv.configuredTabWidth = state.tabWidth
            scroll.backgroundColor = state.syntaxColors.canvasBackground
            containerView?.softWrap = state.softWrap

            // Soft wrap toggle
            if let tc = tv.textContainer, tc.widthTracksTextView != state.softWrap {
                let effectiveWidth = containerView?.visibleViewportSize.width ?? scroll.contentSize.width
                tc.widthTracksTextView = state.softWrap
                tc.containerSize = NSSize(
                    width: state.softWrap ? max(120, effectiveWidth - tv.textContainerInset.width * 2) : maxDim,
                    height: maxDim
                )
                tv.isHorizontallyResizable = !state.softWrap
                tv.autoresizingMask = state.softWrap ? [.width] : [.width, .height]
                scroll.hasHorizontalScroller = !state.softWrap
                containerView?.syncTextViewGeometry()
                if state.softWrap {
                    containerView?.clampHorizontalScrollIfRangeFitsViewport(tv.selectedRange())
                }
            }

            // Ruler metadata
            if scroll.rulersVisible != state.showLineNumbers {
                let oldLeftInset = scroll.contentView.contentInsets.left
                let wasAtLeftEdge = scroll.contentView.bounds.origin.x <= (-oldLeftInset + 1.0)
                scroll.rulersVisible = state.showLineNumbers
                scroll.tile()
                scroll.layoutSubtreeIfNeeded()
                containerView?.syncTextViewGeometry()
                if wasAtLeftEdge {
                    let clipView = scroll.contentView
                    let newHomeX = -clipView.contentInsets.left
                    let desired = NSRect(
                        origin: NSPoint(x: newHomeX, y: clipView.bounds.origin.y),
                        size: clipView.bounds.size
                    )
                    let constrained = clipView.constrainBoundsRect(desired)
                    clipView.scroll(to: constrained.origin)
                    scroll.reflectScrolledClipView(clipView)
                }
            }
            ruler.syntaxColors = state.syntaxColors
            ruler.editorFontSize = state.fontSize
            var foldMap: [Int: FoldRegion] = [:]
            for r in state.foldRegions { foldMap[r.startLine] = r }
            ruler.foldRegionsByStartLine = foldMap
            ruler.foldedStartLines = state.document.foldedStartLines
            ruler.bookmarkedLines = state.document.bookmarkedLines

            var diagMap: [Int: DiagnosticSeverity] = [:]
            for d in state.diagnostics {
                if let existing = diagMap[d.lineNumber] {
                    if d.severity < existing { diagMap[d.lineNumber] = d.severity }
                } else {
                    diagMap[d.lineNumber] = d.severity
                }
            }
            ruler.diagnosticsByLine = diagMap
            ruler.gutterChangesByLine = state.gutterChangesByLine

            if textDiffers {
                isProgrammaticUpdate = true
                if isFirstLoad {
                    tv.string = state.document.content
                    tv.undoManager?.removeAllActions()
                } else {
                    let fullOldRange = NSRange(location: 0, length: (tv.string as NSString).length)
                    if tv.shouldChangeText(in: fullOldRange, replacementString: state.document.content) {
                        tv.replaceCharacters(in: fullOldRange, with: state.document.content)
                        tv.didChangeText()
                    } else {
                        tv.string = state.document.content
                    }
                }
                let newLen = (tv.string as NSString).length
                let selLoc = min(state.document.safeSelectionStart, newLen)
                let selLen = min(
                    max(0, state.document.safeSelectionEnd - state.document.safeSelectionStart),
                    max(0, newLen - selLoc)
                )
                let targetSel = NSRange(location: selLoc, length: selLen)
                tv.setSelectedRange(targetSel)
                applySyntaxHighlighting(to: tv)
                recomputeFoldedCharacterRanges(in: tv.string, foldRegions: state.foldRegions, foldedStarts: state.document.foldedStartLines)
                tv.layoutManager?.invalidateGlyphs(forCharacterRange: NSRange(location: 0, length: newLen), changeInLength: 0, actualCharacterRange: nil)
                tv.layoutManager?.invalidateLayout(forCharacterRange: NSRange(location: 0, length: newLen), actualCharacterRange: nil)
                if let tc = tv.textContainer {
                    if newLen <= 32_000 {
                        tv.layoutManager?.ensureLayout(for: tc)
                    } else {
                        let visibleBounds = NSRect(
                            x: 0,
                            y: 0,
                            width: max(800, scroll.contentSize.width),
                            height: max(900, scroll.contentSize.height * 2)
                        )
                        tv.layoutManager?.ensureLayout(forBoundingRect: visibleBounds, in: tc)
                    }
                }
                containerView?.syncTextViewGeometry()
                if newLen <= 32_000 {
                    tv.sizeToFit()
                    containerView?.syncTextViewGeometry()
                }
                if isFirstLoad {
                    if targetSel.location == 0 && targetSel.length == 0 {
                        containerView?.scrollToHomeOrigin()
                    } else {
                        tv.scrollRangeToVisible(targetSel)
                        containerView?.clampHorizontalScrollIfRangeFitsViewport(targetSel)
                    }
                }
                hasPopulatedInitialContent = true
                isProgrammaticUpdate = false
            } else if styleConfigChanged {
                isProgrammaticUpdate = true
                applySyntaxHighlighting(to: tv)
                let newLen = (tv.string as NSString).length
                recomputeFoldedCharacterRanges(in: tv.string, foldRegions: state.foldRegions, foldedStarts: state.document.foldedStartLines)
                tv.layoutManager?.invalidateGlyphs(forCharacterRange: NSRange(location: 0, length: newLen), changeInLength: 0, actualCharacterRange: nil)
                tv.layoutManager?.invalidateLayout(forCharacterRange: NSRange(location: 0, length: newLen), actualCharacterRange: nil)
                if let tc = tv.textContainer {
                    if newLen <= 32_000 {
                        tv.layoutManager?.ensureLayout(for: tc)
                    } else {
                        tv.layoutManager?.ensureLayout(forBoundingRect: scroll.contentView.bounds, in: tc)
                    }
                }
                containerView?.syncTextViewGeometry()
                if newLen <= 32_000 {
                    tv.sizeToFit()
                    containerView?.syncTextViewGeometry()
                }
                isProgrammaticUpdate = false
            } else {
                containerView?.syncTextViewGeometry()
            }

            // Explicit scroll jump request (Function Navigator, Go to Line, Find Match, Select Line, Diagnostic)
            if let jump = state.scrollJumpRequest, jump.id != lastJumpId, jump.documentId == state.document.id {
                lastJumpId = jump.id
                let nsLen = (tv.string as NSString).length
                let safeLoc = min(max(0, jump.utf16Range.location), nsLen)
                let safeLen = min(max(0, jump.utf16Range.length), max(0, nsLen - safeLoc))
                let clampedRange = NSRange(location: safeLoc, length: safeLen)
                isProgrammaticUpdate = true
                tv.setSelectedRange(clampedRange)
                tv.scrollRangeToVisible(clampedRange)
                containerView?.clampHorizontalScrollIfRangeFitsViewport(clampedRange)
                tv.showFindIndicator(for: clampedRange)
                tv.window?.makeFirstResponder(tv)
                isProgrammaticUpdate = false
                state.onSelectionChange(clampedRange)
            }

            lastStyledLanguage = state.document.language
            lastFontSize = state.fontSize
            lastThemeCanvasColor = state.syntaxColors.canvasBackground
            lastFoldedLines = state.document.foldedStartLines
            lastStyledTokens = state.document.styledTokens
            reportScrollViewportIfNeeded()

            tv.needsDisplay = true
            ruler.needsDisplay = true
        }

        // MARK: - Code Folding Glyph Suppression

        private func recomputeFoldedCharacterRanges(in text: String, foldRegions: [FoldRegion], foldedStarts: Set<Int>) {
            guard !foldedStarts.isEmpty else {
                foldedCharRanges = []
                return
            }
            let ns = text as NSString
            guard ns.length > 0 else {
                foldedCharRanges = []
                return
            }
            var lineStarts: [Int] = [0]
            for i in 0..<ns.length where ns.character(at: i) == 10 {
                lineStarts.append(i + 1)
            }

            var ranges: [NSRange] = []
            for reg in foldRegions where foldedStarts.contains(reg.startLine) {
                let firstHiddenLine = reg.startLine + 1
                let lastHiddenLine = reg.endLine
                guard firstHiddenLine <= lastHiddenLine, firstHiddenLine < lineStarts.count else { continue }
                let hideStart = max(0, lineStarts[firstHiddenLine] - 1) // include newline after header line
                let hideEnd: Int
                if lastHiddenLine + 1 < lineStarts.count {
                    hideEnd = max(hideStart, lineStarts[lastHiddenLine + 1] - 1)
                } else {
                    hideEnd = ns.length
                }
                if hideEnd > hideStart {
                    ranges.append(NSRange(location: hideStart, length: hideEnd - hideStart))
                }
            }
            foldedCharRanges = ranges
        }

        nonisolated func layoutManager(
            _ layoutManager: NSLayoutManager,
            shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>,
            properties props: UnsafePointer<NSLayoutManager.GlyphProperty>,
            characterIndexes charIndexes: UnsafePointer<Int>,
            font aFont: NSFont,
            forGlyphRange glyphRange: NSRange
        ) -> Int {
            guard let foldingLM = layoutManager as? FoldingAwareLayoutManager,
                  !foldingLM.hiddenCharacterRanges.isEmpty else {
                return 0
            }
            let count = glyphRange.length
            let mutableProps = UnsafeMutablePointer<NSLayoutManager.GlyphProperty>.allocate(capacity: count)
            defer { mutableProps.deallocate() }

            var modified = false
            for i in 0..<count {
                let charIdx = charIndexes[i]
                let isHidden = foldingLM.hiddenCharacterRanges.contains { NSLocationInRange(charIdx, $0) }
                if isHidden {
                    mutableProps[i] = .null
                    modified = true
                } else {
                    mutableProps[i] = props[i]
                }
            }
            guard modified else { return 0 }
            layoutManager.setGlyphs(
                glyphs,
                properties: mutableProps,
                characterIndexes: charIndexes,
                font: aFont,
                forGlyphRange: glyphRange
            )
            return count
        }

        // MARK: - NSTextViewDelegate

        func textDidChange(_ notification: Notification) {
            guard !isProgrammaticUpdate, let tv = textView else { return }
            isProgrammaticUpdate = true
            let nsLen = (tv.string as NSString).length
            applySyntaxHighlighting(to: tv)
            recomputeFoldedCharacterRanges(
                in: tv.string,
                foldRegions: parent.foldRegions,
                foldedStarts: parent.document.foldedStartLines
            )
            if nsLen <= 64_000 {
                tv.sizeToFit()
            }
            containerView?.syncTextViewGeometry()
            isProgrammaticUpdate = false

            parent.onContentChange(tv.string, tv.selectedRange())
            if nsLen <= 260_000 {
                recomputeCompletions(forceShow: false)
            }
            rulerView?.needsDisplay = true
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard !isProgrammaticUpdate, let tv = textView else { return }
            parent.onSelectionChange(tv.selectedRange())
            let multi = tv.selectedRanges.map(\.rangeValue)
            if multi.count > 1 {
                parent.onMultiRangesChange(multi)
            }
            tv.needsDisplay = true
            rulerView?.needsDisplay = true
        }

        // MARK: - Inline PowerShell Completions

        func recomputeCompletions(forceShow: Bool) {
            guard let tv = textView, parent.document.language == .powershell else {
                dismissCompletions()
                return
            }
            let ns = tv.string as NSString
            let sel = tv.selectedRange()
            guard sel.length == 0, sel.location <= ns.length else {
                dismissCompletions()
                return
            }
            let lineRange = ns.lineRange(for: NSRange(location: sel.location, length: 0))
            let lineStr = ns.substring(with: lineRange).trimmingCharacters(in: CharacterSet.newlines)
            let colInLine = max(0, sel.location - lineRange.location)

            let items = PowerShellEngine.computeCompletions(
                line: lineStr,
                cursorUTF16Column: colInLine,
                documentContent: tv.string,
                astSymbols: parent.astSymbols,
                maxResults: 7
            )
            if items.isEmpty || (!forceShow && colInLine < 2) {
                dismissCompletions()
            } else {
                parent.completions = items
                parent.selectedCompletionIndex = 0
            }
        }

        func dismissCompletions() {
            if !parent.completions.isEmpty {
                parent.completions = []
                parent.selectedCompletionIndex = 0
            }
        }

        func moveCompletionSelection(delta: Int) -> Bool {
            guard !parent.completions.isEmpty else { return false }
            let count = parent.completions.count
            parent.selectedCompletionIndex = (parent.selectedCompletionIndex + delta + count) % count
            return true
        }

        func acceptSelectedCompletionIfOpen() -> Bool {
            guard !parent.completions.isEmpty, let tv = textView else { return false }
            let idx = min(max(0, parent.selectedCompletionIndex), parent.completions.count - 1)
            let item = parent.completions[idx]
            let ns = tv.string as NSString
            let sel = tv.selectedRange()
            let lineRange = ns.lineRange(for: NSRange(location: min(sel.location, ns.length), length: 0))
            let repLoc = lineRange.location + item.replaceStartInLine
            let repLen = max(0, item.replaceEndInLine - item.replaceStartInLine)
            if repLoc + repLen <= ns.length {
                tv.insertText(item.insertText, replacementRange: NSRange(location: repLoc, length: repLen))
            }
            dismissCompletions()
            return true
        }

        // MARK: - Syntax Highlighting (NSTextStorage)

        private static let genericStringRegex = try! NSRegularExpression(pattern: #""(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'"#)
        private static let genericNumberRegex = try! NSRegularExpression(pattern: #"\b(?:0x[0-9A-Fa-f]+|\d+(?:\.\d+)?)\b"#)
        private static let swiftKeywordsRegex = try! NSRegularExpression(
            pattern: #"\b(import|struct|class|enum|actor|protocol|extension|func|init|deinit|var|let|if|else|guard|switch|case|default|for|while|repeat|return|throw|throws|try|catch|async|await|public|private|internal|fileprivate|open|static|final|override|mutating|some|any|where|true|false|nil|self|Self|const|function|interface|type|export|from|new|void|int|double|float|bool|string|namespace|using|auto|virtual|override|null|undefined)\b"#
        )
        private static let sqlKeywordsRegex = try! NSRegularExpression(
            pattern: #"\b(SELECT|FROM|WHERE|JOIN|LEFT|RIGHT|INNER|OUTER|FULL|ON|AS|AND|OR|NOT|IN|IS|NULL|LIKE|BETWEEN|EXISTS|INSERT|INTO|VALUES|UPDATE|SET|DELETE|CREATE|ALTER|DROP|TABLE|VIEW|INDEX|TRIGGER|FUNCTION|PROCEDURE|PRIMARY|KEY|FOREIGN|REFERENCES|UNIQUE|DEFAULT|ORDER|GROUP|BY|HAVING|LIMIT|OFFSET|DISTINCT|UNION|ALL|CASE|WHEN|THEN|ELSE|END|BEGIN|COMMIT|ROLLBACK|COUNT|SUM|AVG|MIN|MAX)\b"#,
            options: [.caseInsensitive]
        )
        private static let iniSectionRegex = try! NSRegularExpression(pattern: #"^\s*\[[^\]]+\]"#, options: [.anchorsMatchLines])
        private static let iniKeyRegex = try! NSRegularExpression(pattern: #"^\s*([A-Za-z0-9_.\-]+)(?=\s*[:=])"#, options: [.anchorsMatchLines])
        private static let iniCommentRegex = try! NSRegularExpression(pattern: #"[#;].*$"#, options: [.anchorsMatchLines])
        private static let sqlCommentRegex = try! NSRegularExpression(pattern: #"--.*$"#, options: [.anchorsMatchLines])
        private static let cPreprocessorRegex = try! NSRegularExpression(pattern: #"^\s*#\s*(?:include|define|ifdef|ifndef|endif|pragma|region|endregion)\b.*$"#, options: [.anchorsMatchLines])
        private static let logTimestampRegex = try! NSRegularExpression(
            pattern: #"\b\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}(?:[.,]\d+)?(?:Z|[+\-]\d{2}:?\d{2})?\b|\b\d{2}:\d{2}:\d{2}(?:[.,]\d+)?\b"#
        )
        private static let logErrorRegex = try! NSRegularExpression(pattern: #"\b(ERROR|FATAL|CRITICAL|SEVERE|PANIC|EXCEPTION|FAIL|FAILED)\b"#, options: [.caseInsensitive])
        private static let logWarnRegex = try! NSRegularExpression(pattern: #"\b(WARN|WARNING|DEPRECATED|TIMEOUT|RETRY)\b"#, options: [.caseInsensitive])
        private static let logInfoRegex = try! NSRegularExpression(pattern: #"\b(INFO|NOTICE|OK|SUCCESS|READY|STARTED|COMPLETED)\b"#, options: [.caseInsensitive])
        private static let logDebugRegex = try! NSRegularExpression(pattern: #"\b(DEBUG|TRACE|VERBOSE)\b"#, options: [.caseInsensitive])
        private static let slashCommentRegex = try! NSRegularExpression(pattern: #"//.*$"#, options: [.anchorsMatchLines])
        private static let hashCommentRegex = try! NSRegularExpression(pattern: #"#.*$"#, options: [.anchorsMatchLines])
        private static let xmlTagRegex = try! NSRegularExpression(pattern: #"</?[A-Za-z0-9_:\-.]+|\s+[A-Za-z0-9_:\-]+(?==)|/?>"#)

        func applySyntaxHighlighting(to tv: GravityCodeTextView) {
            guard let storage = tv.textStorage else { return }
            if let foldingLM = tv.layoutManager as? FoldingAwareLayoutManager {
                recomputeFoldedCharacterRanges(
                    in: tv.string,
                    foldRegions: parent.foldRegions,
                    foldedStarts: parent.document.foldedStartLines
                )
                foldingLM.hiddenCharacterRanges = foldedCharRanges
            }

            let text = storage.string
            let ns = text as NSString
            let fullRange = NSRange(location: 0, length: ns.length)

            let regularFont = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .regular)
            let semiboldFont = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .semibold)
            let colors = parent.syntaxColors

            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .left
            paragraph.lineSpacing = 2.0

            storage.beginEditing()
            storage.setAttributes(
                [
                    .font: regularFont,
                    .foregroundColor: colors.plainText,
                    .paragraphStyle: paragraph
                ],
                range: fullRange
            )
            tv.typingAttributes = [
                .font: regularFont,
                .foregroundColor: colors.plainText,
                .paragraphStyle: paragraph
            ]

            let lang = parent.document.language
            let hasStyledTokens = !parent.document.styledTokens.isEmpty
            if ns.length == 0 || (lang == .plainText && !hasStyledTokens) {
                lastViewportStyledWindow = NSRange(location: NSNotFound, length: 0)
                storage.endEditing()
                return
            }

            // Huge-File Fast Mode (> 260 KB): enable non-contiguous layout & highlight ONLY the visible scroll window!
            if ns.length > 260_000 {
                tv.layoutManager?.allowsNonContiguousLayout = true
                lastViewportStyledWindow = NSRange(location: NSNotFound, length: 0)
                storage.endEditing()
                refreshLargeFileViewportHighlightingIfNeeded(tv: tv, force: true)
                return
            }

            tv.layoutManager?.allowsNonContiguousLayout = false
            if lang != .plainText {
                colorSyntaxTokens(in: storage, text: text, ns: ns, targetRange: fullRange, lang: lang, regularFont: regularFont, semiboldFont: semiboldFont, colors: colors)
            }
            if hasStyledTokens {
                applyStyledTokenHighlights(in: storage, ns: ns, targetRange: fullRange, styledTokens: parent.document.styledTokens)
            }
            storage.endEditing()
        }

        func refreshLargeFileViewportHighlightingIfNeeded(tv: GravityCodeTextView, force: Bool = false) {
            guard let storage = tv.textStorage,
                  let lm = tv.layoutManager,
                  let tc = tv.textContainer else { return }
            let lang = parent.document.language
            let hasStyledTokens = !parent.document.styledTokens.isEmpty
            guard lang != .plainText || hasStyledTokens else { return }

            let text = storage.string
            let ns = text as NSString
            guard ns.length > 260_000 else { return }

            let visRect = tv.visibleRect
            let visGlyphs = lm.glyphRange(forBoundingRect: visRect, in: tc)
            let visChars = lm.characterRange(forGlyphRange: visGlyphs, actualGlyphRange: nil)

            let overscan = 4_000
            let rawStart = max(0, visChars.location - overscan)
            let rawEnd = min(ns.length, NSMaxRange(visChars) + overscan)
            let alignedWindow = ns.lineRange(for: NSRange(location: rawStart, length: max(0, rawEnd - rawStart)))

            if !force && lastViewportStyledWindow.location != NSNotFound {
                let coversVisible = alignedWindow.location >= lastViewportStyledWindow.location
                    && NSMaxRange(alignedWindow) <= NSMaxRange(lastViewportStyledWindow)
                if coversVisible { return }
                if abs(alignedWindow.location - lastViewportStyledWindow.location) < 900 {
                    return
                }
            }
            lastViewportStyledWindow = alignedWindow

            let regularFont = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .regular)
            let semiboldFont = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .semibold)
            let colors = parent.syntaxColors
            let prevProgrammatic = isProgrammaticUpdate
            isProgrammaticUpdate = true
            storage.beginEditing()
            storage.removeAttribute(.backgroundColor, range: alignedWindow)
            storage.addAttributes([.font: regularFont, .foregroundColor: colors.plainText], range: alignedWindow)
            if lang != .plainText {
                colorSyntaxTokens(
                    in: storage,
                    text: text,
                    ns: ns,
                    targetRange: alignedWindow,
                    lang: lang,
                    regularFont: regularFont,
                    semiboldFont: semiboldFont,
                    colors: colors
                )
            }
            if hasStyledTokens {
                applyStyledTokenHighlights(in: storage, ns: ns, targetRange: alignedWindow, styledTokens: parent.document.styledTokens)
            }
            storage.endEditing()
            isProgrammaticUpdate = prevProgrammatic
        }

        private func applyStyledTokenHighlights(
            in storage: NSTextStorage,
            ns: NSString,
            targetRange: NSRange,
            styledTokens: [TokenHighlightStyle: Set<String>]
        ) {
            guard targetRange.length > 0, NSMaxRange(targetRange) <= ns.length else { return }
            for style in TokenHighlightStyle.allCases {
                guard let tokens = styledTokens[style], !tokens.isEmpty else { continue }
                let bgColor: NSColor
                switch style {
                case .style1: bgColor = NSColor.systemYellow.withAlphaComponent(0.38)
                case .style2: bgColor = NSColor.systemCyan.withAlphaComponent(0.36)
                case .style3: bgColor = NSColor.systemGreen.withAlphaComponent(0.34)
                case .style4: bgColor = NSColor.systemPink.withAlphaComponent(0.34)
                case .style5: bgColor = NSColor.systemOrange.withAlphaComponent(0.38)
                }
                for token in tokens where !token.isEmpty {
                    var searchRange = targetRange
                    while searchRange.length > 0 {
                        let found = ns.range(of: token, options: [.caseInsensitive], range: searchRange)
                        guard found.location != NSNotFound, found.length > 0 else { break }
                        storage.addAttribute(.backgroundColor, value: bgColor, range: found)
                        let nextStart = NSMaxRange(found)
                        let end = NSMaxRange(targetRange)
                        guard nextStart < end else { break }
                        searchRange = NSRange(location: nextStart, length: end - nextStart)
                    }
                }
            }
        }

        private func colorSyntaxTokens(
            in storage: NSTextStorage,
            text: String,
            ns: NSString,
            targetRange: NSRange,
            lang: SyntaxLanguage,
            regularFont: NSFont,
            semiboldFont: NSFont,
            colors: EditorSyntaxColors
        ) {
            guard targetRange.length > 0, NSMaxRange(targetRange) <= ns.length else { return }
            if lang == .powershell {
                let slice = (targetRange.location == 0 && targetRange.length == ns.length)
                    ? text
                    : ns.substring(with: targetRange)
                let lines = slice.components(separatedBy: "\n")
                let states = PowerShellEngine.computeLineStates(lines, language: .powershell)
                var lineStartOffset = targetRange.location

                for (idx, line) in lines.enumerated() {
                    let nsLine = line as NSString
                    let tokens = PowerShellEngine.tokenizePowerShellLine(line, startState: states[idx])
                    for tok in tokens {
                        guard tok.type != .whitespace && tok.type != .identifier && tok.type != .punctuation else {
                            continue
                        }
                        let globalRange = NSRange(location: lineStartOffset + tok.start, length: max(0, tok.end - tok.start))
                        guard NSMaxRange(globalRange) <= ns.length else { continue }

                        let fg: NSColor
                        var useBold = false
                        switch tok.type {
                        case .keyword:
                            fg = colors.keyword
                            useBold = true
                        case .cmdlet:
                            fg = colors.cmdlet
                            useBold = true
                        case .variableNormal:
                            fg = colors.variableNormal
                        case .variableScoped:
                            fg = colors.variableScoped
                        case .variableAutomatic:
                            fg = colors.variableAutomatic
                            useBold = true
                        case .parameter:
                            fg = colors.parameter
                        case .operator, .hashtablePrefix:
                            fg = colors.operator
                        case .stringLiteral, .stringExpandable:
                            fg = colors.stringLiteral
                        case .stringInterpolation:
                            fg = colors.stringInterpolation
                            useBold = true
                        case .number:
                            fg = colors.number
                        case .typeAttribute:
                            fg = colors.typeAttribute
                        case .comment:
                            fg = colors.comment
                        case .commentHelpTag:
                            fg = colors.helpTag
                            useBold = true
                        case .regionDirective:
                            fg = colors.regionDirective
                            useBold = true
                        default:
                            fg = colors.plainText
                        }

                        storage.addAttribute(.foregroundColor, value: fg, range: globalRange)
                        if useBold {
                            storage.addAttribute(.font, value: semiboldFont, range: globalRange)
                        }
                    }
                    lineStartOffset += nsLine.length + 1
                }
            } else if lang == .logFile {
                for m in Self.genericStringRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: colors.stringLiteral, .font: regularFont], range: m.range)
                }
                for m in Self.logTimestampRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: colors.variableScoped, .font: regularFont], range: m.range)
                }
                for m in Self.logDebugRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: colors.comment, .font: regularFont], range: m.range)
                }
                for m in Self.logInfoRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: colors.cmdlet, .font: semiboldFont], range: m.range)
                }
                for m in Self.logWarnRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: NSColor.systemOrange, .font: semiboldFont], range: m.range)
                }
                for m in Self.logErrorRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttributes([.foregroundColor: NSColor.systemRed, .font: semiboldFont], range: m.range)
                }
            } else {
                // Fast regex highlighting over targetRange (full file or huge-file visible window)
                for m in Self.genericNumberRegex.matches(in: text, options: [], range: targetRange) {
                    storage.addAttribute(.foregroundColor, value: colors.number, range: m.range)
                }
                if lang == .swift || lang == .kotlin || lang == .javascript || lang == .cFamily {
                    for m in Self.swiftKeywordsRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttributes([.foregroundColor: colors.keyword, .font: semiboldFont], range: m.range)
                    }
                }
                if lang == .cFamily {
                    for m in Self.cPreprocessorRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttributes([.foregroundColor: colors.regionDirective, .font: semiboldFont], range: m.range)
                    }
                }
                if lang == .sql {
                    for m in Self.sqlKeywordsRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttributes([.foregroundColor: colors.keyword, .font: semiboldFont], range: m.range)
                    }
                }
                if lang == .iniConfig {
                    for m in Self.iniSectionRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttributes([.foregroundColor: colors.cmdlet, .font: semiboldFont], range: m.range)
                    }
                    for m in Self.iniKeyRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttributes([.foregroundColor: colors.variableNormal, .font: regularFont], range: m.range)
                    }
                }
                if lang == .xml || lang == .htmlCss {
                    for m in Self.xmlTagRegex.matches(in: text, options: [], range: targetRange) {
                        storage.addAttribute(.foregroundColor, value: colors.cmdlet, range: m.range)
                    }
                }
                let stringMatches = Self.genericStringRegex.matches(in: text, options: [], range: targetRange)
                let stringRanges = stringMatches.map(\.range)
                for m in stringMatches {
                    storage.addAttributes([.foregroundColor: colors.stringLiteral, .font: regularFont], range: m.range)
                }
                if lang == .swift || lang == .kotlin || lang == .javascript || lang == .cFamily || lang == .json {
                    for m in Self.slashCommentRegex.matches(in: text, options: [], range: targetRange)
                    where !stringRanges.contains(where: { NSLocationInRange(m.range.location, $0) }) {
                        storage.addAttributes([.foregroundColor: colors.comment, .font: regularFont], range: m.range)
                    }
                } else if lang == .python || lang == .shellBash || lang == .yaml {
                    for m in Self.hashCommentRegex.matches(in: text, options: [], range: targetRange)
                    where !stringRanges.contains(where: { NSLocationInRange(m.range.location, $0) }) {
                        storage.addAttributes([.foregroundColor: colors.comment, .font: regularFont], range: m.range)
                    }
                } else if lang == .iniConfig {
                    for m in Self.iniCommentRegex.matches(in: text, options: [], range: targetRange)
                    where !stringRanges.contains(where: { NSLocationInRange(m.range.location, $0) }) {
                        storage.addAttributes([.foregroundColor: colors.comment, .font: regularFont], range: m.range)
                    }
                } else if lang == .sql {
                    for m in Self.sqlCommentRegex.matches(in: text, options: [], range: targetRange)
                    where !stringRanges.contains(where: { NSLocationInRange(m.range.location, $0) }) {
                        storage.addAttributes([.foregroundColor: colors.comment, .font: regularFont], range: m.range)
                    }
                }
            }
        }
    }
}

private final class FoldingAwareLayoutManager: NSLayoutManager {
    var hiddenCharacterRanges: [NSRange] = []
}
