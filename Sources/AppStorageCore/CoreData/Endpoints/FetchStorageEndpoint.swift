//
//  FetchStorageEndpoint.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData

public struct FetchStorageEndpoint<Entity: NSManagedObject, Response: Sendable>: StorageEndpoint, @unchecked Sendable {

    public let operation: StorageOperation = .fetch

    // MARK: - Private properties

    private let entityName: String
    private let predicate: NSPredicate?
    private let sortDescriptors: [NSSortDescriptor]
    private let fetchLimit: Int
    private let includesPendingChanges: Bool
    private let returnsObjectsAsFaults: Bool
    private let mapper: ([Entity]) throws -> Response

    // MARK: - Init

    public init(entityName: String, predicate: NSPredicate? = nil, sortDescriptors: [NSSortDescriptor] = [], fetchLimit: Int = 0, includesPendingChanges: Bool = true, returnsObjectsAsFaults: Bool = false, mapper: @escaping ([Entity]) throws -> Response) {
        self.entityName = entityName
        self.predicate = predicate
        self.sortDescriptors = sortDescriptors
        self.fetchLimit = fetchLimit
        self.includesPendingChanges = includesPendingChanges
        self.returnsObjectsAsFaults = returnsObjectsAsFaults
        self.mapper = mapper
    }

    // MARK: - Public methods

    public func execute(in context: NSManagedObjectContext) throws -> Response {
        let request: NSFetchRequest<Entity> = .init(entityName: entityName)
        request.predicate = predicate
        request.sortDescriptors = sortDescriptors
        request.fetchLimit = fetchLimit
        request.includesPendingChanges = includesPendingChanges
        request.returnsObjectsAsFaults = returnsObjectsAsFaults

        let entities: [Entity] = try context.fetch(request)
        return try mapper(entities)
    }
}
