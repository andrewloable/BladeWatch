package net.bladewatch.app.camera

import net.bladewatch.app.camera.PanoramicCameraGpu.Companion.ACC_TRANSITION_WINDOW_MS
import net.bladewatch.app.camera.PanoramicCameraGpu.Companion.GL_THREAD_TIMEOUT_MS
import net.bladewatch.app.camera.PanoramicCameraGpu.Companion.GL_THREAD_WARMUP_TIMEOUT_MS
import net.bladewatch.app.monitor.AccReconciler
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.6: on 2026-12-07 glClear blocked 3.7 s as the car powered on, the 3 s GL watchdog
 * exited the camera daemon, and the restart loop that followed took the head unit down. An ACC
 * transition now gets the 10 s warmup timeout; steady state keeps 3 s.
 */
class GlWatchdogAccTransitionTest {

    private val longAgo = 10 * ACC_TRANSITION_WINDOW_MS

    private fun timeout(firstFrame: Boolean = true, restart: Boolean = false, sinceAcc: Long = longAgo, hw: Boolean = false) =
        PanoramicCameraGpu.glTimeoutMs(firstFrame, restart, sinceAcc, hw)

    @Test
    fun `steady state keeps the short timeout`() {
        assertEquals(GL_THREAD_TIMEOUT_MS, timeout())
    }

    @Test
    fun `right after an applied ACC change the long timeout applies`() {
        assertEquals(GL_THREAD_WARMUP_TIMEOUT_MS, timeout(sinceAcc = 0))
        assertEquals(GL_THREAD_WARMUP_TIMEOUT_MS, timeout(sinceAcc = ACC_TRANSITION_WINDOW_MS - 1))
        assertEquals(GL_THREAD_TIMEOUT_MS, timeout(sinceAcc = ACC_TRANSITION_WINDOW_MS))
    }

    @Test
    fun `a transition the daemon has not applied yet gets the long timeout`() {
        // The regression: 2026-12-07 06:56, the daemon still believed OFF while the car was ON.
        assertEquals(GL_THREAD_WARMUP_TIMEOUT_MS, timeout(hw = true))
    }

    @Test
    fun `warmup and camera reopen keep the long timeout`() {
        assertEquals(GL_THREAD_WARMUP_TIMEOUT_MS, timeout(firstFrame = false))
        assertEquals(GL_THREAD_WARMUP_TIMEOUT_MS, timeout(restart = true))
    }

    @Test
    fun `a 3_7 s stall at power-on no longer restarts the daemon`() {
        val verdict = PanoramicCameraGpu.watchdogVerdict(1, 1, 3_700, timeout(hw = true))
        assertEquals(PanoramicCameraGpu.WatchdogVerdict.HEALTHY, verdict)
    }

    @Test
    fun `the hardware shows a transition only when it disagrees or sits at ACC`() {
        assertTrue(AccReconciler.transitionUnderway(believedOn = false, hardwareLevel = 2))
        assertTrue(AccReconciler.transitionUnderway(believedOn = false, hardwareLevel = 3))
        assertTrue(AccReconciler.transitionUnderway(believedOn = true, hardwareLevel = 0))
        assertTrue(AccReconciler.transitionUnderway(believedOn = true, hardwareLevel = 1))
        assertTrue(AccReconciler.transitionUnderway(believedOn = false, hardwareLevel = 1))
        assertFalse(AccReconciler.transitionUnderway(believedOn = true, hardwareLevel = 2))
        assertFalse(AccReconciler.transitionUnderway(believedOn = false, hardwareLevel = 0))
        assertFalse(AccReconciler.transitionUnderway(believedOn = true, hardwareLevel = null))
    }
}
