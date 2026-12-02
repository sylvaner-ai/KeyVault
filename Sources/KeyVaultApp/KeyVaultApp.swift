import AppKit
import SwiftUI
import KeyVaultCore

@main
struct KeyVaultApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra {
            VaultPopover()
                .environment(appDelegate.vault)
        } label: {
            MenuBarIcon()
        }
        .menuBarExtraStyle(.window)

        Window("KeyVault", id: "main") {
            MainWindow()
                .environment(appDelegate.vault)
        }
        .defaultSize(width: 1120, height: 680)
        .windowStyle(.hiddenTitleBar)

        Settings {
            SettingsView()
                .environment(appDelegate.vault)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let vault = VaultViewModel()
    let hotkeyManager = GlobalHotkeyManager()
    private var activationPolicyObservers: [NSObjectProtocol] = []
    private var statusItemMenuMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        // Hors d'un .app (swift run), l'icône du Dock vient de cette ressource.
        if let url = Bundle.module.url(forResource: "AppIcon", withExtension: "png"),
           let icon = NSImage(contentsOf: url) {
            NSApp.applicationIconImage = icon
        }
        setupHotkey()
        setupWindowBehavior()
        setupStatusItemMenu()

        NotificationCenter.default.addObserver(
            forName: .hotkeyShortcutChanged, object: nil, queue: .main
        ) { [weak self] note in
            guard let id = note.object as? String else { return }
            Task { @MainActor [weak self] in
                self?.hotkeyManager.register(GlobalHotkeyManager.Shortcut.fromID(id))
            }
        }

        // One synced active environment (ADR 0016): when the active environment
        // changes, refresh so the menu bar + manager follow.
        NotificationCenter.default.addObserver(
            forName: .keyvaultActiveEnvironmentDidChange, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.vault.refresh()
            }
        }

    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    private func setupWindowBehavior() {
        setupActivationPolicyBehavior()
    }

    // The app is a menu-bar accessory (no Dock icon, absent from Cmd+Tab). The
    // manager window is heavy enough that users expect to reach it via Cmd+Tab and
    // the Dock, so promote the app to a regular app while that window is open and
    // demote it back to accessory once it closes.
    private func setupActivationPolicyBehavior() {
        let opened = NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let window = note.object as? NSWindow,
                  window.identifier?.rawValue == "main" else { return }
            window.isMovableByWindowBackground = true
            MainActor.assumeIsolated { self?.updateActivationPolicy() }
        }
        let closed = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let window = note.object as? NSWindow,
                  window.identifier?.rawValue == "main" else { return }
            MainActor.assumeIsolated { self?.updateActivationPolicy(excluding: window) }
        }
        activationPolicyObservers = [opened, closed]
    }

    // `excluded` is the window that is about to close (still listed in NSApp.windows
    // during willClose), so it must not count toward "a manager window is visible".
    private func updateActivationPolicy(excluding excluded: NSWindow? = nil) {
        let managerVisible = NSApp.windows.contains { window in
            window.identifier?.rawValue == "main"
                && window !== excluded
                && window.isVisible
        }
        let desired: NSApplication.ActivationPolicy = managerVisible ? .regular : .accessory
        guard NSApp.activationPolicy() != desired else { return }
        NSApp.setActivationPolicy(desired)
        // Promotion to .regular only surfaces the Dock icon / Cmd+Tab entry once the
        // app is the active app, so reactivate it explicitly.
        if desired == .regular {
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    // MenuBarExtra has no public right-click API, so intercept right-clicks on the
    // status bar item's window and show a Quit menu there.
    private func setupStatusItemMenu() {
        statusItemMenuMonitor = NSEvent.addLocalMonitorForEvents(matching: .rightMouseDown) { event in
            guard let window = event.window,
                  NSStringFromClass(type(of: window)).contains("NSStatusBarWindow"),
                  let contentView = window.contentView else { return event }

            let menu = NSMenu()
            menu.addItem(NSMenuItem(title: "Quitter KeyVault",
                                    action: #selector(NSApplication.terminate(_:)),
                                    keyEquivalent: "q"))
            NSMenu.popUpContextMenu(menu, with: event, for: contentView)
            return nil
        }
    }

    private func setupHotkey() {
        hotkeyManager.onActivate = { [weak self] in
            self?.togglePopover()
        }
        let shortcut = GlobalHotkeyManager.Shortcut.fromID(AppPreferences().hotkeyShortcutID)
        hotkeyManager.register(shortcut)
    }

    // MenuBarExtra exposes no API to open its popover programmatically, so locate
    // the status item's button and synthesize a click — the same toggle a real
    // click performs (opening it, or closing it if already open).
    private func togglePopover() {
        guard let button = statusItemButton() else {
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        button.performClick(nil)
    }

    private func statusItemButton() -> NSStatusBarButton? {
        for window in NSApp.windows
        where NSStringFromClass(type(of: window)).contains("NSStatusBarWindow") {
            if let button = window.contentView?.firstDescendant(ofType: NSStatusBarButton.self) {
                return button
            }
        }
        return nil
    }
}

private extension NSView {
    func firstDescendant<T: NSView>(ofType type: T.Type) -> T? {
        if let match = self as? T { return match }
        for subview in subviews {
            if let found = subview.firstDescendant(ofType: type) { return found }
        }
        return nil
    }
}
