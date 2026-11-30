package net.bladewatch.app.server

import java.io.File
import java.nio.file.Files
import net.bladewatch.app.auth.CompanionPairing
import net.bladewatch.app.auth.SettingsLock
import net.bladewatch.app.config.SecretConfigStore
import net.bladewatch.app.daemon.PearRelay
import net.bladewatch.app.daemon.PearTopic
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test

/**
 * BladeWatch-rdtj.16: the secret-store sections only byd_cam_daemon uses -- the LAN TLS identity,
 * the Pear topic seed, the discovery probe key, the paired companions and (BladeWatch-hr6r) the
 * settings PIN lock -- are out of reach of every secret_* IPC command, in both directions. The
 * app UID is trusted, but it must not be able to read those keys, plant a companion, or clear the
 * settings lock out from under the daemon.
 */
class DaemonOnlySecretSectionTest {

    private lateinit var store: SecretConfigStore
    private val server = TcpCommandServer(19876)
    private val sections = listOf(
        LanTls.SECTION, PearTopic.SECTION, LanDiscoveryResponder.SECTION, CompanionPairing.SECTION, SettingsLock.SECTION,
        // BladeWatch-1ux8.6: the share server's car token.
        net.bladewatch.app.share.ShareSettings.SECTION,
    )

    @Before
    fun setUp() {
        store = SecretConfigStore(File(Files.createTempDirectory("daemon-only").toFile(), "secrets.json"))
        TcpCommandServer.secretStoreForTest = store
        sections.forEach { store.putString(it, "k", "secret-$it") }
    }

    @After
    fun tearDown() {
        TcpCommandServer.secretStoreForTest = null
    }

    private fun command(name: String, section: String, vararg extra: Pair<String, Any>): JSONObject =
        server.processCommand(
            JSONObject().put("cmd", name).put("section", section).put("key", "k").apply { extra.forEach { (k, v) -> put(k, v) } },
        )

    @Test
    fun `every secret command is refused on every daemon-only section, whatever the case`() {
        for (section in sections + sections.map { it.uppercase() }) {
            for (response in listOf(
                command("secret_get", section),
                command("secret_get_section", section),
                command("secret_put", section, "value" to "planted"),
                command("secret_delete", section),
            )) {
                assertEquals("$section: $response", "error", response.getString("status"))
                assertEquals("", response.optString("value", ""))
                assertEquals(false, response.has("section"))
            }
        }
        // Nothing was read out, written or deleted.
        sections.forEach { assertEquals("secret-$it", store.getString(it, "k")) }
    }

    /**
     * BladeWatch-a7mu: the owner's relay setting is written by the in-car app, so it must stay
     * reachable over IPC -- unlike the Pear topic seed beside it.
     */
    @Test
    fun `the relay setting is writable over IPC, the Pear identity next to it is not`() {
        assertEquals(false, server.isDaemonOnlySecretSection(PearRelay.SECTION))
        assertEquals("ok", command("secret_put", PearRelay.SECTION, "value" to "482109375562").getString("status"))
        assertEquals("482109375562", command("secret_get", PearRelay.SECTION).getString("value"))
        assertEquals("ok", command("secret_delete", PearRelay.SECTION).getString("status"))
        assertEquals("error", command("secret_get", PearTopic.SECTION).getString("status"))
    }

    @Test
    fun `other sections still work over IPC`() {
        assertEquals("ok", command("secret_put", "tunnels", "value" to "v").getString("status"))
        assertEquals("v", command("secret_get", "tunnels").getString("value"))
        assertEquals("ok", command("secret_delete", "tunnels").getString("status"))
    }
}
