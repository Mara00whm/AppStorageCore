//
//  CoreDataConfiguration.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData
import Foundation

public struct CoreDataConfiguration {

    public let name: String
    public let managedObjectModel: NSManagedObjectModel
    public let persistentStoreDescriptions: [NSPersistentStoreDescription]

    // MARK: - Init

    public init(name: String, managedObjectModel: NSManagedObjectModel, persistentStoreDescriptions: [NSPersistentStoreDescription]) {
        self.name = name
        self.managedObjectModel = managedObjectModel
        self.persistentStoreDescriptions = persistentStoreDescriptions
    }

    // MARK: - Public methods

    public static func inMemory(name: String, managedObjectModel: NSManagedObjectModel) -> CoreDataConfiguration {
        let description: NSPersistentStoreDescription = .init()
        description.type = NSInMemoryStoreType
        description.shouldAddStoreAsynchronously = false

        return .init(
            name: name,
            managedObjectModel: managedObjectModel,
            persistentStoreDescriptions: [description]
        )
    }

    public static func persistent(name: String, managedObjectModel: NSManagedObjectModel, storeURL: URL) -> CoreDataConfiguration {
        let description: NSPersistentStoreDescription = .init(url: storeURL)
        description.type = NSSQLiteStoreType
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        description.shouldAddStoreAsynchronously = false

        return .init(
            name: name,
            managedObjectModel: managedObjectModel,
            persistentStoreDescriptions: [description]
        )
    }
}
