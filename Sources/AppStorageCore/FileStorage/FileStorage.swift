//
//  FileStorage.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import Foundation

public protocol FileStorage: Sendable {
    func save(_ data: Data, for key: String) async throws -> URL
    func readData(for key: String) async throws -> Data
    func fileURL(for key: String) async throws -> URL
    func containsData(for key: String) async throws -> Bool
    func removeData(for key: String) async throws
    func removeAll() async throws
}
