//
//  OverlayWindow.swift
//  Hold
//
//  NSPanel-based floating overlay window with backdrop
//

import AppKit
import SwiftUI

/// Delegate for overlay window events
protocol OverlayDelegate: AnyObject {
    func taskSubmitted(_ text: String)
}

/// Floating overlay window for task entry
class OverlayWindow: NSPanel {
    weak var delegate: OverlayDelegate?

    private var hostingView: NSHostingView<OverlayContentView>?
    private var backdropWindow: NSWindow?
    private var isVisible = false

    init() {
        // Create invisible panel (will be shown on demand)
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 200),
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        // Panel configuration per ui.md:547-553
        self.level = .floating
        self.isFloatingPanel = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.backgroundColor = .clear
        self.hasShadow = false
        self.isOpaque = false

        setupContent()
    }

    private func setupContent() {
        let contentView = OverlayContentView(
            onSubmit: { [weak self] text in
                self?.delegate?.taskSubmitted(text)
            },
            onCancel: { [weak self] in
                self?.dismiss()
            }
        )

        let hostingView = NSHostingView(rootView: contentView)
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        self.contentView = hostingView
        self.hostingView = hostingView
    }

    /// Show the overlay window with animation
    func show() {
        guard !isVisible else { return }

        // Show backdrop
        showBackdrop()

        // Center on current screen
        if let screen = NSScreen.main {
            let screenRect = screen.visibleFrame
            let windowRect = NSRect(
                x: screenRect.midX - 320, // Half of 640pt width
                y: screenRect.midY - 100, // Half of 200pt height
                width: 640,
                height: 200
            )
            self.setFrame(windowRect, display: true)
        }

        // Animate appearance (per ui.md:696-709)
        self.alphaValue = 0.0
        self.setFrameOrigin(NSPoint(
            x: self.frame.origin.x,
            y: self.frame.origin.y - 10 // Slight offset for scale effect
        ))

        self.makeKeyAndOrderFront(nil)

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2 // 200ms per ui.md:697
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            self.animator().alphaValue = 1.0
            self.animator().setFrameOrigin(NSPoint(
                x: self.frame.origin.x,
                y: self.frame.origin.y + 10 // Return to center
            ))
        })

        isVisible = true
    }

    /// Dismiss the overlay window with animation
    func dismiss() {
        guard isVisible else { return }

        // Animate dismissal (per ui.md:703-709)
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.15 // 150ms per ui.md:705
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            self.animator().alphaValue = 0.0
            self.animator().setFrameOrigin(NSPoint(
                x: self.frame.origin.x,
                y: self.frame.origin.y - 10 // Slight downward movement
            ))
        }, completionHandler: {
            self.orderOut(nil)
            self.hideBackdrop()
            self.isVisible = false
        })
    }

    // MARK: - Backdrop

    private func showBackdrop() {
        guard let screen = NSScreen.main else { return }

        // Create backdrop window (per ui.md:430-435)
        let backdrop = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        backdrop.level = .floating
        backdrop.backgroundColor = NSColor.black.withAlphaComponent(0.4) // 40% opacity per ui.md:432
        backdrop.isOpaque = false
        backdrop.ignoresMouseEvents = false
        backdrop.hasShadow = false

        // Click to dismiss
        let clickGesture = NSClickGestureRecognizer(target: self, action: #selector(backdropClicked))
        backdrop.contentView?.addGestureRecognizer(clickGesture)

        backdropWindow = backdrop

        // Fade in backdrop
        backdrop.alphaValue = 0.0
        backdrop.makeKeyAndOrderFront(nil)
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            backdrop.animator().alphaValue = 1.0
        })
    }

    private func hideBackdrop() {
        guard let backdrop = backdropWindow else { return }

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.15
            backdrop.animator().alphaValue = 0.0
        }, completionHandler: {
            backdrop.orderOut(nil)
            self.backdropWindow = nil
        })
    }

    @objc private func backdropClicked() {
        dismiss() // Click outside dismisses per ux.md:435
    }
}
