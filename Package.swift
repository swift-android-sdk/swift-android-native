// swift-tools-version: 6.1
//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftAndroidNative open source project
//
// Copyright (c) 2024-2026 Skip.dev and SwiftAndroidNative project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftAndroidNative project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//
import PackageDescription
import class Foundation.FileManager
import class Foundation.ProcessInfo

// Set the `SWIFT_BUILD_DYNAMIC_LIBRARY` environment variable to build all
// library products as dynamic libraries instead of the default automatic
// (static) linking.
let dynamicLibrary = Context.environment["SWIFT_BUILD_DYNAMIC_LIBRARY"] == "1"
let libraryType: Product.Library.LibraryType? = dynamicLibrary ? .dynamic : nil

// Override JNI package
let swiftJavaJNICoreDep: Package.Dependency
if let localPath = Context.environment["SWIFT_JAVA_JNI_CORE_PATH"] {
    swiftJavaJNICoreDep = .package(path: localPath)
} else {
    swiftJavaJNICoreDep = .package(url: "https://github.com/swiftlang/swift-java-jni-core", from: "0.5.1")
}

// Accept both major versions and NDK release names (r27d, r30-beta1).
let ndkVersion: UInt =
    ProcessInfo.processInfo.environment["ANDROID_NDK_VERSION"].flatMap { value in
        let release = value.hasPrefix("r") ? value.dropFirst() : value[...]
        return UInt(release.prefix(while: \.isNumber))
    } ?? 27
let ndkVersionDefine = SwiftSetting.define("ANDROID_NDK_VERSION_" + ndkVersion.description)

// Get Android API version
let sdkVersion = ProcessInfo.processInfo.environment["ANDROID_SDK_VERSION"].flatMap { UInt($0) } ?? 28
let sdkVersionDefine = SwiftSetting.define("ANDROID_SDK_VERSION_" + sdkVersion.description)

// Conditionally enable features
let ndkBinder = sdkVersion >= 29 // binder_ndk Requires API 29

let package = Package(
    name: "swift-android-native",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10),
        .macCatalyst(.v17),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "AndroidSystem", type: libraryType, targets: ["AndroidSystem"]),
        .library(name: "AndroidNative", type: libraryType, targets: ["AndroidNative"]),
        .library(name: "AndroidContext", type: libraryType, targets: ["AndroidContext"]),
        .library(name: "AndroidFileManager", type: libraryType, targets: ["AndroidFileManager"]),
        .library(name: "AndroidLogging", type: libraryType, targets: ["AndroidLogging"]),
        .library(name: "OSLog", type: libraryType, targets: ["OSLog"]),
        .library(name: "AndroidLooper", type: libraryType, targets: ["AndroidLooper"]),
        .library(name: "AndroidChoreographer", type: libraryType, targets: ["AndroidChoreographer"]),
        .library(name: "AndroidManifest", type: libraryType, targets: ["AndroidManifest"]),
        .library(name: "AndroidInput", type: libraryType, targets: ["AndroidInput"]),
        .library(name: "AndroidHardware", type: libraryType, targets: ["AndroidHardware"]),
        .library(name: "AndroidAudio", type: libraryType, targets: ["AndroidAudio"]),
        .library(name: "AndroidMedia", type: libraryType, targets: ["AndroidMedia"]),
    ],
    // "CoreFoundation" gates `AndroidLooper`'s use of `CFRunLoopRunInMode` to
    // drain the dispatch main queue. Off by default: draining goes straight
    // through `_dispatch_main_queue_callback_4CF()` (the same primitive
    // CFRunLoop calls internally), which avoids linking all of Foundation on
    // Android. Enable it to opt back into the CoreFoundation-based drain.
    traits: [
        "CoreFoundation",
        .default(enabledTraits: []),
    ],
    dependencies: [
        swiftJavaJNICoreDep
    ],
    targets: [
        .target(
            name: "CAndroidNDK",
            linkerSettings: [
                .linkedLibrary("android", .when(platforms: [.android])),
                .linkedLibrary("log", .when(platforms: [.android])),
            ]),
        .target(name: "ConcurrencyRuntimeC"),
        .target(name: "CAndroidAudio", linkerSettings: [.linkedLibrary("aaudio", .when(platforms: [.android]))]),
        .target(
            name: "CAndroidMedia",
            linkerSettings: [
                .linkedLibrary("mediandk", .when(platforms: [.android])),
                .linkedLibrary("android", .when(platforms: [.android])),
            ]),
        .target(name: "AndroidAudio", dependencies: [.target(name: "CAndroidAudio", condition: .when(platforms: [.android]))]),
        .target(name: "AndroidMedia", dependencies: [.target(name: "CAndroidMedia", condition: .when(platforms: [.android]))]),
        .testTarget(name: "AndroidAudioTests", dependencies: ["AndroidAudio"]),
        .testTarget(name: "AndroidMediaTests", dependencies: ["AndroidMedia"]),
        .target(
            name: "AndroidSystem",
            dependencies: [
                .target(name: "CAndroidNDK", condition: .when(platforms: [.android]))
            ],
            swiftSettings: [
                .define("SYSTEM_PACKAGE_DARWIN", .when(platforms: [.macOS, .macCatalyst, .iOS, .watchOS, .tvOS, .visionOS])),
                .define("SYSTEM_PACKAGE"),
            ]),
        .testTarget(
            name: "AndroidSystemTests",
            dependencies: [
                "AndroidSystem"
            ]),
        .target(
            name: "AndroidFileManager",
            dependencies: [
                "AndroidSystem",
                .product(name: "SwiftJavaJNICore", package: "swift-java-jni-core"),
                .target(name: "CAndroidNDK", condition: .when(platforms: [.android])),
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ]),
        .testTarget(
            name: "AndroidAssetManagerTests",
            dependencies: [
                "AndroidFileManager"
            ]),
        .testTarget(
            name: "AndroidConfigurationTests",
            dependencies: [
                "AndroidFileManager"
            ]),
        .target(
            name: "AndroidContext",
            dependencies: [
                "AndroidFileManager",
                .product(name: "SwiftJavaJNICore", package: "swift-java-jni-core"),
            ]),
        .testTarget(
            name: "AndroidContextTests",
            dependencies: [
                "AndroidContext",
                .target(name: "OSLog", condition: .when(platforms: [.android])),
            ]),
        .target(
            name: "AndroidLogging",
            dependencies: [
                "AndroidSystem"
            ]),
        .target(name: "OSLog", dependencies: ["AndroidLogging"]),
        .testTarget(
            name: "AndroidLoggingTests",
            dependencies: [
                "AndroidLogging",
                .target(name: "OSLog", condition: .when(platforms: [.android])),
            ]),
        .target(
            name: "AndroidLooper",
            dependencies: [
                "AndroidSystem",
                "AndroidLogging",
                "ConcurrencyRuntimeC",
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ]),
        .testTarget(
            name: "AndroidLooperTests",
            dependencies: [
                "AndroidLooper"
            ]),
        .target(
            name: "AndroidChoreographer",
            dependencies: [
                "AndroidSystem",
                "AndroidLogging",
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ]),
        .testTarget(
            name: "AndroidChoreographerTests",
            dependencies: [
                "AndroidChoreographer"
            ]),

        .target(
            name: "AndroidManifest",
            dependencies: [
                .target(name: "CAndroidNDK", condition: .when(platforms: [.android]))
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ],
            linkerSettings: [
                .linkedLibrary("android", .when(platforms: [.android]))
            ]
        ),
        .target(
            name: "AndroidInput",
            dependencies: [
                .target(name: "CAndroidNDK", condition: .when(platforms: [.android])),
                "AndroidLooper",
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ],
            linkerSettings: [
                .linkedLibrary("android", .when(platforms: [.android]))
            ]
        ),
        .target(
            name: "AndroidHardware",
            dependencies: [
                .target(name: "CAndroidNDK", condition: .when(platforms: [.android])),
                "AndroidLooper",
            ],
            swiftSettings: [
                ndkVersionDefine,
                sdkVersionDefine,
            ],
            linkerSettings: [
                .linkedLibrary("android", .when(platforms: [.android]))
            ]
        ),
        .testTarget(
            name: "AndroidHardwareTests",
            dependencies: [
                "AndroidHardware",
                .target(name: "OSLog", condition: .when(platforms: [.android])),
            ]),
        .target(
            name: "AndroidNative",
            dependencies: [
                .product(name: "SwiftJavaJNICore", package: "swift-java-jni-core"),
                "AndroidFileManager",
                "AndroidLogging",
                "AndroidLooper",
                "AndroidChoreographer",
            ]),
        .testTarget(
            name: "AndroidNativeTests",
            dependencies: [
                "AndroidNative"
            ], resources: [.embedInCode("Resources/sample_resource.txt")]),
    ]
)

if ndkBinder {
    // Add the binder target
    let binderTarget = Target.target(
        name: "AndroidBinder",
        dependencies: [
            "AndroidSystem",
            .target(name: "CAndroidNDK", condition: .when(platforms: [.android])),
            .product(
                name: "SwiftJavaJNICore",
                package: "swift-java-jni-core"
            ),
        ],
        swiftSettings: [
            ndkVersionDefine,
            sdkVersionDefine,
        ],
        linkerSettings: [
            .linkedLibrary("binder_ndk", .when(platforms: [.android]))
        ]
    )
    package.targets.append(binderTarget)
    package.targets.append(
        .testTarget(
            name: "AndroidBinderTests",
            dependencies: ["AndroidBinder"],
            swiftSettings: [ndkVersionDefine]
        ))

    // Add the binder product
    let binderProduct = Product.library(
        name: "AndroidBinder",
        type: libraryType,
        targets: ["AndroidBinder"]
    )
    package.products.append(binderProduct)
}
