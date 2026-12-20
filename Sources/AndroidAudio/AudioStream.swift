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
@_exported import CAndroidAudio

/// An AAudio status code returned by a native operation.
public struct AudioError: Error, Sendable, Equatable {
    public let code: Int32
    public init(code: Int32) { self.code = code }
}

/// Owns an AAudio stream builder. Configure the builder before opening a stream.
/// A builder and its streams are intended to be used from an owning control thread.
@available(Android 26, *)
public final class AudioStreamBuilder {
    public let pointer: OpaquePointer

    public init() throws {
        var builder: OpaquePointer?
        let result = AAudio_createStreamBuilder(&builder)
        guard result == AAUDIO_OK, let builder else { throw AudioError(code: result) }
        pointer = builder
    }

    deinit { AAudioStreamBuilder_delete(pointer) }

    public func open() throws -> AudioStream {
        var stream: OpaquePointer?
        let result = AAudioStreamBuilder_openStream(pointer, &stream)
        guard result == AAUDIO_OK, let stream else { throw AudioError(code: result) }
        return AudioStream(pointer: stream)
    }
}

/// Owns an opened AAudio stream. Stop it from the control thread before releasing it.
/// Do not close the stream from an AAudio data or error callback.
@available(Android 26, *)
public final class AudioStream {
    public let pointer: OpaquePointer
    fileprivate init(pointer: OpaquePointer) { self.pointer = pointer }
    deinit { AAudioStream_close(pointer) }

    public var sampleRate: Int32 { AAudioStream_getSampleRate(pointer) }
    public var channelCount: Int32 { AAudioStream_getChannelCount(pointer) }
    public var format: aaudio_format_t { AAudioStream_getFormat(pointer) }
    public var framesPerBurst: Int32 { AAudioStream_getFramesPerBurst(pointer) }
    public var state: aaudio_stream_state_t { AAudioStream_getState(pointer) }

    public func start() throws { try check(AAudioStream_requestStart(pointer)) }
    public func stop() throws { try check(AAudioStream_requestStop(pointer)) }

    public func read(into buffer: UnsafeMutableRawPointer, frames: Int32, timeoutNanoseconds: Int64 = 0) throws -> Int32 {
        let result = AAudioStream_read(pointer, buffer, frames, timeoutNanoseconds)
        guard result >= 0 else { throw AudioError(code: result) }
        return result
    }

    public func write(from buffer: UnsafeRawPointer, frames: Int32, timeoutNanoseconds: Int64 = 0) throws -> Int32 {
        let result = AAudioStream_write(pointer, buffer, frames, timeoutNanoseconds)
        guard result >= 0 else { throw AudioError(code: result) }
        return result
    }

    private func check(_ result: Int32) throws {
        guard result == AAUDIO_OK else { throw AudioError(code: result) }
    }
}
#endif
