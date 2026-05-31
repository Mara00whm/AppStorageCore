//
//  WriteStorageEndpoint.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData

public struct WriteStorageEndpoint<Input: Sendable, Entity: NSManagedObject, Response: Sendable>: StorageEndpoint, @unchecked Sendable {

    public let operation: StorageOperation = .write

    // MARK: - Private properties

    private let entityName: String
    private let values: [Input]
    private let shouldSave: Bool
    private let predicate: (Input) throws -> NSPredicate?
    private let configure: (Entity, Input, NSManagedObjectContext) throws -> Void
    private let mapper: ([Entity]) throws -> Response

    // MARK: - Init

    public init(entityName: String, values: [Input], shouldSave: Bool = true, predicate: @escaping (Input) throws -> NSPredicate? = { _ in nil }, configure: @escaping (Entity, Input, NSManagedObjectContext) throws -> Void, mapper: @escaping ([Entity]) throws -> Response) {
        self.entityName = entityName
        self.values = values
        self.shouldSave = shouldSave
        self.predicate = predicate
        self.configure = configure
        self.mapper = mapper
    }

    // MARK: - Public methods

    public func execute(in context: NSManagedObjectContext) throws -> Response {
        let entities: [Entity] = try values.map { value in
            let entity: Entity = try existingEntity(for: value, in: context) ?? newEntity(in: context)
            try configure(entity, value, context)
            return entity
        }

        if shouldSave, context.hasChanges {
            try context.save()
        }

        return try mapper(entities)
    }

}

// MARK: - Private methods

private extension WriteStorageEndpoint {

    func existingEntity(for value: Input, in context: NSManagedObjectContext) throws -> Entity? {
        guard let predicate: NSPredicate = try predicate(value) else { return nil }

        let request: NSFetchRequest<Entity> = .init(entityName: entityName)
        request.predicate = predicate
        request.fetchLimit = 1
        request.includesPendingChanges = true

        return try context.fetch(request).first
    }

    func newEntity(in context: NSManagedObjectContext) throws -> Entity {
        guard let entity: Entity = NSEntityDescription.insertNewObject(forEntityName: entityName, into: context) as? Entity else {
            throw StorageError.entityTypeMismatch(name: entityName)
        }

        return entity
    }
}
