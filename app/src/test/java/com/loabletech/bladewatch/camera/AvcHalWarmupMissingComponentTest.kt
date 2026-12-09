package net.bladewatch.app.camera

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-ot4d.5: on the owner's head unit com.byd.avc has no MainActivity, so the warmup's
 * `am start` fails -- with exit code 0. The failure is read from its output, and the launch is
 * not repeated.
 */
class AvcHalWarmupMissingComponentTest {

    private val started = "Starting: Intent { flg=0x10020000 cmp=com.byd.avc/.MainActivity }"

    /** What the car printed on 2026-12-08. */
    private val missing = started + "\nError type 3\n" +
        "Error: Activity class {com.byd.avc/com.byd.avc.MainActivity} does not exist."

    @Test
    fun launchFailed_onMeasuredError() = assertTrue(AvcHalWarmup.launchFailed(missing))

    @Test
    fun launchFailed_onNormalStart() = assertFalse(AvcHalWarmup.launchFailed(started))

    @Test
    fun launchFailed_onTaskBroughtToFront() = assertFalse(
        AvcHalWarmup.launchFailed(
            "$started\nWarning: Activity not started, its current task has been brought to the front"
        )
    )

    @Test
    fun missingComponent_isLaunchedOnlyOnce() {
        var calls = 0
        val warmup = AvcHalWarmup(runLaunch = { calls++; missing }, sleep = {})
        assertTrue(warmup.warmupAndWait("t"))
        assertTrue(warmup.warmupAndWait("t"))
        assertEquals(1, calls)
        assertTrue(warmup.componentMissing)
    }

    @Test
    fun presentComponent_stillWaits() {
        var slept = 0L
        val warmup = AvcHalWarmup(runLaunch = { started }, sleep = { slept += it })
        assertTrue(warmup.warmupAndWait("t"))
        assertEquals(4000L, slept)
        assertFalse(warmup.componentMissing)
    }

    @Test
    fun waitMsFor_followsTheFlag() {
        assertEquals(4000L, AvcHalWarmup.waitMsFor(false))
        assertEquals(if (AvcHalWarmup.SKIP_WAIT_WHEN_MISSING) 0L else 4000L, AvcHalWarmup.waitMsFor(true))
    }
}
