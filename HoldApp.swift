//
//  HoldApp.swift
//  Hold
//
//  Main application coordinator
//

import AppKit
import SwiftUI

@main
class HoldApp: NSObject, NSApplicationDelegate {
    // MARK: - Dependencies

    private let hotkeyManager = HotkeyManager()
    private lazy var overlayWindow = OverlayWindow()
    private let storage: StorageProtocol = FileStorage()
    private let sync: SyncProtocol = MockSync()
    private let settingsManager = SettingsManager.shared

    // MARK: - State

    private var currentTask: Task?

    // MARK: - Application Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("[Hold] Application launched")

        // Set app to run as accessory (no Dock icon, but in menu bar)
        NSApp.setActivationPolicy(.accessory)

        // Load settings and register hotkey
        let settings = settingsManager.loadSettings()
        setupHotkey(keyCode: settings.keyCode, modifiers: settings.modifiers)

        // Load current task from storage
        loadCurrentTask()

        print("[Hold] Ready. Press Cmd+Shift+Enter to set task.")
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkeyManager.unregister()
        print("[Hold] Application terminated")
    }

    // MARK: - Hotkey Setup

    private func setupHotkey(keyCode: UInt32, modifiers: UInt32) {
        hotkeyManager.delegate = self

        let success = hotkeyManager.register(keyCode: keyCode, modifiers: modifiers)

        if !success {
            // Show alert about Accessibility permission
            DispatchQueue.main.async {
                self.showAccessibilityPermissionAlert()
            }
        }
    }

    private func showAccessibilityPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = "Hold needs Accessibility permission to register global hotkeys.\n\nPlease grant permission in System Settings > Privacy & Security > Accessibility."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Quit")

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            // Open System Settings to Accessibility pane
            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        }
        NSApp.terminate(nil)
    }

    // MARK: - Task Management

    private func loadCurrentTask() {
        do {
            currentTask = try storage.load()
            if let task = currentTask {
                print("[Hold] Loaded task: \"\(task.text)\"")
            } else {
                print("[Hold] No task loaded")
            }
        } catch {
            print("[Hold] Failed to load task: \(error)")
        }
    }

    private func saveTask(_ task: Task?) {
        currentTask = task

        do {
            try storage.save(task)
            if let task = task {
                print("[Hold] Saved task: \"\(task.text)\"")
            } else {
                print("[Hold] Cleared task")
            }

            // Sync asynchronously (non-blocking)
            Task {
                await sync.sync(task)
            }
        } catch {
            print("[Hold] Failed to save task: \(error)")
        }
    }
}

// MARK: - HotkeyDelegate

extension HoldApp: HotkeyDelegate {
    func hotkeyPressed() {
        print("[Hold] Hotkey pressed - showing overlay")
        overlayWindow.delegate = self
        overlayWindow.show()
    }
}

// MARK: - OverlayDelegate

extension HoldApp: OverlayDelegate {
    func taskSubmitted(_ text: String) {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedText.isEmpty {
            // Empty text = clear current task
            saveTask(nil)
        } else {
            // Create new task with current timestamp
            let task = Task(text: trimmedText, timestamp: Date())
            saveTask(task)
        }

        overlayWindow.dismiss()
    }
}
