// SPDX-License-Identifier: Apache-2.0
#if os(Android)
import Testing
import AndroidMedia

@Test func mediaFormatRoundTrip() throws {
    let format = try #require(MediaFormat())
    format.set(Int32(48000), for: "sample-rate")
    format.set(Int64(1000000), for: "durationUs")
    format.set("audio/mp4a-latm", for: "mime")
    #expect(format.integer(for: "sample-rate") == 48000)
    #expect(format.long(for: "durationUs") == 1000000)
    #expect(format.string(for: "mime") == "audio/mp4a-latm")
    #expect(format.integer(for: "missing") == nil)
    #expect(MediaExtractor() != nil)
}
#endif
