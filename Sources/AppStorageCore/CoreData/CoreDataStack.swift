//
//  CoreDataStack.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData

public final class CoreDataStack {

    public let persistentContainer: NSPersistentContainer

    // MARK: - Computed properties

    @MainActor
    public var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    // MARK: - Init

    public init(configuration: CoreDataConfiguration) async throws {
        let persistentContainer: NSPersistentContainer = .init(
            name: configuration.name,
            managedObjectModel: configuration.managedObjectModel
        )
        persistentContainer.persistentStoreDescriptions = configuration.persistentStoreDescriptions
        self.persistentContainer = persistentContainer

        try await loadPersistentStores()
        setupViewContext()
    }

    // MARK: - Public methods

    public func newBackgroundContext() -> NSManagedObjectContext {
        let context: NSManagedObjectContext = persistentContainer.newBackgroundContext()
        context.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        context.undoManager = nil
        return context
    }

    public func performBackgroundTask<Result: Sendable>(_ operation: @escaping @Sendable (NSManagedObjectContext) throws -> Result) async throws -> Result {
        let context: NSManagedObjectContext = newBackgroundContext()

        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                do {
                    let result: Result = try operation(context)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: StorageError.coreData(error))
                }
            }
        }
    }

    @MainActor
    public func saveViewContextIfNeeded() throws {
        let context: NSManagedObjectContext = persistentContainer.viewContext

        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            throw StorageError.coreData(error)
        }
    }

}

// MARK: - Private methods

private extension CoreDataStack {

    func loadPersistentStores() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            persistentContainer.loadPersistentStores { _, error in
                if let error {
                    continuation.resume(throwing: StorageError.coreData(error))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func setupViewContext() {
        persistentContainer.viewContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.undoManager = nil
    }
}
