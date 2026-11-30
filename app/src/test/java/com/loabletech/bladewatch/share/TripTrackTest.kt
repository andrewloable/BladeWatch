package net.bladewatch.app.share

import java.io.File
import java.nio.file.Files
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** BladeWatch-1ux8.7: the downsampled manual-trip path. */
class TripTrackTest {

    private val t0 = 1_796_000_000_000L
    /** About 0.00009 degrees of latitude per 10 m. */
    private fun north(m: Double) = 6.1 + m / 111_195.0

    @Test
    fun `a point is kept for the first fix and 20 m of movement, never for standing still`() {
        val t = TripTrack(null)
        assertTrue(t.onFix(t0, north(0.0), 125.1, 30.0, t0))
        assertFalse("10 m within a minute", t.onFix(t0 + 5_000, north(10.0), 125.1, 30.0, t0 + 5_000))
        assertTrue("25 m", t.onFix(t0 + 10_000, north(25.0), 125.1, 30.0, t0 + 10_000))
        assertFalse("parked 30 s", t.onFix(t0 + 40_000, north(25.0), 125.1, 0.0, t0 + 40_000))
        assertFalse("parked 10 min", t.onFix(t0 + 610_000, north(25.0), 125.1, 0.0, t0 + 610_000))
        assertFalse("GPS jitter of 15 m while parked", t.onFix(t0 + 620_000, north(40.0), 125.1, 0.0, t0 + 620_000))
        assertEquals(listOf(1L, 2L), t.since(0).map { it.seq })
        assertEquals(0.025, t.distanceKm, 0.001)
    }

    @Test
    fun `zero, stale, repeated and out-of-range fixes are ignored`() {
        val t = TripTrack(null)
        assertFalse("(0,0)", t.onFix(t0, 0.0, 0.0, 0.0, t0))
        assertFalse("lat 91", t.onFix(t0, 91.0, 125.1, 0.0, t0))
        assertTrue(t.onFix(t0, 6.1, 125.1, 0.0, t0))
        assertFalse("same fix again", t.onFix(t0, 6.2, 125.2, 0.0, t0))
        assertFalse("a 40 s old fix after the first", t.onFix(t0 + 100_000, 6.3, 125.3, 0.0, t0 + 140_000))
    }

    @Test
    fun `the track survives a restart and a torn last line`() {
        val f = File(Files.createTempDirectory("track").toFile(), "track.jsonl")
        val a = TripTrack(f)
        a.onFix(t0, north(0.0), 125.1, 10.0, t0)
        a.onFix(t0 + 5_000, north(30.0), 125.1, 20.0, t0 + 5_000)
        f.appendText("{\"seq\":3,\"t\":")  // a crash mid-write
        val b = TripTrack(f)
        b.load()
        assertEquals(a.since(0), b.since(0))
        assertEquals(a.distanceKm, b.distanceKm, 1e-9)
        assertTrue("the next point continues the seq", b.onFix(t0 + 10_000, north(60.0), 125.1, 20.0, t0 + 10_000))
        assertEquals(3L, b.lastSeq)
        b.clear()
        assertFalse(f.exists())
        assertEquals(0, b.size)
    }

    /** A share started while parked: the sidecar's last fix is hours old, and is still the position. */
    @Test
    fun `the first point is the last known position, however old`() {
        val t = TripTrack(null)
        val fiveHoursAgo = t0 - 5 * 3_600_000L
        assertTrue(t.onFix(fiveHoursAgo, 6.1, 125.1, 0.0, t0))
        assertEquals(fiveHoursAgo, t.since(0).single().tMs)
        assertFalse("but not a second stale one", t.onFix(fiveHoursAgo + 120_000, 6.2, 125.2, 0.0, t0))
    }
}
