//
//  Settings.swift
//  Hold
//
//  Manages hotkey configuration
//

import Foundation
import Carbon

/// Configuration for the global hotkey
struct HotkeySettings: Codable {
    var keyCode: UInt32        // Virtual key code
    var modifiers: UInt32      // Modifier flags

    /// Default: Cmd+Shift+Enter
    static let `default` = HotkeySettings(
        keyCode: UInt32(kVK_Return),        // 36
        modifiers: UInt32(cmdKey | shiftKey) // 1179648
    )
}

/// Manages app settings (hotkey configuration)
class SettingsManager {
    static let shared = SettingsManager()

    private let settingsURL: URL
    private let fileManager = FileManager.default

    private init() {
        // ~/Library/Application Support/com.vishaljain.Hold/settings.json
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("com.vishaljain.Hold", isDirectory: true)

        // Create directory if needed
        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)

        self.settingsURL = appDirectory.appendingPathComponent("settings.json")
    }

    /// Load settings from disk, or return defaults if file doesn't exist
    func loadSettings() -> HotkeySettings {
        guard fileManager.fileExists(atPath: settingsURL.path) else {
            // Create default settings file
            saveSettings(.default)
            return .default
        }

        do {
            let data = try Data(contentsOf: settingsURL)
            let settings = try JSONDecoder().decode(HotkeySettings.self, from: data)
            return settings
        } catch {
            print("[Settings] Failed to load settings: \(error). Using defaults.")
            return .default
        }
    }

    /// Save settings to disk
    func saveSettings(_ settings: HotkeySettings) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(settings)
            try data.write(to: settingsURL, options: .atomic)
        } catch {
            print("[Settings] Failed to save settings: \(error)")
        }
    }
}
