package net.bladewatch.app.share

import java.io.File
import java.nio.file.Files
import net.bladewatch.app.config.SecretConfigStore
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** BladeWatch-1ux8.7: the share upload engine, through a fake server. */
class TripShareManagerTest {

    private val t0 = 1_796_000_000_000L
    private var now = t0

    /** A fake share server holding what it was sent. */
    class FakeServer : ShareServerClient() {
        val stored = sortedMapOf<Long, SharePoint>()
        var failNext = 0
        var code = "unreachable"
        var created = 0
        val deleted = ArrayList<String>()
        var calls = 0
        var lastBatch = -1
        private fun maybeFail() {
            calls++
            if (failNext > 0) { failNext--; throw ShareServerException(code) }
        }
        override fun createShare(serverUrl: String, token: String, tripStartedAt: Long): Created {
            maybeFail(); created++
            return Created("id$created", "https://share.example.com/s/id$created")
        }
        override fun postPoints(serverUrl: String, token: String, id: String, points: List<SharePoint>, distanceKm: Double, speedKmh: Double): Long {
            maybeFail()
            lastBatch = points.size
            for (p in points) stored.putIfAbsent(p.seq, p)
            return stored.lastKey() ?: 0L
        }
        override fun deleteShare(serverUrl: String, token: String, id: String) { maybeFail(); deleted.add(id) }
    }

    private lateinit var settings: ShareSettings
    private lateinit var track: TripTrack
    private lateinit var server: FakeServer
    private var tripStart: Long? = t0 - 600_000
    private var saves = 0
    private lateinit var m: TripShareManager

    @Before
    fun setUp() {
        settings = ShareSettings(SecretConfigStore(File(Files.createTempDirectory("tsm").toFile(), "s.json")))
        settings.save("https://share.example.com", "tok")
        track = TripTrack(null)
        server = FakeServer()
        m = TripShareManager(settings, server, track, { tripStart }, { now }, { saves++ })
    }

    private fun drive(points: Int, from: Int = 0) {
        for (i in from until from + points) {
            track.onFix(t0 + i * 10_000L, 6.1 + i * 0.001, 125.1, 40.0, t0 + i * 10_000L)
        }
    }

    @Test
    fun `start needs an open manual trip and a pairing`() {
        tripStart = null
        assertEquals("no_manual_trip", m.start().error)
        tripStart = t0
        settings.clear()
        assertEquals("not_paired", m.start().error)
        assertEquals(0, server.created)
    }

    @Test
    fun `a late share uploads the trip from its start, then live points`() {
        drive(1200) // the backlog: more than two batches
        val url = m.start().url
        assertEquals("https://share.example.com/s/id1", url)
        m.tick()
        assertEquals((1L..1200L).toList(), server.stored.keys.toList())
        drive(3, from = 1200)
        now += TripShareManager.UPLOAD_INTERVAL_MS
        m.tick()
        assertEquals(1203L, server.stored.lastKey())
        assertTrue(m.snapshot().active)
    }

    @Test
    fun `starting twice keeps the one link`() {
        assertEquals(m.start().url, m.start().url)
        assertEquals(1, server.created)
    }

    @Test
    fun `offline points wait, are sent once when back, and attempts back off`() {
        m.start()
        drive(10)
        server.failNext = 1
        m.tick()
        assertEquals("unreachable", m.snapshot().lastError)
        val calls = server.calls
        now += 1_000
        m.tick()
        assertEquals("waits out the backoff", calls, server.calls)
        now += TripShareManager.MIN_BACKOFF_MS
        m.tick()
        assertEquals((1L..10L).toList(), server.stored.keys.toList())
        assertEquals("", m.snapshot().lastError)
    }

    @Test
    fun `half an hour without internet keeps the share, and it carries on when the car is back online`() {
        m.start()
        drive(1)
        m.tick()
        val url = m.snapshot().url
        server.failNext = Int.MAX_VALUE // the car's internet is gone
        for (i in 1..360) { // 30 minutes of 5 s sampler ticks, driving all the way
            drive(1, from = i)
            now += 5_000
            m.tick()
        }
        assertTrue("still sharing while offline", m.snapshot().active)
        assertEquals("unreachable", m.snapshot().lastError)
        assertEquals("nothing lost so far", 1L, server.stored.lastKey())

        server.failNext = 0 // back online
        now += TripShareManager.MAX_BACKOFF_MS
        m.tick()
        assertEquals("the whole outage arrives", (1L..361L).toList(), server.stored.keys.toList())
        assertEquals("same link, no new share", url, m.snapshot().url)
        assertEquals(1, server.created)
        assertEquals("", m.snapshot().lastError)
    }

    @Test
    fun `stopping deletes the share, and a failed delete is retried`() {
        m.start()
        server.failNext = 1
        m.stop()
        assertFalse(m.snapshot().active)
        assertTrue(server.deleted.isEmpty())
        m.tick()
        assertEquals(listOf("id1"), server.deleted)
    }

    @Test
    fun `the trip ending ends the share`() {
        m.start()
        m.onTripEnded()
        assertEquals(listOf("id1"), server.deleted)
        assertFalse(m.snapshot().active)
    }

    @Test
    fun `a revoked car or a share ended on the server ends it here`() {
        m.start()
        drive(2)
        server.failNext = 1
        server.code = "not_found"
        m.tick()
        assertFalse(m.snapshot().active)
        assertEquals("not_found", m.snapshot().lastError)
    }

    @Test
    fun `a daemon restart resumes after the last acknowledged point`() {
        drive(5)
        m.start()
        m.tick()
        val saved = JSONObject(m.toJson().toString())
        drive(2, from = 5)
        val calls = server.calls
        val m2 = TripShareManager(settings, server, track, { tripStart }, { now }, {})
        m2.restore(saved)
        m2.tick()
        assertEquals((1L..7L).toList(), server.stored.keys.toList())
        assertTrue(m2.snapshot().active)
        assertEquals("one batch", calls + 1, server.calls)
        assertEquals("only the 2 new points, not the whole trip again", 2, server.lastBatch)
    }

    @Test
    fun `points pending 5 s after an upload wait for the 10 s interval`() {
        m.start()
        drive(1)
        m.tick()
        val calls = server.calls
        drive(1, from = 1)
        now += 5_000
        m.tick()
        assertEquals("the sampler ticks every 5 s; the upload waits", calls, server.calls)
        now += 5_000
        m.tick()
        assertEquals(calls + 1, server.calls)
        assertEquals(2L, server.stored.lastKey())
    }

    @Test
    fun `a new share uploads its backlog at once, even right after an earlier share`() {
        drive(3)
        m.start()
        m.tick()
        m.stop()
        m.start()
        m.tick()
        assertEquals("start, then the backlog again for the new link", 2, server.created)
        assertEquals(3, server.lastBatch)
    }

    @Test
    fun `a parked car sends nothing, however long it stands`() {
        m.start()
        drive(1)
        m.tick()
        val calls = server.calls
        repeat(720) { // an hour of 5 s sampler ticks
            now += 5_000
            m.tick()
        }
        assertEquals(calls, server.calls)
    }

    @Test
    fun `restore of an empty state is no share`() {
        m.restore(null)
        assertFalse(m.snapshot().active)
        m.restore(JSONObject().put("id", JSONObject.NULL))
        assertNull(m.snapshot().url.takeIf { it.isNotEmpty() })
    }
}
