//
//  StorageError.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import Foundation

public enum StorageError: Error {
    case modelNotFound(name: String)
    case modelLoadingFailed(name: String)
    case entityTypeMismatch(name: String)
    case coreData(Error)
    case invalidFileKey
    case fileNotFound(key: String)
    case fileSystem(Error)
    case invalidMockResponse(expectedType: String)
}

extension StorageError: LocalizedError {

    // MARK: - Computed properties

    public var errorDescription: String? {
        switch self {
        case .modelNotFound(let name):
            return "CoreData model named \(name) was not found."
        case .modelLoadingFailed(let name):
            return "CoreData model named \(name) could not be loaded."
        case .entityTypeMismatch(let name):
            return "CoreData entity named \(name) does not match requested NSManagedObject type."
        case .coreData(let error):
            return error.localizedDescription
        case .invalidFileKey:
            return "File storage key must not be empty."
        case .fileNotFound(let key):
            return "File for key \(key) was not found."
        case .fileSystem(let error):
            return error.localizedDescription
        case .invalidMockResponse(let expectedType):
            return "MockStorageClient returned invalid response. Expected type: \(expectedType)."
        }
    }
}
