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
@_exported import CAndroidMedia

/// A native media status, including codec and extractor errors.
public struct MediaError: Error, Sendable, Equatable {
    public let code: Int32
    public init(code: Int32) { self.code = code }
}

/// Owns an AMediaFormat. String and buffer values obtained directly from the
/// handle are valid only until the format is modified or released.
@available(Android 21, *)
public final class MediaFormat {
    public let pointer: OpaquePointer
    public init?() {
        guard let pointer = AMediaFormat_new() else { return nil }
        self.pointer = pointer
    }
    fileprivate init(pointer: OpaquePointer) { self.pointer = pointer }
    deinit { AMediaFormat_delete(pointer) }

    public func integer(for key: String) -> Int32? {
        var value: Int32 = 0
        return AMediaFormat_getInt32(pointer, key, &value) ? value : nil
    }
    public func long(for key: String) -> Int64? {
        var value: Int64 = 0
        return AMediaFormat_getInt64(pointer, key, &value) ? value : nil
    }
    public func string(for key: String) -> String? {
        var value: UnsafePointer<CChar>?
        guard AMediaFormat_getString(pointer, key, &value), let value else { return nil }
        return String(cString: value)
    }
    public func set(_ value: Int32, for key: String) { AMediaFormat_setInt32(pointer, key, value) }
    public func set(_ value: Int64, for key: String) { AMediaFormat_setInt64(pointer, key, value) }
    public func set(_ value: String, for key: String) { AMediaFormat_setString(pointer, key, value) }
}

/// An owned codec. Serialize configuration, buffer operations and shutdown on
/// the control thread. The codec's borrowed buffers are not valid after queueing
/// or releasing their buffer indices.
@available(Android 21, *)
public final class MediaCodec {
    public let pointer: OpaquePointer
    public init?(mime: String, encoder: Bool) {
        guard let pointer = encoder ? AMediaCodec_createEncoderByType(mime) : AMediaCodec_createDecoderByType(mime) else { return nil }
        self.pointer = pointer
    }
    deinit { AMediaCodec_delete(pointer) }
    public func configure(format: MediaFormat, surface: OpaquePointer? = nil, encoder: Bool = false) throws {
        try check(AMediaCodec_configure(pointer, format.pointer, surface, nil, encoder ? UInt32(AMEDIACODEC_CONFIGURE_FLAG_ENCODE) : 0))
    }
    public func start() throws { try check(AMediaCodec_start(pointer)) }
    public func stop() throws { try check(AMediaCodec_stop(pointer)) }
    public func flush() throws { try check(AMediaCodec_flush(pointer)) }
    public var outputFormat: MediaFormat? { AMediaCodec_getOutputFormat(pointer).map { MediaFormat(pointer: $0) } }
    private func check(_ result: media_status_t) throws {
        guard result == AMEDIA_OK else { throw MediaError(code: Int32(result.rawValue)) }
    }
}

/// An owned container extractor. Samples are encoded data and may require a
/// MediaCodec session to produce decoded PCM or video frames.
@available(Android 21, *)
public final class MediaExtractor {
    public let pointer: OpaquePointer
    public init?() {
        guard let pointer = AMediaExtractor_new() else { return nil }
        self.pointer = pointer
    }
    deinit { AMediaExtractor_delete(pointer) }
    /// The file descriptor may be closed after the extractor opens its own source.
    public func open(fileDescriptor: Int32, offset: Int64, length: Int64) throws {
        try check(AMediaExtractor_setDataSourceFd(pointer, fileDescriptor, offset, length))
    }
    public var trackCount: Int { AMediaExtractor_getTrackCount(pointer) }
    public func trackFormat(_ index: Int) -> MediaFormat? {
        guard index >= 0, index < trackCount else { return nil }
        return AMediaExtractor_getTrackFormat(pointer, index).map { MediaFormat(pointer: $0) }
    }
    public func selectTrack(_ index: Int) throws { try check(AMediaExtractor_selectTrack(pointer, index)) }
    public func unselectTrack(_ index: Int) throws { try check(AMediaExtractor_unselectTrack(pointer, index)) }
    public func readSample(into buffer: UnsafeMutableBufferPointer<UInt8>) -> Int {
        AMediaExtractor_readSampleData(pointer, buffer.baseAddress, buffer.count)
    }
    public var sampleTimeMicroseconds: Int64 { AMediaExtractor_getSampleTime(pointer) }
    public var sampleTrack: Int { Int(AMediaExtractor_getSampleTrackIndex(pointer)) }
    public var sampleFlags: UInt32 { AMediaExtractor_getSampleFlags(pointer) }
    public func advance() -> Bool { AMediaExtractor_advance(pointer) }
    public func seek(toMicroseconds timestamp: Int64, mode: SeekMode = AMEDIAEXTRACTOR_SEEK_CLOSEST_SYNC) throws {
        try check(AMediaExtractor_seekTo(pointer, timestamp, mode))
    }
    private func check(_ result: media_status_t) throws {
        guard result == AMEDIA_OK else { throw MediaError(code: Int32(result.rawValue)) }
    }
}

/// An owned media muxer. Add tracks before starting, finish before releasing.
@available(Android 21, *)
public final class MediaMuxer {
    public let pointer: OpaquePointer
    public init?(fileDescriptor: Int32, format: OutputFormat) {
        guard let pointer = AMediaMuxer_new(fileDescriptor, format) else { return nil }
        self.pointer = pointer
    }
    deinit { AMediaMuxer_delete(pointer) }
    public func addTrack(_ format: MediaFormat) throws -> Int {
        let index = AMediaMuxer_addTrack(pointer, format.pointer)
        guard index >= 0 else { throw MediaError(code: Int32(index)) }
        return index
    }
    public func start() throws { try check(AMediaMuxer_start(pointer)) }
    public func finish() throws { try check(AMediaMuxer_stop(pointer)) }
    private func check(_ result: media_status_t) throws {
        guard result == AMEDIA_OK else { throw MediaError(code: Int32(result.rawValue)) }
    }
}

/// Owns an NDK image reader. Each acquired image must be released before the
/// reader is destroyed. The native window borrowed from the reader may be used
/// as a codec output surface while the reader is alive.
@available(Android 24, *)
public final class MediaImageReader {
    public let pointer: OpaquePointer
    public init(width: Int32, height: Int32, format: Int32, maxImages: Int32) throws {
        var reader: OpaquePointer?
        let result = AImageReader_new(width, height, format, maxImages, &reader)
        guard result == AMEDIA_OK, let reader else { throw MediaError(code: Int32(result.rawValue)) }
        pointer = reader
    }
    deinit { AImageReader_delete(pointer) }
    public func window() throws -> OpaquePointer {
        var window: OpaquePointer?
        let result = AImageReader_getWindow(pointer, &window)
        guard result == AMEDIA_OK, let window else { throw MediaError(code: Int32(result.rawValue)) }
        return window
    }
}
#endif
