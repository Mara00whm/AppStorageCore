//
//  CoreDataModelLoader.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CoreData
import Foundation

public enum CoreDataModelLoader {

    // MARK: - Public methods

    public static func loadModel(named name: String, bundle: Bundle = .main) throws -> NSManagedObjectModel {
        guard let modelURL: URL = bundle.url(forResource: name, withExtension: "momd") ?? bundle.url(forResource: name, withExtension: "mom") else {
            throw StorageError.modelNotFound(name: name)
        }

        guard let model: NSManagedObjectModel = .init(contentsOf: modelURL) else {
            throw StorageError.modelLoadingFailed(name: name)
        }

        return model
    }
}
