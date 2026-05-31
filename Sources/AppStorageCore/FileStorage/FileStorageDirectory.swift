//
//  FileStorageDirectory.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import Foundation

public enum FileStorageDirectory {
    case caches
    case applicationSupport
    case documents
    case temporary
    case custom(URL)
}

extension FileStorageDirectory {

    func resolve(fileManager: FileManager) throws -> URL {
        do {
            switch self {
            case .caches:
                return try fileManager.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            case .applicationSupport:
                return try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            case .documents:
                return try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            case .temporary:
                return fileManager.temporaryDirectory
            case .custom(let url):
                return url
            }
        } catch {
            throw StorageError.fileSystem(error)
        }
    }
}
