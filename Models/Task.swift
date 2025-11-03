//
//  Task.swift
//  Hold
//
//  Data model representing a single task
//

import Foundation

/// Represents a task with text content and timestamp
struct Task: Codable, Equatable {
    let text: String
    let timestamp: Date

    init(text: String, timestamp: Date = Date()) {
        self.text = text
        self.timestamp = timestamp
    }
}
