// SPDX-License-Identifier: Apache-2.0
#if os(Android)
import Testing
import AndroidAudio

@Test func audioBuilder() throws {
    let builder = try AudioStreamBuilder()
    AAudioStreamBuilder_setDirection(builder.pointer, Int32(AAUDIO_DIRECTION_OUTPUT))
    AAudioStreamBuilder_setSampleRate(builder.pointer, 48000)
}
#endif
