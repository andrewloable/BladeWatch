package net.bladewatch.app.share

import java.io.File
import java.nio.file.Files
import net.bladewatch.app.config.SecretConfigStore
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** BladeWatch-1ux8.6: the share server address check and the pairing storage. */
class ShareSettingsTest {

    @Test
    fun `an https origin is accepted and normalised`() {
        assertEquals("https://share.example.com", ShareSettings.checkUrl("  https://Share.Example.com/ ").url)
        assertEquals("https://share.example.com:8443", ShareSettings.checkUrl("https://share.example.com:8443").url)
    }

    @Test
    fun `plain http is refused except for localhost`() {
        assertEquals("insecure_url", ShareSettings.checkUrl("http://share.example.com").error)
        assertEquals("http://localhost:18080", ShareSettings.checkUrl("http://localhost:18080").url)
        assertEquals("insecure_url", ShareSettings.checkUrl("ftp://share.example.com").error)
    }

    @Test
    fun `anything but a bare origin is refused`() {
        for (bad in listOf("", "share.example.com", "https://", "https://share.example.com/s/x",
            "https://share.example.com?x=1", "https://user@share.example.com", "not a url", null)) {
            assertNull("$bad accepted", ShareSettings.checkUrl(bad).url)
        }
    }

    @Test
    fun `pairing is stored together and cleared together`() {
        val store = SecretConfigStore(File(Files.createTempDirectory("share").toFile(), "secrets.json"))
        val s = ShareSettings(store)
        assertFalse(s.isPaired)
        assertTrue(s.save("https://share.example.com", "tok"))
        assertTrue(s.isPaired)
        assertEquals("tok", store.getString(ShareSettings.SECTION, ShareSettings.KEY_TOKEN))
        assertTrue(s.clear())
        assertFalse(s.isPaired)
        assertNull(s.token)
        assertNull(s.serverUrl)
    }
}
