// swift-tools-version: 6.2
//
//  Package.swift
//  AppStorageCore
//
//  Created by Марат Саляхетдинов on 31.05.2026.
//

import PackageDescription

let package = Package(
    name: "AppStorageCore",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "AppStorageCore",
            targets: ["AppStorageCore"]
        ),
    ],
    targets: [
        .target(
            name: "AppStorageCore"
        ),
        .testTarget(
            name: "AppStorageCoreTests",
            dependencies: ["AppStorageCore"]
        ),
    ]
)
