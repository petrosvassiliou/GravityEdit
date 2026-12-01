import AppKit
import GravityEditCore
import SwiftUI

public struct SettingsSceneView: View {
    @ObservedObject var vm: WorkspaceViewModel
    @ObservedObject var updateManager: SparkleUpdateManager

    public init(vm: WorkspaceViewModel, updateManager: SparkleUpdateManager) {
        self.vm = vm
        self.updateManager = updateManager
    }

    public var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label(vm.tr(.tabGeneral), systemImage: "gearshape")
                }

            editorTab
                .tabItem {
                    Label(vm.tr(.tabEditor), systemImage: "chevron.left.forwardslash.chevron.right")
                }

            appearanceTab
                .tabItem {
                    Label(vm.tr(.tabAppearance), systemImage: "paintbrush")
                }

            updatesTab
                .tabItem {
                    Label(vm.tr(.tabUpdates), systemImage: "arrow.triangle.2.circlepath")
                }
        }
        .frame(width: 520, height: 350)
        .padding(10)
    }

    private var generalTab: some View {
        Form {
            Picker("\(vm.tr(.interfaceLanguage)):", selection: Binding(
                get: { vm.appLanguage },
                set: { vm.appLanguage = $0 }
            )) {
                ForEach(AppLanguage.allCases) { lang in
                    Text(lang.localizedDisplayName(in: vm.appLanguage)).tag(lang)
                }
            }

            Toggle(vm.tr(.toggleLiveScriptAnalyzer), isOn: $vm.liveScriptAnalyzer)
            Toggle(vm.tr(.toggleRestoreSession), isOn: $vm.restoreSessionOnLaunch)
            Toggle(vm.tr(.toggleAutoReloadClean), isOn: $vm.autoReloadCleanExternalFiles)

            Section(vm.tr(.cliHelperSection)) {
                HStack {
                    Text("gravity file.ps1:42 • gravity --diff a b • pwsh | gravity")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(vm.tr(.copySymlinkCommand)) {
                        vm.copyGravityCLIInstallCommand()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            Section(vm.tr(.aboutSection)) {
                LabeledContent(vm.tr(.versionLabel), value: "v\(MacAutoUpdateEngine.currentAppVersion) (Build \(MacAutoUpdateEngine.currentBuildNumber))")
                LabeledContent(vm.tr(.bundleIdentifierLabel), value: MacAutoUpdateEngine.bundleIdentifier)
            }
        }
        .formStyle(.grouped)
    }

    private var editorTab: some View {
        Form {
            LabeledContent(vm.trf(.fontSizeFormat, vm.fontSize)) {
                Slider(value: $vm.fontSize, in: 9...32, step: 0.5)
                    .frame(width: 200)
            }

            Picker(vm.tr(.tabWidthLabel), selection: $vm.tabWidth) {
                Text(vm.tr(.spaces2)).tag(2)
                Text(vm.tr(.spaces4Standard)).tag(4)
                Text(vm.tr(.spaces8)).tag(8)
            }
            .pickerStyle(.segmented)

            Toggle(vm.tr(.softWrap), isOn: $vm.softWrap)
            Toggle(vm.tr(.lineNumbers), isOn: $vm.showLineNumbers)
            Toggle(vm.tr(.showInvisibles), isOn: $vm.showInvisibles)
            Toggle(vm.tr(.pageGuide), isOn: $vm.showPageGuides)
            Toggle(vm.tr(.highlightCurrentLine), isOn: $vm.highlightCurrentLine)
        }
        .formStyle(.grouped)
    }

    private var appearanceTab: some View {
        Form {
            Picker(vm.tr(.workspaceThemeLabel), selection: Binding(
                get: { vm.themeMode },
                set: { vm.themeMode = $0 }
            )) {
                ForEach(AppearanceThemeMode.allCases) { mode in
                    Text(mode.localizedDisplayName(in: vm.appLanguage)).tag(mode)
                }
            }

            Text(vm.tr(.liquidGlassHigCaption))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .formStyle(.grouped)
    }

    private var updatesTab: some View {
        Form {
            Toggle(vm.tr(.autoCheckUpdates), isOn: $updateManager.automaticallyChecksForUpdates)
            Toggle(vm.tr(.autoDownloadUpdates), isOn: $updateManager.automaticallyDownloadsUpdates)

            Section(vm.tr(.feedAndVerificationSection)) {
                LabeledContent("Appcast", value: MacAutoUpdateEngine.sparkleAppcastFeedURL.absoluteString)
                LabeledContent("SHA-256 / EdDSA", value: "Sparkle 2 + CryptoKit")
                HStack {
                    Spacer()
                    Button(vm.tr(.checkForUpdates)) {
                        NSApplication.shared.windows.first(where: { $0.canBecomeMain })?.makeKeyAndOrderFront(nil)
                        updateManager.openSoftwareUpdateCenter()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .formStyle(.grouped)
    }
}
