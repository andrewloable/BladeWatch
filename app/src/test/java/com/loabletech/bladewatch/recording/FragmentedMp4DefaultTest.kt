package net.bladewatch.app.recording

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.10: clips are written as fragmented MP4 unless the config says no, so a hard
 * kill or a power cut loses the last ~2 s instead of the whole clip.
 */
class FragmentedMp4DefaultTest {

    @Test
    fun absentKey_isFragmented() = assertTrue(RecordingMuxer.fragmentedOrDefault(null))

    @Test
    fun explicitFalse_staysOff() = assertFalse(RecordingMuxer.fragmentedOrDefault(false))

    @Test
    fun explicitTrue_isOn() = assertTrue(RecordingMuxer.fragmentedOrDefault(true))
}
