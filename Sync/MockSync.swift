//
//  MockSync.swift
//  Hold
//
//  Stub implementation for MVP (no actual syncing)
//  Replace with CloudKitSync in Phase 2
//

import Foundation

/// Mock sync implementation for MVP (does nothing except log)
class MockSync: SyncProtocol {
    var state: SyncState = .offline

    /// Pretend to sync (just logs to console)
    func sync(_ task: Task?) async {
        if let task = task {
            print("[MockSync] Would sync task: \"\(task.text)\" at \(task.timestamp)")
        } else {
            print("[MockSync] Would clear remote task")
        }
        // No actual syncing in MVP
    }
}
