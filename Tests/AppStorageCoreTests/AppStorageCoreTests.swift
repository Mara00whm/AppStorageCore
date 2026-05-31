//
//  AppStorageCoreTests.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData
import XCTest
@testable import AppStorageCore

final class AppStorageCoreTests: XCTestCase {

    func testStorageClientExecutesMockEndpoint() async throws {
        let client: CoreDataStorageClient = try await makeClient()
        let response: String = try await client.execute(MockStorageEndpoint())

        XCTAssertEqual(response, "mock-response")
    }

    func testMockStorageClientReturnsConfiguredResponse() async throws {
        let client: MockStorageClient = .init { _ in
            "mock-value"
        }

        let response: String = try await client.execute(MockStorageEndpoint())

        XCTAssertEqual(response, "mock-value")
        XCTAssertEqual(client.executedOperations, [.custom])
    }

    func testMockStorageClientThrowsInvalidResponseError() async throws {
        let client: MockStorageClient = .init { _ in
            10
        }

        do {
            let _: String = try await client.execute(MockStorageEndpoint())
            XCTFail("Expected invalid mock response error")
        } catch StorageError.invalidMockResponse(let expectedType) {
            XCTAssertEqual(expectedType, "String")
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testWriteAndFetchEndpointsSaveAndReadObjects() async throws {
        let client: CoreDataStorageClient = try await makeClient()
        let values: [TestItem] = [
            .init(id: "2", name: "Second"),
            .init(id: "1", name: "First")
        ]

        let writeEndpoint: WriteStorageEndpoint<TestItem, NSManagedObject, Int> = .init(
            entityName: "TestItem",
            values: values,
            predicate: { NSPredicate(format: "id == %@", $0.id) },
            configure: { entity, value, _ in
                entity.setValue(value.id, forKey: "id")
                entity.setValue(value.name, forKey: "name")
            },
            mapper: { $0.count }
        )

        let savedCount: Int = try await client.execute(writeEndpoint)
        XCTAssertEqual(savedCount, 2)

        let fetchEndpoint: FetchStorageEndpoint<NSManagedObject, [TestItem]> = .init(
            entityName: "TestItem",
            sortDescriptors: [NSSortDescriptor(key: "id", ascending: true)],
            mapper: mapTestItems
        )

        let fetchedValues: [TestItem] = try await client.execute(fetchEndpoint)
        XCTAssertEqual(fetchedValues, [.init(id: "1", name: "First"), .init(id: "2", name: "Second")])
    }

    func testWriteEndpointUpdatesExistingObject() async throws {
        let client: CoreDataStorageClient = try await makeClient()

        _ = try await client.execute(makeWriteEndpoint(values: [.init(id: "1", name: "Old")]))
        _ = try await client.execute(makeWriteEndpoint(values: [.init(id: "1", name: "New")]))

        let fetchEndpoint: FetchStorageEndpoint<NSManagedObject, [TestItem]> = .init(
            entityName: "TestItem",
            mapper: mapTestItems
        )

        let fetchedValues: [TestItem] = try await client.execute(fetchEndpoint)
        XCTAssertEqual(fetchedValues, [.init(id: "1", name: "New")])
    }

    func testDeleteEndpointDeletesObjects() async throws {
        let client: CoreDataStorageClient = try await makeClient()

        _ = try await client.execute(makeWriteEndpoint(values: [.init(id: "1", name: "First"), .init(id: "2", name: "Second")]))

        let deleteEndpoint: DeleteStorageEndpoint<Int> = .init(
            entityName: "TestItem",
            predicate: NSPredicate(format: "id == %@", "1"),
            mapper: { $0 }
        )

        let deletedCount: Int = try await client.execute(deleteEndpoint)
        XCTAssertEqual(deletedCount, 1)

        let fetchEndpoint: FetchStorageEndpoint<NSManagedObject, [TestItem]> = .init(
            entityName: "TestItem",
            mapper: mapTestItems
        )

        let fetchedValues: [TestItem] = try await client.execute(fetchEndpoint)
        XCTAssertEqual(fetchedValues, [.init(id: "2", name: "Second")])
    }

    func testLocalFileStorageSavesReadsAndRemovesData() async throws {
        let rootURL: URL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let storage: LocalFileStorage = try .init(configuration: .init(directory: .custom(rootURL), folderName: "Images"))
        let key: String = "https://example.com/image.png"
        let data: Data = .init("image-data".utf8)

        let savedURL: URL = try await storage.save(data, for: key)
        let savedData: Data = try await storage.readData(for: key)
        let containsSavedData: Bool = try await storage.containsData(for: key)

        XCTAssertTrue(FileManager.default.fileExists(atPath: savedURL.path))
        XCTAssertEqual(savedData, data)
        XCTAssertTrue(containsSavedData)

        try await storage.removeData(for: key)

        let containsRemovedData: Bool = try await storage.containsData(for: key)
        XCTAssertFalse(containsRemovedData)

        try? FileManager.default.removeItem(at: rootURL)
    }

    func testLocalFileStorageRejectsEmptyKey() async throws {
        let rootURL: URL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let storage: LocalFileStorage = try .init(configuration: .init(directory: .custom(rootURL), folderName: "Images"))

        do {
            _ = try await storage.save(Data(), for: " ")
            XCTFail("Expected invalid file key error")
        } catch StorageError.invalidFileKey {
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        try? FileManager.default.removeItem(at: rootURL)
    }
}

private extension AppStorageCoreTests {

    func makeClient() async throws -> CoreDataStorageClient {
        let stack: CoreDataStack = try await .init(configuration: .inMemory(name: "TestModel", managedObjectModel: makeModel()))
        return .init(stack: stack)
    }

    func makeModel() -> NSManagedObjectModel {
        let model: NSManagedObjectModel = .init()
        let entity: NSEntityDescription = .init()
        entity.name = "TestItem"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        let idAttribute: NSAttributeDescription = .init()
        idAttribute.name = "id"
        idAttribute.attributeType = .stringAttributeType
        idAttribute.isOptional = false

        let nameAttribute: NSAttributeDescription = .init()
        nameAttribute.name = "name"
        nameAttribute.attributeType = .stringAttributeType
        nameAttribute.isOptional = false

        entity.properties = [idAttribute, nameAttribute]
        model.entities = [entity]

        return model
    }

    func makeWriteEndpoint(values: [TestItem]) -> WriteStorageEndpoint<TestItem, NSManagedObject, Int> {
        .init(
            entityName: "TestItem",
            values: values,
            predicate: { NSPredicate(format: "id == %@", $0.id) },
            configure: { entity, value, _ in
                entity.setValue(value.id, forKey: "id")
                entity.setValue(value.name, forKey: "name")
            },
            mapper: { $0.count }
        )
    }

    func mapTestItems(_ objects: [NSManagedObject]) throws -> [TestItem] {
        try objects.map { object in
            let id: String = try XCTUnwrap(object.value(forKey: "id") as? String)
            let name: String = try XCTUnwrap(object.value(forKey: "name") as? String)
            return .init(id: id, name: name)
        }
    }
}

private struct TestItem: Equatable, Sendable {
    let id: String
    let name: String
}

private struct MockStorageEndpoint: StorageEndpoint {

    let operation: StorageOperation = .custom

    func execute(in context: NSManagedObjectContext) throws -> String {
        "mock-response"
    }
}
