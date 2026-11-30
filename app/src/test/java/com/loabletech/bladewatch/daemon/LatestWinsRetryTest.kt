package net.bladewatch.app.daemon

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** BladeWatch-4eop: an ACC notification is retried, and a newer one wins. */
class LatestWinsRetryTest {

    @Test
    fun `a send failing twice is retried until it succeeds`() {
        val sleeps = ArrayList<Long>()
        val r = LatestWinsRetry(attempts = 5, delayMs = 2000) { sleeps.add(it) }
        var calls = 0
        assertTrue(r.run(r.begin()) { ++calls == 3 })
        assertEquals(3, calls)
        assertEquals(listOf(2000L, 2000L), sleeps)
    }

    @Test
    fun `it gives up after the last attempt`() {
        val r = LatestWinsRetry(attempts = 3, delayMs = 1) {}
        var calls = 0
        assertFalse(r.run(r.begin()) { calls++; false })
        assertEquals(3, calls)
    }

    /** A retried OFF must never land after the ON that followed it. */
    @Test
    fun `a newer send stops an older one still retrying`() {
        val r = LatestWinsRetry(attempts = 5, delayMs = 1) {}
        val off = r.begin()
        var offCalls = 0
        val result = r.run(off) {
            offCalls++
            if (offCalls == 2) r.begin() // the ON arrives while the OFF is retrying
            false
        }
        assertFalse(result)
        assertEquals("stopped right after the newer send began", 2, offCalls)
    }
}
