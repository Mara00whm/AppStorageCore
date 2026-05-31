//
//  CoreDataStorageClient.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

public final class CoreDataStorageClient: StorageClient {

    // MARK: - Private properties

    private let stack: CoreDataStack

    // MARK: - Init

    public init(stack: CoreDataStack) {
        self.stack = stack
    }

    // MARK: - Public methods

    public func execute<Endpoint: StorageEndpoint>(_ endpoint: Endpoint) async throws -> Endpoint.Response {
        try await stack.performBackgroundTask { context in
            try endpoint.execute(in: context)
        }
    }
}
