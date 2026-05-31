//
//  FileStorageKeyBuilder.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import CryptoKit
import Foundation

enum FileStorageKeyBuilder {

    static func fileName(for key: String) throws -> String {
        let trimmedKey: String = key.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedKey.isEmpty == false else {
            throw StorageError.invalidFileKey
        }

        let data: Data = .init(trimmedKey.utf8)
        let digest: SHA256.Digest = SHA256.hash(data: data)

        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
