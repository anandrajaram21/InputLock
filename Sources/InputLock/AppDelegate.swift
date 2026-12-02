import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private enum Keys {
        static let preferredUID = "preferredInputUID"
        static let preferredName = "preferredInputName"
        static let enabled = "enabled"
    }

    private var statusItem: NSStatusItem!
    private let defaults = UserDefaults.standard

    private var preferredUID: String? {
        get { defaults.string(forKey: Keys.preferredUID) }
        set { defaults.set(newValue, forKey: Keys.preferredUID) }
    }

    private var enabled: Bool {
        get { defaults.object(forKey: Keys.enabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.enabled) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        updateIcon()

        AudioDevices.observeChanges { [weak self] in self?.enforce() }
        enforce()
    }

    // MARK: - Core logic

    /// If locking is on and the preferred device is connected, make it the default input.
    private func enforce() {
        defer { updateIcon() }
        guard enabled, let uid = preferredUID,
              let preferred = AudioDevices.inputDevices().first(where: { $0.uid == uid }) else { return }
        if AudioDevices.defaultInputDeviceID() != preferred.id {
            AudioDevices.setDefaultInputDevice(preferred.id)
        }
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let devices = AudioDevices.inputDevices()
        let currentID = AudioDevices.defaultInputDeviceID()

        let header = NSMenuItem(title: "Keep Sound Input On", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        for device in devices {
            var title = device.name
            if device.id == currentID { title += "  (current)" }
            let item = NSMenuItem(title: title, action: #selector(selectDevice(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = device
            item.state = device.uid == preferredUID ? .on : .off
            menu.addItem(item)
        }

        // Preferred device remembered but currently unplugged.
        if let uid = preferredUID, !devices.contains(where: { $0.uid == uid }) {
            let name = defaults.string(forKey: Keys.preferredName) ?? uid
            let item = NSMenuItem(title: "\(name)  (disconnected)", action: nil, keyEquivalent: "")
            item.state = .on
            item.isEnabled = false
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let toggle = NSMenuItem(title: "Lock Enabled", action: #selector(toggleEnabled), keyEquivalent: "")
        toggle.target = self
        toggle.state = enabled ? .on : .off
        menu.addItem(toggle)

        let login = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit InputLock", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc private func selectDevice(_ sender: NSMenuItem) {
        guard let device = sender.representedObject as? AudioInputDevice else { return }
        if device.uid == preferredUID {
            preferredUID = nil // clicking the checked device clears the lock
        } else {
            preferredUID = device.uid
            defaults.set(device.name, forKey: Keys.preferredName)
            enabled = true
        }
        enforce()
    }

    @objc private func toggleEnabled() {
        enabled.toggle()
        enforce()
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Couldn't change Launch at Login"
            alert.informativeText = "\(error.localizedDescription)\n\nTry moving InputLock to /Applications first."
            alert.runModal()
        }
    }

    private func updateIcon() {
        let active = enabled && preferredUID != nil
        let symbol = active ? "mic.fill" : "mic.slash"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "InputLock")
        image?.isTemplate = true
        statusItem?.button?.image = image
        statusItem?.button?.toolTip = active
            ? "InputLock: keeping input on \(defaults.string(forKey: Keys.preferredName) ?? "selected device")"
            : "InputLock: not locking"
    }
}
