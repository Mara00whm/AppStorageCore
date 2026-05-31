//
//  StorageEndpoint.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData

public protocol StorageEndpoint: Sendable {
    associatedtype Response: Sendable

    var operation: StorageOperation { get }

    func execute(in context: NSManagedObjectContext) throws -> Response
}

public extension StorageEndpoint {

    var operation: StorageOperation {
        .custom
    }
}
