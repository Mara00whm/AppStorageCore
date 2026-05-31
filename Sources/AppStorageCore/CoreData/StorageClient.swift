//
//  StorageClient.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

public protocol StorageClient: AnyObject {
    func execute<Endpoint: StorageEndpoint>(_ endpoint: Endpoint) async throws -> Endpoint.Response
}
