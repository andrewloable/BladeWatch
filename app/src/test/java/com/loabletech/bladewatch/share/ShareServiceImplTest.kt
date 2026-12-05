package net.bladewatch.app.share

import java.io.File
import java.nio.file.Files
import net.bladewatch.app.config.SecretConfigStore
import net.bladewatch.app.server.connect.impl.ShareServiceImpl
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** BladeWatch-1ux8.6: ShareService pairing, unpairing and status. */
class ShareServiceImplTest {

    private lateinit var server: MockWebServer
    private lateinit var store: SecretConfigStore
    private lateinit var settings: ShareSettings
    private var controller: FakeController? = null
    private lateinit var service: ShareServiceImpl

    class FakeController : ShareController {
        var stops = 0
        var active = false
        var sync = ShareController.SyncResult(true, "")
        var syncs = 0
        override fun syncNow() = sync.also { syncs++ }
        override fun start() = ShareController.StartResult("https://share.example.com/s/x", null).also { active = true }
        override fun stop() { stops++; active = false }
        override fun snapshot() = ShareController.Snapshot(active, if (active) "https://share.example.com/s/x" else "", 0, "")
    }

    @Before
    fun setUp() {
        server = MockWebServer()
        server.start()
        store = SecretConfigStore(File(Files.createTempDirectory("share-svc").toFile(), "secrets.json"))
        settings = ShareSettings(store)
        service = ShareServiceImpl(settings, ShareServerClient(), { controller })
    }

    @After
    fun tearDown() = server.shutdown()

    private fun body(r: net.bladewatch.app.server.connect.ConnectResponse) = JSONObject(r.body)
    private val base get() = "http://localhost:${server.port}"

    @Test
    fun `pairing stores the address and the token in the daemon-only section, never in the answer`() {
        server.enqueue(MockResponse().setBody("""{"token":"secret-token"}"""))
        val res = body(service.pair(JSONObject().put("serverUrl", "$base/").put("code", "ABCD-2345").toString()))
        assertTrue(res.getBoolean("success"))
        assertTrue(res.getJSONObject("status").getBoolean("paired"))
        assertEquals(base, res.getJSONObject("status").getString("serverUrl"))
        assertEquals("secret-token", store.getString(ShareSettings.SECTION, ShareSettings.KEY_TOKEN))
        assertFalse("token in the RPC answer", res.toString().contains("secret-token"))
    }

    @Test
    fun `a bad address or code fails without calling anyone`() {
        val insecure = body(service.pair(JSONObject().put("serverUrl", "http://share.example.com").put("code", "X").toString()))
        assertEquals("insecure_url", insecure.getString("error"))
        val noCode = body(service.pair(JSONObject().put("serverUrl", base).put("code", " ").toString()))
        assertEquals("invalid_code", noCode.getString("error"))
        assertEquals(0, server.requestCount)
        assertFalse(settings.isPaired)
    }

    @Test
    fun `a refused code is reported and nothing is stored`() {
        server.enqueue(MockResponse().setResponseCode(400).setBody("""{"error":"invalid_code"}"""))
        val res = body(service.pair(JSONObject().put("serverUrl", base).put("code", "ABCD-2345").toString()))
        assertEquals("invalid_code", res.getString("error"))
        assertFalse(settings.isPaired)
    }

    @Test
    fun `unpair stops the running share and forgets the server`() {
        settings.save("https://share.example.com", "tok")
        controller = FakeController().also { it.active = true }
        val res = body(service.unpair())
        assertEquals(1, controller!!.stops)
        assertFalse(res.getJSONObject("status").getBoolean("paired"))
        assertFalse(settings.isPaired)
    }

    @Test
    fun `start needs a pairing, then reports the link`() {
        controller = FakeController()
        assertEquals("not_paired", body(service.start()).getString("error"))
        settings.save("https://share.example.com", "tok")
        val res = body(service.start())
        assertTrue(res.getBoolean("success"))
        assertEquals("https://share.example.com/s/x", res.getString("url"))
        assertTrue(res.getJSONObject("status").getBoolean("shareActive"))
    }

    @Test
    fun `start without a share engine has no manual trip to share`() {
        settings.save("https://share.example.com", "tok")
        controller = null
        assertEquals("no_manual_trip", body(service.start()).getString("error"))
    }

    @Test
    fun `sync needs a pairing, then reports what the engine says`() {
        controller = FakeController()
        assertEquals("not_paired", body(service.sync()).getString("error"))
        settings.save(base, "tok")
        val ok = body(service.sync())
        assertTrue(ok.getBoolean("success"))
        assertEquals("", ok.getString("error"))
        controller!!.sync = ShareController.SyncResult(false, "unreachable")
        val bad = body(service.sync())
        assertFalse(bad.getBoolean("success"))
        assertEquals("unreachable", bad.getString("error"))
        assertEquals(2, controller!!.syncs)
    }

    @Test
    fun `sync without a share engine has no share`() {
        settings.save(base, "tok")
        controller = null
        assertEquals("no_share", body(service.sync()).getString("error"))
    }
}
