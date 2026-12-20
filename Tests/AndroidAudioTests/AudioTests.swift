//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftAndroidNative open source project
//
// Copyright (c) 2026 Skip.dev and SwiftAndroidNative project authors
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
import AndroidAudio

@Test func audioBuilder() throws {
    let builder = try AudioStreamBuilder()
    AAudioStreamBuilder_setDirection(builder.pointer, Int32(AAUDIO_DIRECTION_OUTPUT))
    AAudioStreamBuilder_setSampleRate(builder.pointer, 48000)
}
#endif
