//
//  HotkeyManager.swift
//  Hold
//
//  Manages global hotkey registration using Carbon API
//

import Foundation
import Carbon
import AppKit

/// Delegate for hotkey events
protocol HotkeyDelegate: AnyObject {
    func hotkeyPressed()
}

/// Manages global hotkey registration
class HotkeyManager {
    weak var delegate: HotkeyDelegate?

    private var eventHotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    deinit {
        unregister()
    }

    /// Register a global hotkey
    /// - Returns: true if successful, false if failed (e.g., permission denied)
    func register(keyCode: UInt32, modifiers: UInt32) -> Bool {
        // Unregister existing hotkey if any
        unregister()

        // Check Accessibility permission
        guard checkAccessibilityPermission() else {
            print("[Hotkey] Accessibility permission not granted")
            return false
        }

        // Create hotkey ID
        let hotKeyID = EventHotKeyID(
            signature: OSType(("HOLD" as NSString).utf8String!.withMemoryRebound(to: UInt8.self, capacity: 4) { $0.load(as: UInt32.self) }),
            id: 1
        )

        // Register hotkey with Carbon
        var eventHotKey: EventHotKeyRef?
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetEventDispatcherTarget(),
            0,
            &eventHotKey
        )

        guard status == noErr, let hotKey = eventHotKey else {
            print("[Hotkey] Failed to register hotkey: \(status)")
            return false
        }

        self.eventHotKeyRef = hotKey

        // Install event handler
        var eventTypes = [EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))]
        InstallEventHandler(GetEventDispatcherTarget(), { (_, event, userData) -> OSStatus in
            guard let userData = userData else { return OSStatus(eventNotHandledErr) }
            let manager = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
            manager.delegate?.hotkeyPressed()
            return noErr
        }, 1, &eventTypes, Unmanaged.passUnretained(self).toOpaque(), &eventHandler)

        print("[Hotkey] Registered: keyCode=\(keyCode), modifiers=\(modifiers)")
        return true
    }

    /// Unregister the current hotkey
    func unregister() {
        if let ref = eventHotKeyRef {
            UnregisterEventHotKey(ref)
            eventHotKeyRef = nil
        }
        if let handler = eventHandler {
            RemoveEventHandler(handler)
            eventHandler = nil
        }
    }

    /// Check if Accessibility permission is granted
    func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
