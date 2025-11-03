//
//  SyncProtocol.swift
//  Hold
//
//  Protocol defining sync interface (CloudKit ready)
//

import Foundation

/// State of sync operation
enum SyncState {
    case offline
    case synced
    case syncing
    case error(Error)
}

/// Protocol for syncing tasks to remote storage
protocol SyncProtocol {
    /// Sync a task to remote storage (async, non-blocking)
    func sync(_ task: Task?) async

    /// Current sync state
    var state: SyncState { get }
}
