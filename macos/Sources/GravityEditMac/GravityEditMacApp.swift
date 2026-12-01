import AppKit
import GravityEditCore
import SwiftUI

@MainActor
public final class GravityEditAppDelegate: NSObject, NSApplicationDelegate {
    weak var workspaceViewModel: WorkspaceViewModel?
    public var isInstallingUpdateAndQuitting: Bool = false

    public func applicationDidFinishLaunching(_ notification: Notification) {
        NSWindow.allowsAutomaticWindowTabbing = false
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    public func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
                workspaceViewModel?.mountProjectFolder(url: url)
            } else {
                workspaceViewModel?.openFile(at: url)
            }
        }
    }

    public func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if isInstallingUpdateAndQuitting {
            return .terminateNow
        }
        guard let vm = workspaceViewModel else { return .terminateNow }
        let allow = vm.confirmQuitWithUnsavedDocuments()
        if allow {
            vm.flushSessionSaveSynchronously()
        }
        return allow ? .terminateNow : .terminateCancel
    }

    public func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

@main
public struct GravityEditMacApp: App {
    @NSApplicationDelegateAdaptor(GravityEditAppDelegate.self) private var appDelegate
    @StateObject private var workspaceVM = WorkspaceViewModel()
    @StateObject private var updateManager = SparkleUpdateManager()

    public init() {}

    public var body: some Scene {
        WindowGroup("GravityEdit") {
            GravityEditMainWindow(vm: workspaceVM, updateManager: updateManager)
                .environment(\.locale, workspaceVM.appLanguage.locale)
                .frame(minWidth: 920, minHeight: 580)
                .onAppear {
                    let vm = workspaceVM
                    let delegate = appDelegate
                    delegate.workspaceViewModel = vm
                    updateManager.confirmBeforeQuitHandler = { [weak vm] in
                        vm?.confirmQuitWithUnsavedDocuments() ?? true
                    }
                    updateManager.prepareForImmediateUpdateExitHandler = { [weak vm, weak delegate] in
                        vm?.flushSessionSaveSynchronously()
                        delegate?.isInstallingUpdateAndQuitting = true
                    }
                }
        }
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1260, height: 800)
        .commands {
            GravityEditMenuCommands(vm: workspaceVM, updateManager: updateManager)
        }

        Settings {
            SettingsSceneView(vm: workspaceVM, updateManager: updateManager)
                .environment(\.locale, workspaceVM.appLanguage.locale)
        }
    }
}
