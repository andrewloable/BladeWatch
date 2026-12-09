package net.bladewatch.app.client

import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import java.io.IOException
import java.net.ServerSocket
import kotlin.concurrent.thread

/**
 * BladeWatch-ot4d.6: the status overlay's poll must give up on a daemon that does not answer in
 * a couple of seconds. On the shared 10 s client one poll hung long enough to freeze the pill for
 * 43 s (measured on the car, 2026-12-08).
 */
class ConnectClientQuickTimeoutTest {

    private fun quick(): OkHttpClient = ConnectClientProvider.okHttpFor(
        ConnectClientProvider.QUICK_CONNECT_SECS, ConnectClientProvider.QUICK_READ_SECS, withAuth = false
    )

    /** Milliseconds until a POST to [port] fails. */
    private fun failsAfterMs(client: OkHttpClient, port: Int): Long {
        val request = Request.Builder().url("http://127.0.0.1:$port/x")
            .post("{}".toRequestBody("application/json".toMediaType())).build()
        val start = System.nanoTime()
        try {
            client.newCall(request).execute().close()
            fail("the call should not succeed")
        } catch (_: IOException) {
        }
        return (System.nanoTime() - start) / 1_000_000
    }

    @Test
    fun quickClient_givesUpOnASilentServer() {
        ServerSocket(0).use { server ->
            // Accepts and never writes a byte: a daemon that is up but still starting. The
            // accepted sockets are kept, or the collector closes them and the call fails at once.
            val held = java.util.concurrent.CopyOnWriteArrayList<java.net.Socket>()
            thread(isDaemon = true) { runCatching { while (true) held.add(server.accept()) } }
            val ms = failsAfterMs(quick(), server.localPort)
            held.forEach { it.close() }
            assertTrue("took $ms ms", ms in 1500..3999)
        }
    }

    @Test
    fun quickClient_failsFastOnAClosedPort() {
        val port = ServerSocket(0).use { it.localPort }
        assertTrue(failsAfterMs(quick(), port) < 3000)
    }

    /** The token step is outside OkHttp's timeouts; on the car it held one poll for 32 s. */
    @Test
    fun within_givesUpOnABlockThatHangs_andWorksAgainAfterwards() {
        val start = System.nanoTime()
        assertEquals(null, ConnectClientProvider.within(300) { Thread.sleep(1500); 1 })
        assertTrue((System.nanoTime() - start) / 1_000_000 < 1200)
        Thread.sleep(1500) // the hung block ends (or was interrupted); the one thread is free again
        assertEquals(7, ConnectClientProvider.within(1000) { 7 })
    }

    @Test
    fun sharedClients_keepTheirTimeouts() {
        val shared = ConnectClientProvider.okHttpFor(5, 10, withAuth = false)
        assertEquals(5000, shared.connectTimeoutMillis)
        assertEquals(10000, shared.readTimeoutMillis)
        assertEquals(120000, ConnectClientProvider.okHttpFor(5, 120, withAuth = false).readTimeoutMillis)
    }
}
