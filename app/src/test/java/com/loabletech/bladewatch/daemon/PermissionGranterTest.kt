package net.bladewatch.app.daemon

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.4: every camera-daemon process re-ran all ~142 `pm grant` calls. A completed
 * pass is now stamped with the install it was for, and later starts on the same install skip it.
 */
class PermissionGranterTest {

    private val apk = "/data/app/net.bladewatch.app-AAAAexampleHashAAAAAA==/base.apk"
    private val classPath = "/system/framework/bmmcamera.jar:$apk"

    @Test
    fun `first run grants`() {
        assertTrue(PermissionGranter.shouldGrant(null, "k:1:2"))
    }

    @Test
    fun `same install skips`() {
        // The regression: the old code granted on every process start.
        assertFalse(PermissionGranter.shouldGrant("k:1:2", "k:1:2"))
        assertFalse(PermissionGranter.shouldGrant("k:1:2\n", "k:1:2"))
    }

    @Test
    fun `an updated app grants again`() {
        assertTrue(PermissionGranter.shouldGrant("k:1:2", "k2:3:4"))
    }

    @Test
    fun `an unknown key grants, to be safe`() {
        assertTrue(PermissionGranter.shouldGrant("k:1:2", null))
        assertTrue(PermissionGranter.shouldGrant("", ""))
    }

    @Test
    fun `an empty stamp grants`() {
        assertTrue(PermissionGranter.shouldGrant("", "k:1:2"))
    }

    @Test
    fun `the key is the app's own apk with size and mtime`() {
        val key = PermissionGranter.installKey(classPath, "net.bladewatch.app") { 95_774_405L to 1_796_600_000_000L }
        assertEquals("$apk:95774405:1796600000000", key)
    }

    @Test
    fun `no apk of the package on the class path means no key`() {
        assertNull(PermissionGranter.installKey("/system/framework/bmmcamera.jar", "net.bladewatch.app") { 1L to 1L })
        assertNull(PermissionGranter.installKey(null, "net.bladewatch.app") { 1L to 1L })
        // The in-car UI shares the UID but is a different package: never its APK.
        assertNull(PermissionGranter.installKey("/data/app/net.bladewatch.incarapp-x==/base.apk", "net.bladewatch.app") { 1L to 1L })
    }

    @Test
    fun `an apk that cannot be read means no key`() {
        assertNull(PermissionGranter.installKey(classPath, "net.bladewatch.app") { null })
    }
}
