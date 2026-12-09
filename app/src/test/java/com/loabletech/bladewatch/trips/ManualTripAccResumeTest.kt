package net.bladewatch.app.trips

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.8: a manual trip paused at ACC OFF stayed paused for six hours of driving
 * because the ACC ON was lost to a camera-daemon restart (trip 1857, 2026-12-07). The hardware
 * reading now resumes it -- but only a definite ON may, never an unknown or parked reading.
 */
class ManualTripAccResumeTest {

    private fun resume(active: Boolean, paused: Boolean, level: Int?) =
        TripAnalyticsManager.shouldResumeOnHardwareAcc(active, paused, level)

    @Test
    fun `a paused manual trip resumes when the hardware reads ON`() {
        // The regression: nothing resumed it before.
        assertTrue(resume(active = true, paused = true, level = 2))
    }

    @Test
    fun `OK counts as on`() {
        assertTrue(resume(active = true, paused = true, level = 3))
    }

    @Test
    fun `OFF, ACC and an unknown reading never resume`() {
        assertFalse(resume(active = true, paused = true, level = 0))
        assertFalse(resume(active = true, paused = true, level = 1))
        assertFalse(resume(active = true, paused = true, level = null))
    }

    @Test
    fun `a trip that is already recording is left alone`() {
        assertFalse(resume(active = true, paused = false, level = 2))
    }

    @Test
    fun `no manual trip, nothing to resume`() {
        assertFalse(resume(active = false, paused = true, level = 2))
    }
}
