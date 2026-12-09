package net.bladewatch.app.launcher

import java.io.File
import net.bladewatch.app.logging.LogLevel
import net.bladewatch.app.logging.LogManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.7: on 2026-12-07 the restart loop's kills, the ACC events and the camera
 * daemon's startup progress lived only in logcat, which holds minutes on the head unit. They now
 * reach files that survive: debug_app.log for the service host, cam_daemon.log for the daemon.
 */
class IncidentLoggingTest {

    @Test
    fun `a health decision names the daemon, its age and the action`() {
        assertEquals(
            "[HEALTH] camera: not responsive (age 12s) -> wait",
            DaemonLauncher.healthLine("camera", responsive = false, ageMs = 12_000, action = "wait")
        )
        assertEquals(
            "[HEALTH] camera: not responsive (age unknown) -> kill+relaunch",
            DaemonLauncher.healthLine("camera", responsive = false, ageMs = null, action = "kill+relaunch")
        )
        assertEquals(
            "[HEALTH] camera: responsive -> none",
            DaemonLauncher.healthLine("camera", responsive = true, ageMs = 5_000, action = "none")
        )
    }

    @Test
    fun `service host warnings and errors persist, info does not`() {
        assertTrue(LogManager.persistsToDebugLog(LogLevel.WARN, uid = 10_123))
        assertTrue(LogManager.persistsToDebugLog(LogLevel.ERROR, uid = 10_123))
        assertFalse(LogManager.persistsToDebugLog(LogLevel.INFO, uid = 10_123))
        assertFalse(LogManager.persistsToDebugLog(LogLevel.DEBUG, uid = 10_123))
    }

    @Test
    fun `a shell-uid daemon never writes under the service host banner`() {
        assertFalse(LogManager.persistsToDebugLog(LogLevel.ERROR, uid = 2000))
        assertFalse(LogManager.persistsToDebugLog(LogLevel.WARN, uid = -1))
    }

    @Test
    fun `the log cap trims to the tail once past the limit`() {
        val line = DaemonLauncher.logCapLine(2_097_152, 1_048_576)
        assertTrue(line, line.contains("wc -c < \"\$LOG_FILE\""))
        assertTrue(line, line.contains("-gt 2097152"))
        assertTrue(line, line.contains("tail -c 1048576 \"\$LOG_FILE\" > \"\$LOG_FILE.tmp\""))
        assertTrue(line, line.contains("&& mv -f \"\$LOG_FILE.tmp\" \"\$LOG_FILE\""))
        assertTrue(DaemonLauncher.CAMERA_LOG_KEEP_BYTES < DaemonLauncher.CAMERA_LOG_CAP_BYTES)
    }

    @Test
    fun `the camera watchdog trims before every launch`() {
        // Source scan (src/main/java is a declared test input): the cap must sit inside the loop,
        // before the launch line, while no daemon holds the file open.
        val path = "src/main/java/com/loabletech/bladewatch/launcher/DaemonLauncher.kt"
        val src = listOf(File(path), File("app/$path")).first { it.isFile }.readText()
        val script = src.substringAfter("private fun writeCamDaemonScript(")
        val cap = script.indexOf("logCapLine(CAMERA_LOG_CAP_BYTES, CAMERA_LOG_KEEP_BYTES)")
        val launch = script.indexOf("Starting CameraDaemon...")
        assertTrue("cap line missing", cap >= 0)
        assertTrue("cap must come before the launch", cap < launch)
    }
}
