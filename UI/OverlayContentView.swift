//
//  OverlayContentView.swift
//  Hold
//
//  SwiftUI view for the task entry overlay
//

import SwiftUI

/// SwiftUI content view for the overlay window
struct OverlayContentView: View {
    @FocusState private var isFocused: Bool
    @State private var taskText: String = ""

    var onSubmit: (String) -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Text field (styled per ui.md:508-539)
            TextField("What are you holding?", text: $taskText)
                .textFieldStyle(.plain)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(.primary)
                .focused($isFocused)
                .padding(.horizontal, 16)
                .padding(.vertical, 18)
                .frame(width: 576, height: 60)
                .background(Color(nsColor: .windowBackgroundColor))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                )
                .onSubmit {
                    onSubmit(taskText)
                    taskText = "" // Clear for next use
                }
        }
        .padding(32) // 32pt padding all sides per ui.md:354
        .frame(width: 640, minHeight: 200) // Per ui.md:349-355
        .background(.ultraThinMaterial) // Apple blur effect per ui.md:302
        .cornerRadius(12) // Per ui.md:352
        .onAppear {
            isFocused = true // Auto-focus on appear
        }
        .onExitCommand {
            onCancel() // ESC key dismisses per ux.md:146
        }
    }
}
