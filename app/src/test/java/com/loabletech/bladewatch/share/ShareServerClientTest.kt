package net.bladewatch.app.share

import java.util.concurrent.TimeUnit
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test

/** BladeWatch-1ux8.6: the car's side of share/API.md. */
class ShareServerClientTest {

    private lateinit var server: MockWebServer
    private lateinit var base: String
    private val client = ShareServerClient(
        OkHttpClient.Builder().readTimeout(2, TimeUnit.SECONDS).connectTimeout(2, TimeUnit.SECONDS).build()
    )

    @Before
    fun setUp() {
        server = MockWebServer()
        server.start()
        // MockWebServer speaks plain http; ShareSettings allows that only for localhost.
        base = "http://localhost:${server.port}"
    }

    @After
    fun tearDown() = server.shutdown()

    private fun json(code: Int, body: String) = MockResponse().setResponseCode(code).setBody(body)

    private fun expectError(code: String, block: () -> Unit) {
        try {
            block()
            fail("no error")
        } catch (e: ShareServerException) {
            assertEquals(code, e.code)
        }
    }

    @Test
    fun `pair sends the code and returns the token, without an Authorization header`() {
        server.enqueue(json(200, """{"token":"t0k"}"""))
        assertEquals("t0k", client.pair(base, "ABCD-2345", "Seal"))
        val req = server.takeRequest()
        assertEquals("/api/v1/car/pair", req.path)
        assertEquals("ABCD-2345", JSONObject(req.body.readUtf8()).getString("code"))
        assertEquals(null, req.getHeader("Authorization"))
    }

    @Test
    fun `car calls carry the bearer token`() {
        server.enqueue(json(201, """{"id":"abc","url":"https://share.example.com/s/abc"}"""))
        server.enqueue(json(200, """{"lastSeq":2}"""))
        server.enqueue(MockResponse().setResponseCode(204))
        val created = client.createShare(base, "t0k", 1_796_000_000_000)
        assertEquals("abc", created.id)
        val last = client.postPoints(base, "t0k", "abc",
            listOf(SharePoint(1, 1, 6.1, 125.1, 30.0), SharePoint(2, 2, 6.2, 125.2, 31.0)), 1.5, 31.0)
        assertEquals(2, last)
        client.deleteShare(base, "t0k", "abc")
        repeat(3) { assertEquals("Bearer t0k", server.takeRequest().getHeader("Authorization")) }
    }

    @Test
    fun `server answers map to the documented codes`() {
        server.enqueue(json(400, """{"error":"invalid_code"}"""))
        expectError("invalid_code") { client.pair(base, "x", "c") }
        server.enqueue(json(401, """{"error":"unauthorized"}"""))
        expectError("unauthorized") { client.createShare(base, "t", 1) }
        server.enqueue(json(404, """{"error":"not_found"}"""))
        expectError("not_found") { client.deleteShare(base, "t", "x") }
        server.enqueue(json(500, "oops"))
        expectError("server_error") { client.createShare(base, "t", 1) }
    }

    @Test
    fun `a 401 or 404 that is not the share server's answer is retried, not the end of the share`() {
        server.enqueue(json(404, "<html>Not Found</html>"))
        expectError("server_error") { client.postPoints(base, "t", "x", emptyList(), 0.0, 0.0) }
        server.enqueue(json(401, "<html>Login to this Wi-Fi</html>"))
        expectError("server_error") { client.postPoints(base, "t", "x", emptyList(), 0.0, 0.0) }
        server.enqueue(json(404, "{}"))
        expectError("server_error") { client.deleteShare(base, "t", "x") }
    }

    @Test
    fun `a 200 without lastSeq does not count the points as delivered`() {
        server.enqueue(json(200, "<html>Welcome</html>"))
        expectError("server_error") {
            client.postPoints(base, "t", "x", listOf(SharePoint(1, 1, 6.1, 125.1, 30.0)), 0.0, 0.0)
        }
    }

    @Test
    fun `an unreachable server is unreachable`() {
        val port = server.port
        server.shutdown()
        expectError("unreachable") { client.pair("http://localhost:$port", "x", "c") }
    }

    /** The token must never travel in clear text to a remote host. */
    @Test
    fun `a plain http remote server is refused before any request`() {
        expectError("insecure_url") { client.createShare("http://share.example.com", "t0k", 1) }
        assertTrue(server.requestCount == 0)
    }
}
