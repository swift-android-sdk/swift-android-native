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

#if os(Android)
import Testing
import AndroidBinder

@Test func statusHeaderRoundTrip() throws {
    guard #available(Android 31, *) else { return }
    let parcel = Parcel()
    try parcel.writeStatusHeader(Status())
    try parcel.setDataPosition(0)
    let status = try parcel.readStatusHeader()
    let isOk = status.isOk
    #expect(isOk)
}

@Test func serviceSpecificStatusRoundTrip() throws {
    guard #available(Android 31, *) else { return }
    let parcel = Parcel()
    try parcel.writeStatusHeader(Status(serviceSpecific: 42, message: "Binder test"))
    try parcel.setDataPosition(0)
    let status = try parcel.readStatusHeader()
    let isOk = status.isOk
    let serviceSpecificError = status.serviceSpecificError
    let message = status.message
    #expect(!isOk)
    #expect(serviceSpecificError == 42)
    #expect(message == "Binder test")
}

@Test func emptyParcelStatusReadFails() {
    guard #available(Android 31, *) else { return }
    let parcel = Parcel()
    #expect(throws: AndroidBinderError.self) {
        _ = try parcel.readStatusHeader()
    }
}

#if ANDROID_NDK_VERSION_30
@Test func transactionNamesRemainAvailable() throws {
    guard #available(Android 36, *) else { return }
    let definedClass = BinderClass(
        descriptor: "org.swift.androidnative.tests.TransactionNames",
        onCreate: { $0 },
        onDestroy: { _ in },
        onTransact: { _, _, _, _ in 0 }
    )
    let binderClass = try #require(definedClass)
    binderClass.setTransactionCodeToFunctionName(["first", nil, "third"])
    #expect(binderClass.transactionName(for: 1) == "first")
    #expect(binderClass.transactionName(for: 2) == nil)
    #expect(binderClass.transactionName(for: 3) == "third")
    #expect(binderClass.transactionName(for: 4) == nil)
}
#endif
#endif
