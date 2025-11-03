//
//  StorageProtocol.swift
//  Hold
//
//  Protocol defining task storage interface
//

import Foundation

/// Protocol for persisting tasks
protocol StorageProtocol {
    /// Save a task (nil clears the current task)
    func save(_ task: Task?) throws

    /// Load the current task
    func load() throws -> Task?

    /// Clear the current task
    func clear() throws
}
