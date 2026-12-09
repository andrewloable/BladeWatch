package net.bladewatch.app.camera

import net.bladewatch.app.camera.PanoramicCameraGpu.Companion.StallAction
import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * BladeWatch-ot4d.1: what a frame stall calls for depends on whether one of BYD's own apps holds
 * the shared camera at that moment.
 */
class StallActionTest {

    @Test
    fun stallWithNoNativeApp_restartsCamera() =
        assertEquals(StallAction.RESTART_CAMERA, PanoramicCameraGpu.stallAction(false, 0))

    @Test
    fun firstStallWithNativeApp_waits() =
        assertEquals(StallAction.WAIT, PanoramicCameraGpu.stallAction(true, 1))

    @Test
    fun secondStallWithNativeApp_yields() =
        assertEquals(StallAction.YIELD, PanoramicCameraGpu.stallAction(true, 2))
}
