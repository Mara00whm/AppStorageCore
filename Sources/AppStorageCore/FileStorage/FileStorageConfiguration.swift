//
//  FileStorageConfiguration.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import Foundation

public struct FileStorageConfiguration {

    public let directory: FileStorageDirectory
    public let folderName: String

    // MARK: - Init

    public init(directory: FileStorageDirectory = .caches, folderName: String = "AppStorageCore") {
        self.directory = directory
        self.folderName = folderName
    }
}
