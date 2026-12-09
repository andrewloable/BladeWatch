package net.bladewatch.app.camera

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-ot4d.2: after a frame stall the shared camera was closed and re-opened every few
 * seconds for as long as it stayed unhealthy. Restarts now back off.
 */
class CameraRestartBackoffTest {

    @Test
    fun firstRestartIsImmediate() = assertEquals(0L, PanoramicCameraGpu.cameraRestartDelayMs(0))

    @Test
    fun delaysDouble() {
        assertEquals(5_000L, PanoramicCameraGpu.cameraRestartDelayMs(1))
        assertEquals(10_000L, PanoramicCameraGpu.cameraRestartDelayMs(2))
        assertEquals(20_000L, PanoramicCameraGpu.cameraRestartDelayMs(3))
    }

    @Test
    fun delayIsCapped() = assertEquals(300_000L, PanoramicCameraGpu.cameraRestartDelayMs(50))

    @Test
    fun neverNegative() {
        for (n in 0..1000) {
            val d = PanoramicCameraGpu.cameraRestartDelayMs(n)
            assertTrue("n=$n gave $d", d in 0L..300_000L)
        }
    }
}
