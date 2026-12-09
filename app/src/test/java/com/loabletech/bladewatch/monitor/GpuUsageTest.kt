package net.bladewatch.app.monitor

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** BladeWatch-di3g.9: GPU usage is a reading or nothing; it is never made up from the clock. */
class GpuUsageTest {

    /** Regression: this case used to be shown as 92.3 % (600 MHz / an assumed 650 MHz). */
    @Test
    fun gpuUsage_noCounterReadable_isNotMeasured() = assertNull(gpuUsage(-1, -1, null))

    @Test
    fun gpuUsage_busyPercentage_isUsed() = assertEquals(37.0, gpuUsage(-1, 37, null)!!, 1e-9)

    @Test
    fun gpuUsage_busyLine_isUsed() = assertEquals(25.0, gpuUsage(-1, -1, "250 1000")!!, 1e-9)

    @Test
    fun gpuUsage_loadWinsAndAnIdleGpuIsAReading() {
        assertEquals(12.0, gpuUsage(12, 37, "250 1000")!!, 1e-9)
        assertEquals(0.0, gpuUsage(0, -1, null)!!, 1e-9)
    }

    @Test
    fun gpuUsage_unreadableBusyLine_isNotMeasured() {
        assertNull(gpuUsage(-1, -1, "garbage"))
        assertNull(gpuUsage(-1, -1, "5 0"))
        assertNull(gpuUsage(-1, 250, ""))
    }
}
