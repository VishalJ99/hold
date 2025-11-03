//
//  FileStorage.swift
//  Hold
//
//  JSON file-based storage implementation
//

import Foundation

/// Stores tasks in a local JSON file
class FileStorage: StorageProtocol {
    private let fileURL: URL
    private let fileManager = FileManager.default

    init() {
        // ~/Library/Application Support/com.vishaljain.Hold/task.json
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("com.vishaljain.Hold", isDirectory: true)

        // Create directory if needed
        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)

        self.fileURL = appDirectory.appendingPathComponent("task.json")
    }

    /// Save a task using atomic write (tmp file + rename for safety)
    func save(_ task: Task?) throws {
        if task == nil {
            // Delete file if clearing task
            try clear()
            return
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(task)

        // Atomic write: write to temp file, then rename
        let tempURL = fileURL.appendingPathExtension("tmp")
        try data.write(to: tempURL, options: .atomic)

        // Replace existing file atomically
        if fileManager.fileExists(atPath: fileURL.path) {
            _ = try fileManager.replaceItemAt(fileURL, withItemAt: tempURL)
        } else {
            try fileManager.moveItem(at: tempURL, to: fileURL)
        }
    }

    /// Load the current task from disk
    func load() throws -> Task? {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return nil
        }

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(Task.self, from: data)
    }

    /// Clear the current task (delete file)
    func clear() throws {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return
        }
        try fileManager.removeItem(at: fileURL)
    }
}
