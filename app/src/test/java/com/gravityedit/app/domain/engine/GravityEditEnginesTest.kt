package com.gravityedit.app.domain.engine

import com.gravityedit.app.domain.model.CaseTransformMode
import com.gravityedit.app.domain.model.ClippingExpansionContext
import com.gravityedit.app.domain.model.DiffChangeType
import com.gravityedit.app.domain.model.DuplicateLineMode
import com.gravityedit.app.domain.model.EditorDocument
import com.gravityedit.app.domain.model.FormatTarget
import com.gravityedit.app.domain.model.LineEnding
import com.gravityedit.app.domain.model.LineNumberAction
import com.gravityedit.app.domain.model.MatchingLinesAction
import com.gravityedit.app.domain.model.PrefixSuffixAction
import com.gravityedit.app.domain.model.QuoteTransformMode
import com.gravityedit.app.domain.model.SearchOptions
import com.gravityedit.app.domain.model.SortDirection
import com.gravityedit.app.domain.model.SymbolKind
import com.gravityedit.app.domain.model.SyntaxLanguage
import com.gravityedit.app.domain.model.TabConversionMode
import com.gravityedit.app.domain.model.TextFactoryStep
import com.gravityedit.app.domain.model.TextOperationType
import com.gravityedit.app.domain.model.WrapTransformMode
import com.gravityedit.app.domain.model.ZapGremlinsAction
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class GravityEditEnginesTest {

    // =========================================================================
    // 1. POWERSHELL ENGINE TESTS (LEXER, SCOPES, INTERPOLATION, FOLDING, AST)
    // =========================================================================

    @Test
    fun powerShellLexer_classifiesCmdletsVariablesParametersAndOperators() {
        val line = """Get-ChildItem -Path ${'$'}env:TEMP -ErrorAction Stop | Where-Object { ${'$'}_.Length -gt 10mb -and ${'$'}myVar -eq ${'$'}true }"""
        val tokens = PowerShellEngine.tokenizePowerShellLine(line)

        assertTrue(tokens.any { it.type == PowerShellTokenType.CMDLET && it.text == "Get-ChildItem" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.CMDLET && it.text == "Where-Object" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.PARAMETER && it.text == "-Path" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.PARAMETER && it.text == "-ErrorAction" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_SCOPED && it.text == "\$env:TEMP" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_AUTOMATIC && it.text == "\$_" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_AUTOMATIC && it.text == "\$true" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_NORMAL && it.text == "\$myVar" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.OPERATOR && it.text == "-gt" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.OPERATOR && it.text == "-and" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.OPERATOR && it.text == "-eq" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.NUMBER && it.text == "10mb" })
    }

    @Test
    fun powerShellLexer_interpolatesVariablesAndSubexpressionsInDoubleQuotedStrings() {
        val line = """Write-Host "Host=${'$'}env:COMPUTERNAME User=${'$'}userName Time=${'$'}(Get-Date -Format 'O')""""
        val tokens = PowerShellEngine.tokenizePowerShellLine(line)

        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_SCOPED && it.text == "\$env:COMPUTERNAME" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_NORMAL && it.text == "\$userName" })
        assertTrue(tokens.any { it.type == PowerShellTokenType.STRING_INTERPOLATION && it.text == "\$(Get-Date -Format 'O')" })
    }

    @Test
    fun powerShellEngine_extractsAstSymbolsAndFoldRegions() {
        val script = """
            <#
            .SYNOPSIS
                Header help block
            #>
            #region Initialization
            class NodeConfig {
                [string]${'$'}HostName
            }
            #endregion

            function Invoke-NodeProbe(${'$'}Target, ${'$'}Timeout) {
                Write-Output ${'$'}Target
            }

            filter Select-HealthyNodes {
                ${'$'}PSItem
            }
        """.trimIndent()

        val symbols = PowerShellEngine.extractAstSymbols(script)
        assertEquals(4, symbols.size)
        assertTrue(symbols.any { it.kind == SymbolKind.REGION && it.name == "Initialization" })
        assertTrue(symbols.any { it.kind == SymbolKind.CLASS && it.name == "NodeConfig" })
        assertTrue(symbols.any { it.kind == SymbolKind.FUNCTION && it.name == "Invoke-NodeProbe" && it.parameters.size == 2 })
        assertTrue(symbols.any { it.kind == SymbolKind.FILTER && it.name == "Select-HealthyNodes" })

        val folds = PowerShellEngine.extractFoldRegions(script)
        assertTrue(folds.size >= 4)
    }

    @Test
    fun powerShellEngine_extractsMultiLineParamUnicodeFunctionsScriptBlocksAndSectionHeaders() {
        val script = """
            <#
                function Fake-InsideBlockComment { }
                # === Fake Banner Inside Comment ===
            #>
            # =====================================================================
            # RBS School Migration Toolkit
            # =====================================================================
            param(
                [Parameter(Mandatory = ${'$'}true)]
                [string]${'$'}Environment = "Prod",
                [switch]${'$'}DryRun
            )

            ${'$'}hereDoc = @"
            function Fake-InsideHereString { }
            # === Fake HereString Banner ===
            "@

            # === Phase 1: Validation Helpers ===
            function Prüfe-SchulOrdner {
                <#
                .SYNOPSIS
                    Validates school share directory
                #>
                [CmdletBinding(SupportsShouldProcess = ${'$'}true)]
                param(
                    [Parameter(Mandatory = ${'$'}true)]
                    [string]${'$'}SourcePath,
                    [ValidateSet('Full', 'Pilot')]
                    [string]${'$'}Mode = "Pilot", # trailing comment with ${'$'}ignoredVar
                    [switch]${'$'}EnablePurge
                )
                Write-Verbose ${'$'}SourcePath
            }

            [scriptblock]${'$'}SyncWorker = {
                param(${'$'}Folder)
                Write-Output ${'$'}Folder
            }
        """.trimIndent()

        val symbols = PowerShellEngine.extractAstSymbols(script)
        assertFalse(symbols.any { it.name.contains("Fake") })

        assertTrue(symbols.any { it.kind == SymbolKind.SECTION && it.name == "RBS School Migration Toolkit" })
        assertTrue(symbols.any { it.kind == SymbolKind.PARAM_BLOCK && it.parameters == listOf("\$Environment", "\$DryRun") })
        assertTrue(symbols.any { it.kind == SymbolKind.SECTION && it.name == "Phase 1: Validation Helpers" })

        val umlautFn = symbols.firstOrNull { it.kind == SymbolKind.FUNCTION && it.name == "Prüfe-SchulOrdner" }
        assertNotNull("Expected Unicode function Prüfe-SchulOrdner to be extracted", umlautFn)
        assertEquals(listOf("\$SourcePath", "\$Mode", "\$EnablePurge"), umlautFn!!.parameters)
        assertEquals("Prüfe-SchulOrdner(\$SourcePath, \$Mode, \$EnablePurge)", umlautFn.signature)

        assertTrue(symbols.any { it.kind == SymbolKind.SCRIPTBLOCK && it.name == "\$SyncWorker" })

        val folds = PowerShellEngine.extractFoldRegions(script)
        assertTrue(folds.any { it.label.contains("Prüfe-SchulOrdner") })
        assertTrue(folds.any { it.label.contains("\$SyncWorker") })

        // Verify bare-identifier completion offers callable functions but NOT #sec / prm / $sb landmarks
        val fnCompletions = PowerShellEngine.computeCompletions(
            line = "    Prüfe-",
            cursorColumn = 10,
            documentContent = script,
            astSymbols = symbols
        )
        assertTrue(fnCompletions.any { it.insertText == "Prüfe-SchulOrdner" && it.kind == CompletionKind.FUNCTION })

        val nonCallableCompletions = PowerShellEngine.computeCompletions(
            line = "    Phase",
            cursorColumn = 9,
            documentContent = script,
            astSymbols = symbols
        )
        assertFalse(nonCallableCompletions.any { it.insertText.contains("Phase 1") })
    }

    @Test
    fun powerShellEngine_extractsProceduralLandmarksForLinearAdminScriptsLikeDfsMigration() {
        val dfsMigrationScript = """
            <#
                DFS-Migration.ps1
                100% reines ASCII (ohne Non-Breaking Spaces) + Single-Quotes fuer '~${'$'}*'.
            #>

            ${'$'}SourceRoot = "D:\Data\Schulen"
            ${'$'}DomainFQDN = "rbs.lokal"
            ${'$'}TimeStamp = Get-Date -Format "yyyyMMdd_HHmmss"
            ${'$'}LogDir = "C:\MigrationLogs\Schulen_${'$'}TimeStamp"

            # ${'$'}true = Wenn auf filesrv01 selbst ausgefuehrt (nutzt direkte lokale Pfade -> viel schneller!)
            # ${'$'}false = Nutzt UNC-Pfade (\\filesrv01.rbs.lokal\...)
            ${'$'}UseLocalPaths = ${'$'}true

            # Optionaler Filter fuer den Pilotbetrieb / gezielten Cutover einzelner Schulen:
            ${'$'}EnablePurge = ${'$'}true

            # Leer lassen @() = ALLE Ordner unter D:\Data\Schulen synchronisieren
            ${'$'}OnlyFolders = @()

            if (-not (Test-Path -LiteralPath ${'$'}LogDir)) {
                New-Item -Path ${'$'}LogDir -ItemType Directory -Force | Out-Null
            }

            # === Phase 1: Ziel-Freigaben definieren ===
            ${'$'}PilotSchools = @(
                'Gymnasium-Nord',
                'Realschule-West'
            )

            # Schritt 2: Robocopy Synchronisation
            foreach (${'$'}School in ${'$'}PilotSchools) {
                Write-Output "Syncing ${'$'}School"
            }
        """.trimIndent()

        val symbols = PowerShellEngine.extractAstSymbols(dfsMigrationScript)
        assertTrue("Expected procedural landmarks for linear .ps1 script, got empty", symbols.size >= 5)

        // Ordinary prose comments must NEVER be misclassified as #sec section headers
        assertFalse(symbols.any { it.name.contains("Wenn auf filesrv01") })
        assertFalse(symbols.any { it.name.contains("Optionaler Filter") })
        assertFalse(symbols.any { it.name.contains("Leer lassen") })

        // Top-level configuration variables grouped cleanly into a single var landmark
        val configVars = symbols.firstOrNull { it.kind == SymbolKind.CONFIG_VARS }
        assertNotNull("Expected initial top-level variable block to be grouped as CONFIG_VARS", configVars)
        assertEquals("\$SourceRoot, \$DomainFQDN, \$TimeStamp (+4)", configVars!!.signature)
        assertEquals(7, configVars.parameters.size)

        // Control blocks, multi-line data tables, and explicit section banners
        assertTrue(symbols.any { it.kind == SymbolKind.CONTROL_BLOCK && it.signature.startsWith("if (-not (Test-Path -LiteralPath \$LogDir))") })
        assertTrue(symbols.any { it.kind == SymbolKind.SECTION && it.name == "Phase 1: Ziel-Freigaben definieren" })
        assertTrue(symbols.any { it.kind == SymbolKind.DATA_TABLE && it.signature == "\$PilotSchools = @( … )" })
        assertTrue(symbols.any { it.kind == SymbolKind.SECTION && it.name == "Schritt 2: Robocopy Synchronisation" })
        assertTrue(symbols.any { it.kind == SymbolKind.CONTROL_BLOCK && it.signature == "foreach (\$School in \$PilotSchools)" })

        // Multi-line <#...#>, if {...}, @(...), and foreach {...} are all foldable
        val folds = PowerShellEngine.extractFoldRegions(dfsMigrationScript)
        assertTrue(folds.size >= 4)
        assertTrue(folds.any { it.label.contains("\$PilotSchools = @( … )") })
        assertTrue(folds.any { it.label.contains("foreach (\$School in \$PilotSchools)") })
    }

    @Test
    fun powerShellEngine_extractsSecondaryLanguageSymbolsForPythonKotlinBashAndMarkdown() {
        val pySymbols = PowerShellEngine.extractAstSymbols(
            content = "class DfsRunner:\n    async def sync_folder(self, src, dst):\n        pass",
            language = SyntaxLanguage.PYTHON
        )
        assertEquals(2, pySymbols.size)
        assertTrue(pySymbols.any { it.kind == SymbolKind.CLASS && it.name == "DfsRunner" })
        assertTrue(pySymbols.any { it.kind == SymbolKind.FUNCTION && it.name == "sync_folder" })

        val ktSymbols = PowerShellEngine.extractAstSymbols(
            content = "data class SyncPlan(val host: String)\nsuspend fun executePlan(plan: SyncPlan, retries: Int) {}",
            language = SyntaxLanguage.KOTLIN
        )
        assertEquals(2, ktSymbols.size)
        assertTrue(ktSymbols.any { it.kind == SymbolKind.CLASS && it.name == "SyncPlan" })
        assertTrue(ktSymbols.any { it.kind == SymbolKind.FUNCTION && it.name == "executePlan" })

        val shSymbols = PowerShellEngine.extractAstSymbols(
            content = "# === Backup Stage ===\nrun_backup() {\n  echo ok\n}",
            language = SyntaxLanguage.SHELL_BASH
        )
        assertEquals(2, shSymbols.size)
        assertTrue(shSymbols.any { it.kind == SymbolKind.SECTION && it.name == "Backup Stage" })
        assertTrue(shSymbols.any { it.kind == SymbolKind.FUNCTION && it.name == "run_backup" })

        val mdSymbols = PowerShellEngine.extractAstSymbols(
            content = "# Migration Guide\n```powershell\n# not a markdown heading\n```\n## Cutover Checklist",
            language = SyntaxLanguage.MARKDOWN
        )
        assertEquals(2, mdSymbols.size)
        assertEquals("Migration Guide", mdSymbols[0].name)
        assertEquals("Cutover Checklist", mdSymbols[1].name)
    }

    @Test
    fun powerShellEngine_computesInlineCompletionsForCmdletsVarsParamsAndTypes() {
        val script = """
            ${'$'}clusterTargetNodes = @('node-01', 'node-02')
            function Invoke-ClusterAudit(${'$'}NodeName) {
                Write-Output ${'$'}NodeName
            }
        """.trimIndent()
        val astSymbols = PowerShellEngine.extractAstSymbols(script)

        // 1. Cmdlet & AST Function completion
        val cmdletLine = "    Get-Ch"
        val cmdletMatches = PowerShellEngine.computeCompletions(
            line = cmdletLine,
            cursorColumn = cmdletLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(cmdletMatches.any { it.insertText == "Get-ChildItem" && it.kind == CompletionKind.CMDLET })

        val localFnLine = "    Invoke-Clu"
        val localFnMatches = PowerShellEngine.computeCompletions(
            line = localFnLine,
            cursorColumn = localFnLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(localFnMatches.any { it.insertText == "Invoke-ClusterAudit" && it.kind == CompletionKind.FUNCTION })

        // 2. Variable completion (both built-in automatic and live document-declared variables)
        val autoVarLine = "Write-Host ${'$'}PSVer"
        val autoVarMatches = PowerShellEngine.computeCompletions(
            line = autoVarLine,
            cursorColumn = autoVarLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(autoVarMatches.any { it.insertText == "\$PSVersionTable" && it.kind == CompletionKind.VARIABLE })

        val userVarLine = "ForEach-Object -InputObject ${'$'}clusterT"
        val userVarMatches = PowerShellEngine.computeCompletions(
            line = userVarLine,
            cursorColumn = userVarLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(userVarMatches.any { it.insertText == "\$clusterTargetNodes" && it.replaceStartInLine == 28 })

        // 3. Parameter completion
        val paramLine = "Get-ChildItem -Err"
        val paramMatches = PowerShellEngine.computeCompletions(
            line = paramLine,
            cursorColumn = paramLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(paramMatches.any { it.insertText == "-ErrorAction" && it.kind == CompletionKind.PARAMETER })

        // 4. Type accelerator / attribute completion
        val typeLine = "[Cmdlet"
        val typeMatches = PowerShellEngine.computeCompletions(
            line = typeLine,
            cursorColumn = typeLine.length,
            documentContent = script,
            astSymbols = astSymbols
        )
        assertTrue(typeMatches.any { it.insertText == "[CmdletBinding()]" && it.kind == CompletionKind.TYPE_ACCELERATOR })
    }

    @Test
    fun powerShellEngine_analyzesDiagnosticsAndAppliesQuickFixes() {
        val scriptWithIssues = """
            function FooBar-Data([string]${'$'}UserPassword) {
                try {
                    gci -Path . | where { ${'$'}_.Length -gt 0 }
                } catch { }
            }
        """.trimIndent()

        val diags = PowerShellEngine.analyzeScriptDiagnostics(scriptWithIssues)
        assertTrue(diags.any { it.ruleId == "PSUseApprovedVerbs" && it.severity == DiagnosticSeverity.WARNING })
        assertTrue(diags.any { it.ruleId == "PSAvoidUsingPlainTextForPassword" && it.severity == DiagnosticSeverity.WARNING })
        assertTrue(diags.any { it.ruleId == "PSAvoidEmptyCatchBlock" && it.severity == DiagnosticSeverity.WARNING })
        val aliasDiag = diags.firstOrNull { it.ruleId == "PSAvoidUsingCmdletAliases" && it.quickFixTarget == "gci" }
        assertNotNull(aliasDiag)

        val fixedScript = PowerShellEngine.applyDiagnosticQuickFix(scriptWithIssues, aliasDiag!!)
        assertTrue(fixedScript.contains("Get-ChildItem -Path ."))

        // Unbalanced delimiter detection
        val unbalanced = "function Get-Broken {\n    Write-Host 'Missing closing brace'"
        val unbalancedDiags = PowerShellEngine.analyzeScriptDiagnostics(unbalanced)
        assertTrue(unbalancedDiags.any { it.ruleId == "PSSyntaxUnbalancedDelimiters" && it.severity == DiagnosticSeverity.ERROR })
    }

    // =========================================================================
    // 2. TEXT TRANSFORM ENGINE TESTS (ALL 14 BBEDIT OPERATIONS)
    // =========================================================================

    @Test
    fun textTransformEngine_zapGremlinsAndStripTrailingWhitespace() {
        val dirty = "Hello\u0000World\u0007   \nSecondLine\t\t"
        val zapped = TextTransformEngine.zapGremlins(
            text = dirty,
            action = ZapGremlinsAction.REPLACE_WITH_HEX,
            zapNonAscii = false,
            zapControlChars = true,
            zapNullBytes = true
        )
        assertTrue(zapped.contains("\\x00"))
        assertTrue(zapped.contains("\\x07"))

        val stripped = TextTransformEngine.stripTrailingWhitespace(zapped, preserveBlankLines = true)
        assertEquals("Hello\\x00World\\x07\nSecondLine", stripped)
    }

    @Test
    fun textTransformEngine_processDuplicatesAndSortLines() {
        val raw = "banana\napple\nbanana\ncherry"
        val (leaveOne, _) = TextTransformEngine.processDuplicateLines(
            text = raw,
            mode = DuplicateLineMode.LEAVE_ONE,
            caseSensitive = true,
            ignoreLeadingWhitespace = false
        )
        assertEquals("banana\napple\ncherry", leaveOne)

        val (uniqueOnly, _) = TextTransformEngine.processDuplicateLines(
            text = raw,
            mode = DuplicateLineMode.KEEP_UNIQUE_ONLY,
            caseSensitive = true,
            ignoreLeadingWhitespace = false
        )
        assertEquals("apple\ncherry", uniqueOnly)

        val sorted = TextTransformEngine.sortLines(
            text = "item-20\nitem-3\nitem-100",
            direction = SortDirection.ASCENDING,
            caseSensitive = false,
            numeric = true
        )
        assertEquals("item-100\nitem-20\nitem-3", sorted) // signed numeric "-100", "-20", "-3"
    }

    @Test
    fun textTransformEngine_prefixSuffixChangeCaseEntabDetabAndLineNumbers() {
        val base = "alpha\nbeta"
        val prefixed = TextTransformEngine.prefixSuffixLines(
            text = base,
            action = PrefixSuffixAction.INSERT,
            prefix = "$",
            suffix = ";",
            skipBlankLines = true
        )
        assertEquals("\$alpha;\n\$beta;", prefixed)

        val inverted = TextTransformEngine.changeCase("PowerShell 7", CaseTransformMode.INVERT_CASE)
        assertEquals("pOWERsHELL 7", inverted)

        val detabbed = TextTransformEngine.entabDetab("\tCode", TabConversionMode.DETAB_TABS_TO_SPACES, tabWidth = 4)
        assertEquals("    Code", detabbed)

        val numbered = TextTransformEngine.addRemoveLineNumbers(
            text = base,
            action = LineNumberAction.ADD_NUMBERS,
            startNumber = 1,
            increment = 1,
            separator = ": ",
            zeroPadWidth = 3
        )
        assertEquals("001: alpha\n002: beta", numbered)

        val unnumbered = TextTransformEngine.addRemoveLineNumbers(
            text = numbered,
            action = LineNumberAction.REMOVE_NUMBERS,
            startNumber = 1,
            increment = 1,
            separator = ": ",
            zeroPadWidth = 3
        )
        assertEquals(base, unnumbered)
    }

    @Test
    fun textTransformEngine_quotesCanonizeContainingAndFormatPrettify() {
        val curly = "“Hello” and ‘World’"
        val straight = TextTransformEngine.educateStraightenQuotes(curly, QuoteTransformMode.STRAIGHTEN_QUOTES)
        assertEquals("\"Hello\" and 'World'", straight)

        val canonized = TextTransformEngine.canonizeReplaceTable(
            text = "gci -Path .",
            tableRaw = "gci=Get-ChildItem",
            caseSensitive = false,
            wholeWords = true
        )
        assertEquals("Get-ChildItem -Path .", canonized)

        val (filtered, _) = TextTransformEngine.processLinesContaining(
            text = "INFO ok\nERROR failed\nINFO done",
            action = MatchingLinesAction.DELETE_MATCHING,
            pattern = "^ERROR",
            useRegex = true,
            caseSensitive = true
        )
        assertEquals("INFO ok\nINFO done", filtered)

        val formattedJson = TextTransformEngine.formatPrettify(
            text = """{"name":"GravityEdit","version":1}""",
            target = FormatTarget.JSON,
            indentSpaces = 2
        )
        assertTrue(formattedJson.contains("{\n  \"name\": \"GravityEdit\",\n  \"version\": 1\n}"))

        val pipelineResult = TextTransformEngine.executePipelineSync(
            inputText = "line1   \nline2   ",
            steps = listOf(
                TextFactoryStep(operationType = TextOperationType.STRIP_TRAILING_WHITESPACE),
                TextFactoryStep(operationType = TextOperationType.CHANGE_CASE, caseMode = CaseTransformMode.UPPERCASE),
                TextFactoryStep(operationType = TextOperationType.HARD_WRAP_UNWRAP, wrapMode = WrapTransformMode.HARD_WRAP, wrapColumnWidth = 80),
                TextFactoryStep(operationType = TextOperationType.CONVERT_LINE_ENDINGS, targetLineEnding = LineEnding.CRLF)
            )
        )
        assertEquals("LINE1\nLINE2", pipelineResult.transformedText)
        assertEquals(LineEnding.CRLF, pipelineResult.targetLineEnding)
    }

    // =========================================================================
    // 3. PCRE FIND & REPLACE ENGINE TESTS
    // =========================================================================

    @Test
    fun findReplaceEngine_supportsNamedCaptureGroupsBackreferencesAndExtract() {
        val sample = "Server=Node01 Latency=14ms\nServer=Node02 Latency=89ms"
        val options = SearchOptions(
            query = """Server=(?<node>\w+)\s+Latency=(\d+)ms""",
            replacement = "${'$'}{node}: ${'$'}2 ms",
            grepRegex = true,
            caseSensitive = false
        )

        val matches = FindReplaceEngine.findAllMatches(sample, options)
        assertEquals(2, matches.size)
        assertEquals("Node01", matches[0].captureGroups.first { it.groupName == "node" }.value)

        val (replaced, count) = FindReplaceEngine.replaceAll(sample, options)
        assertEquals(2, count)
        assertEquals("Node01: 14 ms\nNode02: 89 ms", replaced)

        val (extracted, extCount) = FindReplaceEngine.extractMatchesToDocument(sample, options)
        assertEquals(2, extCount)
        assertEquals("Node01: 14 ms\nNode02: 89 ms", extracted)

        val eval = FindReplaceEngine.evaluatePatternPlayground(sample, options)
        assertTrue(eval.isValidRegex)
        assertEquals(2, eval.matches.size)
        assertTrue(FindReplaceEngine.matchesFileFilter("Deploy-App.ps1", "*.ps1;*.json"))
        assertFalse(FindReplaceEngine.matchesFileFilter("image.png", "*.ps1;*.json"))
    }

    // =========================================================================
    // 4. MYERS DIFF ENGINE & DIRECTIONAL MERGE TESTS
    // =========================================================================

    @Test
    fun diffEngine_computesMyersDiffCharHighlightsAndDirectionalMerges() {
        val left = "line1\nvalue = 10\nold_only\nline4"
        val right = "line1\nvalue = 25\nnew_only\nline4"

        val diff = DiffEngine.computeDiffSync(
            leftDocumentId = "L",
            rightDocumentId = "R",
            leftTitle = "Left.ps1",
            rightTitle = "Right.ps1",
            leftText = left,
            rightText = right
        )

        assertFalse(diff.isIdentical)
        assertEquals(2, diff.modifiedCount)
        val modifyRow = diff.rows.first { it.changeType == DiffChangeType.MODIFY }
        assertTrue(modifyRow.leftCharHighlights.isNotEmpty())
        assertTrue(modifyRow.rightCharHighlights.isNotEmpty())

        val mergedLeft = DiffEngine.mergeRowRightToLeft(diff, modifyRow.rowIndex)
        assertTrue(mergedLeft.contains("value = 25"))

        val mergedRight = DiffEngine.mergeRowLeftToRight(diff, modifyRow.rowIndex)
        assertTrue(mergedRight.contains("value = 10"))
    }

    // =========================================================================
    // 5. CLIPPINGS MANAGER PLACEHOLDER EXPANSION TESTS
    // =========================================================================

    @Test
    fun clippingsManager_expandsAllPlaceholdersAndComputesSelectionOffsets() {
        val template = "# File: #FILENAME# by #USERNAME# on #DATE#\nfunction #SELSTART#Invoke-Test#SELEND# {\n    #SELECTION##INSERTION#\n}"
        val expanded = ClippingsManager.expandTemplate(
            templateBody = template,
            context = ClippingExpansionContext(
                selectedText = "Write-Host 'Hi'",
                clipboardText = "Clip",
                fileName = "Demo.ps1",
                userName = "Alice"
            ),
            nowDate = "2026-11-10",
            nowTime = "12:00:00"
        )

        assertTrue(expanded.textToInsert.contains("# File: Demo.ps1 by Alice on 2026-11-10"))
        assertTrue(expanded.textToInsert.contains("Write-Host 'Hi'"))
        assertNotNull(expanded.selectionRelativeRange)
        val selRange = expanded.selectionRelativeRange!!
        assertEquals("Invoke-Test", expanded.textToInsert.substring(selRange.first, selRange.last))

        val doc = EditorDocument(title = "Demo.ps1", content = "Get-Date", selectionStart = 0, selectionEnd = 8)
        val updatedDoc = ClippingsManager.applyClippingToDocument(
            document = doc,
            clipping = ClippingsManager.BUILT_IN_CLIPPINGS.first { it.id == "ps_region_block" }
        )
        assertTrue(updatedDoc.content.contains("#region Section Name"))
        assertTrue(updatedDoc.content.contains("Get-Date"))
    }

    // =========================================================================
    // 6. GOOGLE PLAY PROTECT AUTO-UPDATE ENGINE & FILE TYPE RESOLUTION TESTS
    // =========================================================================

    @Test
    fun appUpdateManagerEngine_comparesSemanticVersionsAndVerifiesSha256AndApkHeaders() {
        assertEquals(listOf(1, 0, 0), AppUpdateManagerEngine.parseSemVerParts("v1.0.0"))
        assertEquals(listOf(1, 2, 10), AppUpdateManagerEngine.parseSemVerParts("v1.2.10-beta.1"))

        assertTrue(AppUpdateManagerEngine.compareSemVer(currentVersion = "1.0.0", remoteVersion = "v1.1.0") > 0)
        assertTrue(AppUpdateManagerEngine.compareSemVer(currentVersion = "v1.0.0", remoteVersion = "v1.0.0") == 0)
        assertTrue(AppUpdateManagerEngine.compareSemVer(currentVersion = "v2.0.0", remoteVersion = "v1.0.0") < 0)

        assertTrue(AppUpdateManagerEngine.isRemoteVersionNewer(currentVersion = "1.0.0", remoteVersion = "v1.0.1"))
        assertFalse(AppUpdateManagerEngine.isRemoteVersionNewer(currentVersion = "1.2.0", remoteVersion = "v1.2.0"))
        assertFalse(AppUpdateManagerEngine.isRemoteVersionNewer(currentVersion = "1.2.0", remoteVersion = "v1.1.9"))

        // Verify SHA-256 cryptographic digest helper
        val payload = "GravityEdit-PlayProtect-Clean".toByteArray(Charsets.UTF_8)
        val sha256 = AppUpdateManagerEngine.computeSha256Hex(payload)
        assertEquals(64, sha256.length)
        assertEquals(sha256, AppUpdateManagerEngine.computeSha256Hex(payload))

        // Verify file type detection across supported extensions for New Document & Rename
        assertEquals(SyntaxLanguage.PLAIN_TEXT, SyntaxLanguage.fromFileName("Untitled-1.txt"))
        assertEquals(SyntaxLanguage.POWERSHELL, SyntaxLanguage.fromFileName("Deploy-Cluster.ps1"))
        assertEquals(SyntaxLanguage.POWERSHELL, SyntaxLanguage.fromFileName("Utilities.psm1"))
        assertEquals(SyntaxLanguage.MARKDOWN, SyntaxLanguage.fromFileName("README.md"))
        assertEquals(SyntaxLanguage.JSON, SyntaxLanguage.fromFileName("config.json"))
        assertEquals(SyntaxLanguage.YAML, SyntaxLanguage.fromFileName("pipeline.yaml"))
        assertEquals(SyntaxLanguage.KOTLIN, SyntaxLanguage.fromFileName("Main.kt"))
        assertEquals(SyntaxLanguage.PYTHON, SyntaxLanguage.fromFileName("script.py"))
    }

    // =========================================================================
    // 7. QS REGRESSION TESTS (PIPELINE ALIASES, CLIPPINGS, REGEX & SELECTION)
    // =========================================================================

    @Test
    fun powerShellEngine_detectsAliasesAfterPipesAssignmentsAndSubexpressionsAndSenderVar() {
        val tokens = PowerShellEngine.tokenizePowerShellLine("Register-ObjectEvent -Action { Write-Host \$sender }")
        assertTrue(tokens.any { it.type == PowerShellTokenType.VARIABLE_AUTOMATIC && it.text == "\$sender" })

        val script = """
            ${'$'}files = ls -Path .
            ${'$'}arr = @(dir -Path .)
            ${'$'}meta = @{ ls = 'key_not_alias' }
            gci -Path . | where { ${'$'}_.Length -gt 0 } | select Name
            foreach (${'$'}f in ${'$'}files) {
                Write-Output "${'$'}(cat ${'$'}f)"
                ${'$'}raw = ${'$'}(gc ${'$'}f)
            }
        """.trimIndent()

        val diags = PowerShellEngine.analyzeScriptDiagnostics(script)
        assertTrue(diags.none { it.severity == DiagnosticSeverity.ERROR })

        val aliasTargets = diags
            .filter { it.ruleId == "PSAvoidUsingCmdletAliases" }
            .mapNotNull { it.quickFixTarget }

        assertEquals(1, aliasTargets.count { it == "ls" }) // only '$files = ls', NOT hashtable key 'ls ='
        assertTrue(aliasTargets.contains("dir"))
        assertTrue(aliasTargets.contains("gci"))
        assertTrue(aliasTargets.contains("where"))
        assertTrue(aliasTargets.contains("select"))
        assertTrue(aliasTargets.contains("cat"))
        assertTrue(aliasTargets.contains("gc"))
        // Statement keyword 'foreach ($f in $files)' must NOT be flagged as an alias
        assertFalse(aliasTargets.contains("foreach"))
    }

    @Test
    fun clippingsManager_builtInPowerShellTemplatesProduceValidSyntaxWithoutAliasOrDelimiterErrors() {
        val advFn = ClippingsManager.BUILT_IN_CLIPPINGS.first { it.id == "ps_cmdlet_binding" }
        val expanded = ClippingsManager.expandTemplate(
            templateBody = advFn.templateBody,
            context = ClippingExpansionContext(
                selectedText = "Write-Output \$item",
                fileName = "Invoke-Deploy.ps1",
                userName = "Tester"
            ),
            nowDate = "2026-11-11",
            nowTime = "15:00:00"
        )
        assertTrue(expanded.textToInsert.contains("\$(\$MyInvocation.MyCommand.Name)"))
        assertFalse(expanded.textToInsert.contains("\$({MyInvocation"))

        // Verify ALL built-in PowerShell clippings (including @{...}, @(...), $(...)) have zero syntax errors
        for (clip in ClippingsManager.BUILT_IN_CLIPPINGS.filter { it.id.startsWith("ps_") }) {
            val exp = ClippingsManager.expandTemplate(
                templateBody = clip.templateBody,
                context = ClippingExpansionContext(
                    selectedText = "Write-Verbose 'ok'",
                    fileName = "Sample.ps1",
                    userName = "Tester"
                ),
                nowDate = "2026-11-11",
                nowTime = "15:00:00"
            )
            val diagnostics = PowerShellEngine.analyzeScriptDiagnostics(exp.textToInsert)
            assertTrue(
                "Expected no syntax errors in built-in clipping ${clip.id}, got: $diagnostics",
                diagnostics.none { it.severity == DiagnosticSeverity.ERROR }
            )
        }
    }

    @Test
    fun findReplaceEngine_respectsSelectionRangeExclusivityAndDotMatchesAllFlag() {
        val multiLineText = "BEGIN\nsecret_line_1\nsecret_line_2\nEND"

        val withoutDotAll = FindReplaceEngine.findAllMatches(
            text = multiLineText,
            options = SearchOptions(query = "BEGIN.*END", grepRegex = true, dotMatchesAll = false)
        )
        assertEquals(0, withoutDotAll.size)

        val withDotAll = FindReplaceEngine.findAllMatches(
            text = multiLineText,
            options = SearchOptions(query = "BEGIN.*END", grepRegex = true, dotMatchesAll = true)
        )
        assertEquals(1, withDotAll.size)

        // Selection-only search should not include characters outside [selStart, selEnd)
        val sample = "foo bar foo baz foo"
        val selStart = 4 // "bar foo baz "
        val selEnd = 15
        val selMatches = FindReplaceEngine.findAllMatches(
            text = sample,
            options = SearchOptions(query = "foo", grepRegex = false, searchInSelectionOnly = true),
            selectionRange = selStart until selEnd
        )
        assertEquals(1, selMatches.size)
        assertEquals(8, selMatches.first().range.first)

        val (replaced, count) = FindReplaceEngine.replaceAll(
            text = sample,
            options = SearchOptions(query = "foo", replacement = "FOO", grepRegex = false, searchInSelectionOnly = true),
            selectionRange = selStart until selEnd
        )
        assertEquals(1, count)
        assertEquals("foo bar FOO baz foo", replaced)
    }

    @Test
    fun editorDocument_computesAccurateCursorLineColAndSelectionStatistics() {
        val doc = EditorDocument(
            title = "Test.ps1",
            content = "first line\nsecond line\nthird line",
            selectionStart = 11,
            selectionEnd = 22
        )
        val (ln, col) = doc.cursorLineAndColumn()
        assertEquals(2, ln)
        assertEquals(12, col)

        val stats = doc.selectionStats()
        assertTrue(stats.hasSelection)
        assertEquals(11, stats.charCount)
        assertEquals(2, stats.wordCount)
        assertEquals(1, stats.lineCount)
    }

    @Test
    fun localizationResources_allSixLocalesHaveCompleteStringKeyParity() {
        val resRoot = java.io.File("src/main/res").takeIf { it.isDirectory }
            ?: java.io.File("app/src/main/res")
        assertTrue("Expected Android res directory to exist at ${resRoot.absolutePath}", resRoot.isDirectory)

        val stringEntryRegex = Regex("""<string\s+name="([^"]+)">(.*?)</string>""", RegexOption.DOT_MATCHES_ALL)
        fun extractMap(folderName: String): Map<String, String> {
            val xmlFile = java.io.File(resRoot, "$folderName/strings.xml")
            assertTrue("Missing $folderName/strings.xml", xmlFile.isFile)
            val content = xmlFile.readText(Charsets.UTF_8)
            return stringEntryRegex.findAll(content).associate {
                val key = it.groupValues[1]
                val value = it.groupValues[2].trim()
                assertTrue("Blank translation for '$key' in $folderName/strings.xml", value.isNotEmpty())
                key to value
            }
        }

        val baseMap = extractMap("values")
        val baseKeys = baseMap.keys
        assertTrue("Expected at least 245 localized string keys, got ${baseKeys.size}", baseKeys.size >= 245)

        val requiredNewKeys = setOf(
            "lang_system",
            "lang_en",
            "lang_de",
            "lang_es",
            "lang_it",
            "lang_fr",
            "lang_el",
            "action_rename_document",
            "action_move_tab_left",
            "action_move_tab_right",
            "action_more_options",
            "action_diagnostics",
            "action_command_palette",
            "action_check_updates",
            "action_open_remote_sftp",
            "action_ps_show_command",
            "action_ps_quick_help",
            "action_run_pester",
            "action_toggle_data_grid",
            "action_toggle_live_preview",
            "v150_show_cmd_title",
            "v150_quick_help_title",
            "v150_pester_title",
            "v150_sftp_title",
            "v150_grid_code_view"
        )
        assertTrue("Base strings.xml missing required localized keys", baseKeys.containsAll(requiredNewKeys))

        val localesConfigFile = java.io.File(resRoot, "xml/locales_config.xml")
        assertTrue("Missing xml/locales_config.xml", localesConfigFile.isFile)
        val localesConfigXml = localesConfigFile.readText(Charsets.UTF_8)
        for (tag in listOf("en", "de", "es", "it", "fr", "el")) {
            assertTrue("locales_config.xml missing locale '$tag'", localesConfigXml.contains("android:name=\"$tag\""))
        }

        val fmtSpecRegex = Regex("""%\d+\$[sd]|%[sd]""")
        val locales = listOf("values-de", "values-es", "values-it", "values-fr", "values-el")
        for (localeDir in locales) {
            val localeMap = extractMap(localeDir)
            val localeKeys = localeMap.keys
            val missingInLocale = baseKeys - localeKeys
            val extraInLocale = localeKeys - baseKeys
            assertTrue(
                "Locale $localeDir is missing keys: $missingInLocale",
                missingInLocale.isEmpty()
            )
            assertTrue(
                "Locale $localeDir has unexpected extra keys: $extraInLocale",
                extraInLocale.isEmpty()
            )
            for ((key, enVal) in baseMap) {
                val enSpecs = fmtSpecRegex.findAll(enVal).map { it.value }.sorted().toList()
                val locVal = localeMap.getValue(key)
                val locSpecs = fmtSpecRegex.findAll(locVal).map { it.value }.sorted().toList()
                assertTrue(
                    "Format specifier mismatch in $localeDir for key '$key': expected $enSpecs, got $locSpecs",
                    enSpecs == locSpecs
                )
            }
        }
    }

    @Test
    fun appUpdateEngine_enforcesPlayProtectZeroInstallPermissionHygiene() {
        assertFalse(AppUpdateManagerEngine.isRemoteVersionNewer("1.2.4", "v1.2.3"))
        assertFalse(AppUpdateManagerEngine.isRemoteVersionNewer("1.2.4", "v1.2.4"))
        assertTrue(AppUpdateManagerEngine.isRemoteVersionNewer("1.2.3", "v1.2.4"))
        assertTrue(AppUpdateManagerEngine.isRemoteVersionNewer("1.2.4", "v1.2.5"))

        val manifestFile = java.io.File("src/main/AndroidManifest.xml").takeIf { it.isFile }
            ?: java.io.File("app/src/main/AndroidManifest.xml")
        assertTrue("Expected AndroidManifest.xml at ${manifestFile.absolutePath}", manifestFile.isFile)
        val manifestXml = manifestFile.readText(Charsets.UTF_8)
        assertFalse(
            "AndroidManifest.xml must NEVER declare REQUEST_INSTALL_PACKAGES (triggers Play Protect dropper risk warning)",
            manifestXml.contains("REQUEST_INSTALL_PACKAGES")
        )
        assertFalse(
            "AndroidManifest.xml must not expose apk_updates FileProvider",
            manifestXml.contains("file_provider_paths")
        )

        val engineFile = java.io.File("src/main/java/com/gravityedit/app/domain/engine/AppUpdateManagerEngine.kt").takeIf { it.isFile }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/domain/engine/AppUpdateManagerEngine.kt")
        assertTrue("Expected AppUpdateManagerEngine.kt at ${engineFile.absolutePath}", engineFile.isFile)
        val engineSrc = engineFile.readText(Charsets.UTF_8)
        assertFalse(
            "AppUpdateManagerEngine must not invoke package-archive installer intents",
            engineSrc.contains("application/vnd.android.package-archive")
        )
        assertFalse(
            "AppUpdateManagerEngine must not request unknown app sources settings",
            engineSrc.contains("ACTION_MANAGE_UNKNOWN_APP_SOURCES")
        )
    }

    @Test
    fun nativeMaterial3Controls_enforceOfficialComposeMaterial3Hygiene() {
        val legacyWrapperFile = java.io.File("src/main/java/com/gravityedit/app/ui/components/GravityExpressiveControls.kt").takeIf { it.exists() }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/ui/components/GravityExpressiveControls.kt")
        assertFalse(
            "Custom control wrapper GravityExpressiveControls.kt must not shadow official Material 3 controls",
            legacyWrapperFile.exists()
        )

        val scaffoldFile = java.io.File("src/main/java/com/gravityedit/app/ui/GravityEditScaffold.kt").takeIf { it.isFile }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/ui/GravityEditScaffold.kt")
        assertTrue("Expected GravityEditScaffold.kt at ${scaffoldFile.absolutePath}", scaffoldFile.isFile)
        val scaffoldSrc = scaffoldFile.readText(Charsets.UTF_8)
        assertTrue("Scaffold must use native Material 3 TopAppBar", scaffoldSrc.contains("import androidx.compose.material3.TopAppBar"))
        assertTrue("Scaffold must use native Material 3 SecondaryScrollableTabRow", scaffoldSrc.contains("import androidx.compose.material3.SecondaryScrollableTabRow"))
        assertTrue("Scaffold must use native Material 3 NavigationDrawerItem", scaffoldSrc.contains("import androidx.compose.material3.NavigationDrawerItem"))
        assertTrue("Scaffold must use native Material 3 SingleChoiceSegmentedButtonRow", scaffoldSrc.contains("import androidx.compose.material3.SingleChoiceSegmentedButtonRow"))

        val dialogsFile = java.io.File("src/main/java/com/gravityedit/app/ui/components/DialogsAndTools.kt").takeIf { it.isFile }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/ui/components/DialogsAndTools.kt")
        assertTrue("Expected DialogsAndTools.kt at ${dialogsFile.absolutePath}", dialogsFile.isFile)
        val dialogsSrc = dialogsFile.readText(Charsets.UTF_8)
        assertTrue("Dialogs must use native Material 3 ExposedDropdownMenuBox", dialogsSrc.contains("import androidx.compose.material3.ExposedDropdownMenuBox"))
        assertTrue("Dialogs must use native Material 3 SingleChoiceSegmentedButtonRow", dialogsSrc.contains("import androidx.compose.material3.SingleChoiceSegmentedButtonRow"))
        assertTrue("Dialogs must use native Material 3 ListItem", dialogsSrc.contains("import androidx.compose.material3.ListItem"))
        assertTrue("Dialogs must use native Material 3 Button", dialogsSrc.contains("import androidx.compose.material3.Button"))
    }

    @Test
    fun appUpdateEngine_parseReleaseJsonSelectsAndroidApkOverMacOsAssets() {
        val multiPlatformReleaseJson = org.json.JSONObject(
            """
            {
              "tag_name": "v1.3.3",
              "name": "GravityEdit v1.3.3 — macOS Liquid Glass & Android Release",
              "body": "SHA-256: `0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef`",
              "published_at": "2026-11-22T12:00:00Z",
              "html_url": "https://github.com/petrosvassiliou/GravityEdit/releases/tag/v1.3.3",
              "prerelease": false,
              "assets": [
                {
                  "name": "GravityEdit-macOS-v1.3.3.dmg",
                  "browser_download_url": "https://github.com/petrosvassiliou/GravityEdit/releases/download/v1.3.3/GravityEdit-macOS-v1.3.3.dmg",
                  "size": 14500000
                },
                {
                  "name": "GravityEdit-macOS-v1.3.3.app.zip",
                  "browser_download_url": "https://github.com/petrosvassiliou/GravityEdit/releases/download/v1.3.3/GravityEdit-macOS-v1.3.3.app.zip",
                  "size": 13900000
                },
                {
                  "name": "appcast.xml",
                  "browser_download_url": "https://github.com/petrosvassiliou/GravityEdit/releases/download/v1.3.3/appcast.xml",
                  "size": 1420
                },
                {
                  "name": "GravityEdit-v1.3.3.apk",
                  "browser_download_url": "https://github.com/petrosvassiliou/GravityEdit/releases/download/v1.3.3/GravityEdit-v1.3.3.apk",
                  "size": 11200000
                }
              ]
            }
            """.trimIndent()
        )
        val info = AppUpdateManagerEngine.parseReleaseJson(multiPlatformReleaseJson)
        assertEquals("1.3.3", info.versionName)
        assertEquals(
            "https://github.com/petrosvassiliou/GravityEdit/releases/download/v1.3.3/GravityEdit-v1.3.3.apk",
            info.apkDownloadUrl
        )
        assertEquals(11200000L, info.apkSizeBytes)
        assertEquals(
            "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
            info.expectedSha256
        )
    }

    @Test
    fun editorDocument_synchronizesLanguageExtensionAndPreservesExtensionOnStemRename() {
        assertEquals(
            "GravityWorkbench.txt",
            EditorDocument.titleSynchronizedWithLanguage("GravityWorkbench.ps1", SyntaxLanguage.PLAIN_TEXT)
        )
        assertEquals(
            "GravityWorkbench.ps1",
            EditorDocument.titleSynchronizedWithLanguage("GravityWorkbench.txt", SyntaxLanguage.POWERSHELL)
        )
        assertEquals(
            "ModuleTools.psm1",
            EditorDocument.titleSynchronizedWithLanguage("ModuleTools.psm1", SyntaxLanguage.POWERSHELL)
        )
        assertEquals(
            "Deploy-Cluster.ps1",
            EditorDocument.normalizedRenamedTitle("Inventory.ps1", "Deploy-Cluster")
        )
        assertEquals(
            "Deploy-Cluster.txt",
            EditorDocument.normalizedRenamedTitle("Inventory.ps1", "Deploy-Cluster.txt")
        )

        val diskDoc = EditorDocument(
            title = "Deploy.ps1",
            savedTitle = "Deploy.ps1",
            uriString = "content://com.android.externalstorage.documents/document/primary%3ADeploy.ps1",
            content = "Get-Service",
            savedContent = "Get-Service",
            language = SyntaxLanguage.POWERSHELL
        )
        assertFalse(diskDoc.isDirty)
        val renamedDoc = diskDoc.copy(
            title = EditorDocument.titleSynchronizedWithLanguage(diskDoc.title, SyntaxLanguage.PLAIN_TEXT),
            language = SyntaxLanguage.PLAIN_TEXT
        )
        assertEquals("Deploy.txt", renamedDoc.title)
        assertTrue(renamedDoc.isDirty)
    }

    @Test
    fun canonizeAndLargeDiff_preserveUrlsPercentagesAndFastTrimmedDiffOffsets() {
        val table = "%=ForEach-Object\n?=Where-Object\ngci=Get-ChildItem"
        val input = "Write-Host \"Progress: 100% https://api.local/items?limit=10 ok=${'$'}?\"\ngci | % { ${'$'}_ } | ? { ${'$'}_.Length -gt 0 }"
        val transformed = TextTransformEngine.canonizeReplaceTable(
            text = input,
            tableRaw = table,
            caseSensitive = false,
            wholeWords = true
        )
        assertTrue(transformed.contains("Progress: 100% https://api.local/items?limit=10 ok=\$?"))
        assertTrue(transformed.contains("Get-ChildItem | ForEach-Object { \$_ } | Where-Object { \$_.Length -gt 0 }"))

        val leftLines = (1..1500).map { idx -> "Line-$idx: Get-Service -Name Spooler" }
        val rightLines = leftLines.toMutableList().also {
            it[749] = "Line-750: Restart-Service -Name Spooler -Force"
        }
        val diff = DiffEngine.computeDiffSync(
            leftDocumentId = "left",
            rightDocumentId = "right",
            leftTitle = "Left.ps1",
            rightTitle = "Right.ps1",
            leftText = leftLines.joinToString("\n"),
            rightText = rightLines.joinToString("\n")
        )
        assertEquals(1, diff.modifiedCount)
        assertEquals(0, diff.addedCount)
        assertEquals(0, diff.removedCount)
        val modRow = diff.rows.first { it.changeType == DiffChangeType.MODIFY }
        assertEquals(750, modRow.leftLineNumber)
        assertEquals(750, modRow.rightLineNumber)
        assertTrue(modRow.rightCharHighlights.isNotEmpty())
    }

    @Test
    fun cachedMetricsAndPlainTextFastPath_executeSubMillisecondOnLargeCsv() {
        val csvBody = (1..5000).joinToString("\n") { idx -> "Row-$idx;Informationsverbund;Verwaltung;${idx * 42}" }
        val csvDoc = EditorDocument(
            title = "Informationsverbund_Verwaltung.csv",
            content = csvBody,
            savedContent = csvBody,
            language = SyntaxLanguage.PLAIN_TEXT
        )
        assertEquals(5000, csvDoc.lineCount)
        assertEquals(5000, csvDoc.wordCount)

        val startNs = System.nanoTime()
        repeat(200) {
            assertEquals(5000, csvDoc.lineCount)
            assertEquals(5000, csvDoc.wordCount)
            assertTrue(PowerShellEngine.extractAstSymbols(csvDoc.content, SyntaxLanguage.PLAIN_TEXT).isEmpty())
            assertTrue(PowerShellEngine.extractFoldRegions(csvDoc.content, SyntaxLanguage.PLAIN_TEXT).isEmpty())
        }
        val elapsedMs = (System.nanoTime() - startNs) / 1_000_000.0
        assertTrue("Expected 200 tab-switch metric/outline queries < 50ms, took ${elapsedMs}ms", elapsedMs < 50.0)
    }

    // =========================================================================
    // v1.4.0 TESTS: RUNNER/WORKSHEET, DRY-RUN REPLACE, PRESETS, COLUMN BLOCK & BOOKMARKS
    // =========================================================================

    @Test
    fun powerShellRunnerAndWorksheet_evaluatesPipelinesAndExtractsErrorLocations() {
        val script = """
            ${'$'}svc = [ordered]@{
                Name = 'GravityGateway'
                Port = 8443
            }
            ${'$'}svc | ConvertTo-Json
            Write-Warning 'Certificate expires soon'
            Write-Error 'Connection refused'
        """.trimIndent()

        val result = PowerShellRunnerEngine.executeScript(script)
        assertEquals(1, result.exitCode)
        assertTrue(result.rawCombinedOutput.contains("GravityGateway"))
        assertTrue(result.lines.any { it.stream == ScriptOutputStreamKind.WARNING && it.text.contains("Certificate expires soon") })
        val errLine = result.lines.firstOrNull { it.stream == ScriptOutputStreamKind.STDERR }
        assertNotNull(errLine?.location)
        assertEquals(7, errLine?.location?.lineNumber)

        val loc = PowerShellRunnerEngine.parseExecutionLocation("At /workspace/Deploy.ps1:42 char:9")
        assertEquals(42, loc?.lineNumber)
        assertEquals(9, loc?.columnNumber)

        val docText = "${'$'}sum = 20 + 22\n${'$'}sum"
        val eval = PowerShellRunnerEngine.executeScript(docText)
        val (worksheetText, cursor) = PowerShellRunnerEngine.formatWorksheetInsertion(
            documentText = docText,
            selectionStart = 0,
            selectionEnd = docText.length,
            result = eval
        )
        assertTrue(worksheetText.contains("Worksheet Output"))
        assertTrue(worksheetText.contains("42"))
        assertTrue(cursor > docText.length)
    }

    @Test
    fun multiFileDryRunPreviewAndBatchFolderPipeline_applySelectively() = kotlinx.coroutines.runBlocking {
        val backingFiles = mutableMapOf(
            "mem://alpha" to "gci -Path /etc   \nWrite-Host 'Alpha'  ",
            "mem://beta" to "gci -Path /var   \nWrite-Host 'Beta'"
        )
        val sources = listOf(
            SearchableFileSource(
                uriString = "mem://alpha",
                fileName = "Alpha.ps1",
                relativePath = "Alpha.ps1",
                contentProvider = { backingFiles["mem://alpha"] },
                contentWriter = { updated -> backingFiles["mem://alpha"] = updated; true }
            ),
            SearchableFileSource(
                uriString = "mem://beta",
                fileName = "Beta.ps1",
                relativePath = "Beta.ps1",
                contentProvider = { backingFiles["mem://beta"] },
                contentWriter = { updated -> backingFiles["mem://beta"] = updated; true }
            )
        )

        val opts = SearchOptions(query = """\bgci\b""", replacement = "Get-ChildItem", grepRegex = true, fileFilter = "*.ps1")
        val previews = FindReplaceEngine.previewReplaceAcrossFiles(sources, opts)
        assertEquals(2, previews.size)
        assertTrue(previews[0].lineChanges.first().afterLine.contains("Get-ChildItem"))

        val (modifiedCount, repCount) = FindReplaceEngine.replaceAcrossFiles(
            files = sources,
            options = opts,
            selectedUris = setOf("mem://alpha")
        )
        assertEquals(1, modifiedCount)
        assertEquals(1, repCount)
        assertTrue(backingFiles["mem://alpha"]!!.contains("Get-ChildItem"))
        assertTrue(backingFiles["mem://beta"]!!.contains("gci -Path /var"))

        val preset = com.gravityedit.app.domain.model.SavedTextFactoryPreset.BUILT_IN_PRESETS.first()
        val (batchModified, batchScanned) = TextTransformEngine.runPipelineAcrossFiles(sources, preset.steps, "*.ps1")
        assertEquals(2, batchScanned)
        assertTrue(batchModified >= 1)
        assertTrue(backingFiles["mem://beta"]!!.contains("Get-ChildItem"))
    }

    @Test
    fun columnRectangularBlockBookmarksAndHugeFileMode_behaveDeterministically() {
        val source = "SRV01  Online\nSRV02  Offline\nSRV03  Online"
        val extractSpec = com.gravityedit.app.domain.model.ColumnBlockSpec(1, 3, 1, 5)
        assertEquals("SRV01\nSRV02\nSRV03", TextTransformEngine.extractColumnBlock(source, extractSpec))

        val numbered = TextTransformEngine.applyColumnEdit(
            text = source,
            spec = com.gravityedit.app.domain.model.ColumnBlockSpec(1, 3, 1, 1),
            action = com.gravityedit.app.domain.model.ColumnEditAction.NUMBER_COLUMN,
            insertText = ": ",
            startNumber = 10,
            stepNumber = 10,
            zeroPadWidth = 3
        )
        assertTrue(numbered.contains("010: SRV01"))
        assertTrue(numbered.contains("030: SRV03"))

        var doc = EditorDocument(title = "Notes.ps1", content = "L1\nL2\nL3\nL4\nL5", savedContent = "L1\nL2\nL3\nL4\nL5")
        doc = doc.toggleBookmark(2).toggleBookmark(4)
        assertEquals(2, doc.nextBookmarkedLine(1))
        assertEquals(4, doc.nextBookmarkedLine(2))
        assertEquals(2, doc.nextBookmarkedLine(4))
        assertEquals(2, doc.previousBookmarkedLine(4))

        val hugeDoc = EditorDocument(
            title = "Huge.log",
            content = "2026-11-23 INFO OK\n".repeat(15_000),
            savedContent = ""
        )
        assertTrue(hugeDoc.isLargeFileMode)
    }

    // =========================================================================
    // v1.5.0 TESTS: GIT GUTTER BARS, POWERSHELL TOOLING, DATA GRID, MARKDOWN & SFTP
    // =========================================================================

    @Test
    fun gitGutterLineChangesAndHeadParser_computeExpectedBadgesAndMarkers() {
        assertEquals("main", GitWorkbenchEngine.parseGitHeadContent("ref: refs/heads/main\n"))
        assertEquals("feature/sftp", GitWorkbenchEngine.parseGitHeadContent("ref: refs/heads/feature/sftp"))
        assertEquals("detached@a1b2c3d", GitWorkbenchEngine.parseGitHeadContent("a1b2c3d4e5f60718293a"))

        val base = "Line 1\nLine 2\nLine 3\nLine 4"
        val curr = "Line 1\nLine 2 Modified\nLine 4\nLine 5 Added"
        val gutter = DiffEngine.computeGutterLineChanges(base, curr)
        assertEquals(com.gravityedit.app.domain.model.GutterLineChangeKind.MODIFIED, gutter[2])
        assertEquals(com.gravityedit.app.domain.model.GutterLineChangeKind.ADDED, gutter[4])
    }

    @Test
    fun powerShellShowCommandQuickHelpAndPesterRunner_evaluateDeterministically() {
        val psScript = """
            <#
            .SYNOPSIS
                Syncs inventory nodes across regions.
            #>
            function Sync-InventoryNode {
                param (
                    [Parameter(Mandatory = ${'$'}true)]
                    [ValidateSet('EU', 'US', 'APAC')]
                    [string]${'$'}Region = 'EU',
                    [int]${'$'}BatchSize = 25,
                    [switch]${'$'}DryRun
                )
                Write-Output "${'$'}Region:${'$'}BatchSize"
            }

            Describe 'Inventory Suite' {
                Context 'Validation' {
                    It 'adds batch counts' {
                        ${'$'}sum = 15 + 10
                        ${'$'}sum | Should -Be 25
                    }
                    It 'flags unexpected value' {
                        'Offline' | Should -Be 'Online'
                    }
                }
            }
        """.trimIndent()

        val specs = PowerShellToolingEngine.extractParameterFormSpecs(psScript)
        assertEquals(1, specs.size)
        val spec = specs.first()
        assertEquals("Sync-InventoryNode", spec.commandName)
        assertEquals("Syncs inventory nodes across regions.", spec.synopsis)
        assertEquals(3, spec.parameters.size)
        assertTrue(spec.parameters[0].isMandatory)
        assertEquals(listOf("EU", "US", "APAC"), spec.parameters[0].validateSetOptions)
        assertTrue(spec.parameters[2].isSwitch)

        val cmd = PowerShellToolingEngine.buildInvocationCommand(
            spec = spec,
            values = mapOf("Region" to "EU", "BatchSize" to "50"),
            switchStates = mapOf("DryRun" to true)
        )
        assertEquals("Sync-InventoryNode -Region 'EU' -BatchSize 50 -DryRun", cmd)

        val astTopic = PowerShellToolingEngine.lookupQuickHelp("Sync-InventoryNode", psScript)
        assertEquals("Document AST", astTopic.sourceBadge)
        assertEquals("Invoke-RestMethod", PowerShellToolingEngine.lookupQuickHelp("irm").name)

        val pester = PowerShellToolingEngine.runPesterTests(psScript)
        assertEquals(1, pester.passedCount)
        assertEquals(1, pester.failedCount)
        assertFalse(pester.allPassed)
    }

    @Test
    fun structuredDataGridAndMarkdownPreview_roundTripCsvJsonAndCspHtml() {
        val csv = "Host,Port,Comment\n\"srv-01\",22,\"Quoted \"\"SSH\"\", active\"\n\"srv-02\",2222,\"Line1\nLine2\""
        val csvTable = StructuredDataGridEngine.parseTable(csv, SyntaxLanguage.PLAIN_TEXT, "servers.csv")
        assertNotNull(csvTable)
        assertEquals(listOf("Host", "Port", "Comment"), csvTable!!.headers)
        assertEquals("Quoted \"SSH\", active", csvTable.rows[0][2])
        assertEquals("Line1\nLine2", csvTable.rows[1][2])

        val serializedCsv = StructuredDataGridEngine.serializeTable(csvTable)
        val reparsed = StructuredDataGridEngine.parseTable(serializedCsv, SyntaxLanguage.PLAIN_TEXT, "servers.csv")
        assertEquals(csvTable.rows, reparsed?.rows)

        val json = """[{"service":"auth","ms":45},{"service":"cache","ms":8}]"""
        val jsonTable = StructuredDataGridEngine.parseTable(json, SyntaxLanguage.JSON, "metrics.json")
        assertNotNull(jsonTable)
        assertTrue(jsonTable!!.isJsonArray)
        val sorted = StructuredDataGridEngine.sortTable(jsonTable, columnIndex = 1, ascending = true)
        assertEquals("cache", sorted.rows.first().first())

        val html = MarkdownPreviewRenderer.renderHtml(
            content = "# Title\n\n- [x] Task Done\n\n| A | B |\n| - | - |\n| 1 | 2 |",
            language = SyntaxLanguage.MARKDOWN,
            fileName = "Notes.md",
            isDarkTheme = true
        )
        assertTrue(html.contains("Content-Security-Policy"))
        assertTrue(html.contains("<h1>Title</h1>"))
        assertTrue(html.contains("<table>"))

        assertEquals("/var/www", RemoteSFTPEngine.parentRemotePath("/var/www/scripts/"))
        val remoteLoc = com.gravityedit.app.domain.model.RemoteFileLocation(
            host = "node.example.com",
            port = 2222,
            username = "ops",
            remotePath = "/etc/nginx/nginx.conf"
        )
        assertEquals("sftp://ops@node.example.com:2222/etc/nginx/nginx.conf", remoteLoc.displayBadge)
    }

    @Test
    fun notepadPlusPlusTextFirstDefaultsBookmarksAndLineOperations_behaveDeterministically() {
        // 1. Plain Text is the #1 default language & new document type
        assertEquals(SyntaxLanguage.PLAIN_TEXT, SyntaxLanguage.entries.first())
        val defaultDoc = EditorDocument(title = "Untitled-1.txt")
        assertEquals(SyntaxLanguage.PLAIN_TEXT, defaultDoc.language)

        // 2. Everyday file format detection (.log, .ini/.toml, .sql, .js/.ts, .c/.cpp/.cs, .swift)
        assertEquals(SyntaxLanguage.LOG_FILE, SyntaxLanguage.fromFileName("server.log"))
        assertEquals(SyntaxLanguage.INI_CONFIG, SyntaxLanguage.fromFileName("Cargo.toml"))
        assertEquals(SyntaxLanguage.INI_CONFIG, SyntaxLanguage.fromFileName("nginx.conf"))
        assertEquals(SyntaxLanguage.SQL, SyntaxLanguage.fromFileName("schema.sql"))
        assertEquals(SyntaxLanguage.JAVASCRIPT, SyntaxLanguage.fromFileName("index.ts"))
        assertEquals(SyntaxLanguage.C_FAMILY, SyntaxLanguage.fromFileName("engine.cpp"))
        assertEquals(SyntaxLanguage.SWIFT, SyntaxLanguage.fromFileName("App.swift"))
        assertEquals(SyntaxLanguage.PLAIN_TEXT, SyntaxLanguage.fromFileName("notes.txt"))
        assertEquals(SyntaxLanguage.POWERSHELL, SyntaxLanguage.fromFileName("deploy.ps1"))

        // 3. INI & SQL outline symbols
        val iniSymbols = PowerShellEngine.extractAstSymbols("[general]\nport = 8080\n[database]\nhost = localhost", SyntaxLanguage.INI_CONFIG)
        assertEquals(listOf("general", "database"), iniSymbols.map { it.name })
        val sqlSymbols = PowerShellEngine.extractAstSymbols("CREATE TABLE audit_events (\n  id INT\n);", SyntaxLanguage.SQL)
        assertEquals(listOf("audit_events"), sqlSymbols.map { it.name })

        // 4. Notepad++ Bookmark Line Filtering
        val sampleLog = """
            2026-12-03 10:00:01 [INFO]  Boot complete
            2026-12-03 10:00:04 [ERROR] Disk quota exceeded
            2026-12-03 10:00:07 [INFO]  Heartbeat OK
            2026-12-03 10:00:11 [ERROR] Upstream timeout
        """.trimIndent()
        val matched = TextTransformEngine.bookmarkLinesMatching(
            sampleLog,
            SearchOptions(query = """\[ERROR\]""", grepRegex = true)
        )
        assertEquals(setOf(2, 4), matched)
        val extracted = TextTransformEngine.extractBookmarkedLines(sampleLog, matched)
        assertTrue(extracted.contains("Disk quota exceeded"))
        assertFalse(extracted.contains("Heartbeat OK"))

        val (keptText, keptCount) = TextTransformEngine.keepOnlyBookmarkedLines(sampleLog, matched)
        assertEquals(2, keptCount)
        assertEquals(2, keptText.lines().size)

        val (deletedText, removedCount) = TextTransformEngine.deleteBookmarkedLines(sampleLog, matched)
        assertEquals(2, removedCount)
        assertFalse(deletedText.contains("[ERROR]"))
        assertEquals(setOf(1, 3), TextTransformEngine.invertBookmarks(4, setOf(2, 4)))

        // 5. Notepad++ Line & Blank Operations + Natural Sort
        val (movedDown, newStart, newEnd) = TextTransformEngine.moveLines("Alpha\nBeta\nGamma", 0, 0, moveUp = false)
        assertEquals("Beta\nAlpha\nGamma", movedDown)
        val (movedBackUp, _, _) = TextTransformEngine.moveLines(movedDown, newStart, newEnd, moveUp = true)
        assertEquals("Alpha\nBeta\nGamma", movedBackUp)

        assertEquals("Hello World !", TextTransformEngine.joinLines("Hello   \n   World\n  !"))
        assertEquals("A\n  \nB", TextTransformEngine.removeEmptyLines("A\n\n  \nB", includeWhitespaceOnly = false))
        assertEquals("A\nB", TextTransformEngine.removeEmptyLines("A\n\n  \nB", includeWhitespaceOnly = true))
        assertEquals("foo\nbar", TextTransformEngine.trimLeadingAndTrailingWhitespace("  foo \t\n\t bar  "))
        assertEquals("one two three", TextTransformEngine.eolToSpace("one\ntwo\nthree"))
        assertEquals("one two three", TextTransformEngine.removeUnnecessaryBlankAndEol("  one \n\n   two\t three "))
        assertEquals("file1.txt\nfile2.txt\nfile10.txt", TextTransformEngine.sortLinesNatural("file10.txt\nfile2.txt\nfile1.txt", ascending = true))
    }

    @Test
    fun v180StyleTokensOpenTabsSearchMacrosTabProtectionAndHexHashTools_behaveDeterministically() {
        // 1. Multi-Color Style Token Highlighting (Styles 1..5) & Tab Protection Metadata
        var doc = EditorDocument(
            title = "audit.log",
            content = "2026-12-03 [ERROR] Auth failed\n2026-12-03 [WARN] Retry",
            language = SyntaxLanguage.LOG_FILE,
            isReadOnly = true,
            isPinned = true,
            tabColorTag = com.gravityedit.app.domain.model.TabColorTag.PURPLE
        )
        doc = doc.markToken("ERROR", com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_1)
            .markToken("WARN", com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_2)
            .markToken("ERROR", com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_4)
        assertEquals(null, doc.styledTokens[com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_1])
        assertEquals(setOf("ERROR"), doc.styledTokens[com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_4])
        assertEquals(setOf("WARN"), doc.styledTokens[com.gravityedit.app.domain.model.TokenHighlightStyle.STYLE_2])
        assertEquals(2, doc.totalStyledTokenCount)
        assertEquals(0, doc.clearStyledTokens(null).totalStyledTokenCount)

        // 2. Find & Replace Across All Open Documents (respecting Read-Only lock)
        val writableTab = EditorDocument(title = "Untitled-1.txt", content = "Server=srv-old\nBackup=srv-old")
        val lockedTab = EditorDocument(title = "Locked.conf", content = "Server=srv-old", isReadOnly = true)
        val scratchTab = EditorDocument(title = "Scratchpad.txt", content = "Note: srv-old", isScratchpad = true)
        val openOpts = SearchOptions(query = "srv-old", replacement = "srv-prod", caseSensitive = true, grepRegex = false)

        val groups = FindReplaceEngine.searchAcrossOpenDocuments(listOf(writableTab, lockedTab, scratchTab), openOpts)
        assertEquals(3, groups.size)
        assertEquals(4, groups.sumOf { it.totalMatches })

        val (updatedDocs, modifiedTabs, totalReplaced) = FindReplaceEngine.replaceAcrossOpenDocuments(
            listOf(writableTab, lockedTab, scratchTab),
            openOpts
        )
        assertEquals(2, modifiedTabs)
        assertEquals(3, totalReplaced)
        assertEquals("Server=srv-prod\nBackup=srv-prod", updatedDocs[0].content)
        assertEquals("Server=srv-old", updatedDocs[1].content)
        assertEquals("Note: srv-prod", updatedDocs[2].content)

        // 3. Macro Replay (Built-in + Until EOF + Read-Only Guard)
        val logDoc = EditorDocument(
            title = "service.log",
            content = "  INFO start  \n  ERROR crash  \n\n  WARN disk  \n  ERROR crash  "
        )
        val filterMacro = NotepadPlusPlusToolsEngine.builtInMacros.first()
        val (filteredDoc, execCount) = NotepadPlusPlusToolsEngine.replayMacro(filterMacro, logDoc)
        assertEquals(1, execCount)
        assertEquals("  ERROR crash\n  WARN disk\n  ERROR crash", filteredDoc.content)

        val stepMacro = com.gravityedit.app.domain.model.RecordedMacro(
            name = "Indent Until EOF",
            actions = listOf(
                com.gravityedit.app.domain.model.MacroAction.operation(com.gravityedit.app.domain.model.MacroQuickOperation.INDENT_SELECTION),
                com.gravityedit.app.domain.model.MacroAction.operation(com.gravityedit.app.domain.model.MacroQuickOperation.ADVANCE_NEXT_LINE)
            )
        )
        val (indentedDoc, _) = NotepadPlusPlusToolsEngine.replayMacro(
            macro = stepMacro,
            document = EditorDocument(title = "list.txt", content = "alpha\nbeta\ngamma"),
            untilEndOfFile = true,
            tabWidth = 2
        )
        assertEquals("  alpha\n  beta\n  gamma", indentedDoc.content)

        val (roDoc, roExec) = NotepadPlusPlusToolsEngine.replayMacro(filterMacro, lockedTab)
        assertEquals(0, roExec)
        assertEquals(lockedTab.content, roDoc.content)

        // 4. Hashes, Timestamp/Base/Text Converters & 16-Byte Hex Inspector
        val abcHashes = NotepadPlusPlusToolsEngine.computeHashes("abc")
        assertEquals(3, abcHashes.byteCount)
        assertEquals("900150983cd24fb0d6963f7d28e17f72", abcHashes.md5)
        assertEquals("a9993e364706816aba3e25717850c26c9cd0d89d", abcHashes.sha1)
        assertEquals("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", abcHashes.sha256)

        val epochOut = NotepadPlusPlusToolsEngine.convertTimestampOrDate("1700000000", java.time.ZoneOffset.UTC)
        assertTrue(epochOut.contains("2023-11-14T22:13:20Z"))
        val isoOut = NotepadPlusPlusToolsEngine.convertTimestampOrDate("2023-11-14T22:13:20Z", java.time.ZoneOffset.UTC)
        assertTrue(isoOut.contains("1700000000"))

        val hexStr = NotepadPlusPlusToolsEngine.asciiToHex("Hi!")
        assertEquals("48 69 21", hexStr)
        assertEquals("Hi!", NotepadPlusPlusToolsEngine.hexToAscii(hexStr))

        val baseSummary = NotepadPlusPlusToolsEngine.convertNumberBase("255")
        assertTrue(baseSummary.contains("HEX: 0xFF"))
        assertTrue(baseSummary.contains("BIN: 0b1111 1111"))

        assertEquals("{\"a\":1,\"b\":[2,3]}", NotepadPlusPlusToolsEngine.minifyJson("{\n  \"a\": 1,\n  \"b\": [2, 3]\n}"))
        assertEquals("<root><item id=\"1\"/></root>", NotepadPlusPlusToolsEngine.minifyXml("<root>\n  <item id=\"1\"/>\n</root>"))
        val escaped = NotepadPlusPlusToolsEngine.jsonEscape("Line 1\n\"Quoted\"")
        assertEquals("""Line 1\n\"Quoted\"""", escaped)
        assertEquals("Line 1\n\"Quoted\"", NotepadPlusPlusToolsEngine.jsonUnescape(escaped))
        assertEquals("<tag attr=\"a&b\">", NotepadPlusPlusToolsEngine.htmlEntitiesDecode(NotepadPlusPlusToolsEngine.htmlEntitiesEncode("<tag attr=\"a&b\">")))

        val bomBytes = com.gravityedit.app.domain.model.DocumentEncoding.UTF_8_BOM.encodeBytes("OK\r\n")
        val hexDump = NotepadPlusPlusToolsEngine.formatHexDump(bomBytes)
        assertTrue(hexDump.contains("UTF-8 BOM (EF BB BF)"))
        assertTrue(hexDump.contains("EF BB BF 4F 4B 0D 0A"))
    }

    @Test
    fun foldableAndPhoneWorkspace_enforcesMinimizedLeftPanesAndSelectedFileFocus() {
        val defaultState = com.gravityedit.app.ui.viewmodel.GravityEditUiState()
        assertFalse(
            "NavigationRail must start minimized on Android foldables",
            defaultState.isNavigationRailVisible
        )
        assertFalse(
            "LeftSidebarContent must start minimized on Android foldables",
            defaultState.isLeftSidebarVisible
        )
        assertTrue(
            "Initial editor focus nonce must be positive so selected file content focuses on launch",
            defaultState.editorFocusRequestNonce >= 1L
        )

        val scaffoldFile = java.io.File("src/main/java/com/gravityedit/app/ui/GravityEditScaffold.kt").takeIf { it.isFile }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/ui/GravityEditScaffold.kt")
        assertTrue("Expected GravityEditScaffold.kt", scaffoldFile.isFile)
        val scaffoldSrc = scaffoldFile.readText(Charsets.UTF_8)
        assertTrue(
            "GooglebookDesktopLayout must gate NavigationRail behind uiState.isNavigationRailVisible",
            scaffoldSrc.contains("if (uiState.isNavigationRailVisible)")
        )
        assertTrue(
            "GooglebookDesktopLayout must gate LeftSidebarContent behind uiState.isLeftSidebarVisible",
            scaffoldSrc.contains("if (uiState.isLeftSidebarVisible)")
        )
        assertTrue(
            "DesktopTopActionBar must expose toggleLeftNavigationPanes in navigationIcon",
            scaffoldSrc.contains("viewModel::toggleLeftNavigationPanes")
        )
        assertTrue(
            "AndroidMobileCompactLayout must forward editorFocusRequestNonce to EditorCanvas",
            scaffoldSrc.contains("focusRequestNonce = uiState.editorFocusRequestNonce")
        )

        val canvasFile = java.io.File("src/main/java/com/gravityedit/app/ui/components/EditorCanvas.kt").takeIf { it.isFile }
            ?: java.io.File("app/src/main/java/com/gravityedit/app/ui/components/EditorCanvas.kt")
        assertTrue("Expected EditorCanvas.kt", canvasFile.isFile)
        val canvasSrc = canvasFile.readText(Charsets.UTF_8)
        assertTrue(
            "VirtualizedEditableCodeLine must re-request focus when document.id or focusRequestNonce changes",
            canvasSrc.contains("LaunchedEffect(document.id, focusRequestNonce, isCurrentLine")
        )
    }
}
