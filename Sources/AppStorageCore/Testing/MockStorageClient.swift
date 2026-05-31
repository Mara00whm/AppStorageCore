//
//  MockStorageClient.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

public final class MockStorageClient: StorageClient {

    public private(set) var executedOperations: [StorageOperation] = []

    // MARK: - Private properties

    private let handler: @Sendable (any StorageEndpoint) async throws -> Any

    // MARK: - Init

    public init(handler: @escaping @Sendable (any StorageEndpoint) async throws -> Any) {
        self.handler = handler
    }

    // MARK: - Public methods

    public func execute<Endpoint: StorageEndpoint>(_ endpoint: Endpoint) async throws -> Endpoint.Response {
        executedOperations.append(endpoint.operation)

        guard let response: Endpoint.Response = try await handler(endpoint) as? Endpoint.Response else {
            throw StorageError.invalidMockResponse(expectedType: String(describing: Endpoint.Response.self))
        }

        return response
    }
}
