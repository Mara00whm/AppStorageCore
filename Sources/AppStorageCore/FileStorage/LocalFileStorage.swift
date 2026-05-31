//
//  LocalFileStorage.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import Foundation

public actor LocalFileStorage: FileStorage {

    // MARK: - Private properties

    private let fileManager: FileManager
    private let rootURL: URL

    // MARK: - Init

    public init(configuration: FileStorageConfiguration = .init(), fileManager: FileManager = .default) throws {
        self.fileManager = fileManager

        let baseURL: URL = try configuration.directory.resolve(fileManager: fileManager)
        let rootURL: URL = baseURL.appendingPathComponent(configuration.folderName, isDirectory: true)
        self.rootURL = rootURL

        try Self.createDirectoryIfNeeded(at: rootURL, fileManager: fileManager)
    }

    // MARK: - Public methods

    public func save(_ data: Data, for key: String) async throws -> URL {
        let url: URL = try makeFileURL(for: key)

        do {
            try Self.createDirectoryIfNeeded(at: rootURL, fileManager: fileManager)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            throw StorageError.fileSystem(error)
        }
    }

    public func readData(for key: String) async throws -> Data {
        let url: URL = try makeFileURL(for: key)

        guard fileManager.fileExists(atPath: url.path) else {
            throw StorageError.fileNotFound(key: key)
        }

        do {
            return try Data(contentsOf: url)
        } catch {
            throw StorageError.fileSystem(error)
        }
    }

    public func fileURL(for key: String) async throws -> URL {
        try makeFileURL(for: key)
    }

    public func containsData(for key: String) async throws -> Bool {
        let url: URL = try makeFileURL(for: key)
        return fileManager.fileExists(atPath: url.path)
    }

    public func removeData(for key: String) async throws {
        let url: URL = try makeFileURL(for: key)

        guard fileManager.fileExists(atPath: url.path) else { return }

        do {
            try fileManager.removeItem(at: url)
        } catch {
            throw StorageError.fileSystem(error)
        }
    }

    public func removeAll() async throws {
        do {
            if fileManager.fileExists(atPath: rootURL.path) {
                try fileManager.removeItem(at: rootURL)
            }

            try Self.createDirectoryIfNeeded(at: rootURL, fileManager: fileManager)
        } catch {
            throw StorageError.fileSystem(error)
        }
    }

}

// MARK: - Private methods

private extension LocalFileStorage {

    func makeFileURL(for key: String) throws -> URL {
        let fileName: String = try FileStorageKeyBuilder.fileName(for: key)
        return rootURL.appendingPathComponent(fileName, isDirectory: false)
    }

    static func createDirectoryIfNeeded(at url: URL, fileManager: FileManager) throws {
        guard fileManager.fileExists(atPath: url.path) == false else { return }

        do {
            try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        } catch {
            throw StorageError.fileSystem(error)
        }
    }
}
