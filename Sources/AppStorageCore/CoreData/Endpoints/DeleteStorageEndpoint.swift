//
//  DeleteStorageEndpoint.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData

public struct DeleteStorageEndpoint<Response: Sendable>: StorageEndpoint, @unchecked Sendable {

    public let operation: StorageOperation = .delete

    // MARK: - Private properties

    private let entityName: String
    private let predicate: NSPredicate?
    private let includesSubentities: Bool
    private let shouldSave: Bool
    private let mapper: (Int) throws -> Response

    // MARK: - Init

    public init(entityName: String, predicate: NSPredicate? = nil, includesSubentities: Bool = true, shouldSave: Bool = true, mapper: @escaping (Int) throws -> Response) {
        self.entityName = entityName
        self.predicate = predicate
        self.includesSubentities = includesSubentities
        self.shouldSave = shouldSave
        self.mapper = mapper
    }

    // MARK: - Public methods

    public func execute(in context: NSManagedObjectContext) throws -> Response {
        let request: NSFetchRequest<NSManagedObject> = .init(entityName: entityName)
        request.predicate = predicate
        request.includesSubentities = includesSubentities
        request.includesPendingChanges = true

        let entities: [NSManagedObject] = try context.fetch(request)
        entities.forEach(context.delete)

        if shouldSave, context.hasChanges {
            try context.save()
        }

        return try mapper(entities.count)
    }
}
