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
import AndroidLogging

@Test func testAndroidLoggingImport() {
    let logger = AndroidLogging.Logger(subsystem: "AndroidLoggingTests", category: "direct")
    logger.info("Direct AndroidLogging import")
    logger.log(level: AndroidLogging.OSLogType.debug, "Direct logging level")
}
#endif
