package net.bladewatch.app.launcher

import net.bladewatch.app.launcher.DaemonLauncher.Companion.StaleAction
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-xr14.1: the health check killed every camera daemon before it could open 19876,
 * about every 30 s for an hour (2026-12-07). A daemon still inside its startup grace is left
 * alone, and health-check relaunches that never yield a responsive daemon back off.
 */
class CameraStartupGraceTest {

    private val grace = DaemonLauncher.CAMERA_STARTUP_GRACE_MS

    @Test
    fun `etime in every toybox shape`() {
        assertEquals(30_000L, DaemonLauncher.parseEtimeMs("00:30"))
        assertEquals(32_175_000L, DaemonLauncher.parseEtimeMs("08:56:15"))
        assertEquals(93_784_000L, DaemonLauncher.parseEtimeMs("1-02:03:04"))
        assertEquals(30_000L, DaemonLauncher.parseEtimeMs("  00:30 "))
    }

    @Test
    fun `etime that is not one is null`() {
        assertNull(DaemonLauncher.parseEtimeMs(""))
        assertNull(DaemonLauncher.parseEtimeMs("garbage"))
        assertNull(DaemonLauncher.parseEtimeMs("12"))
        assertNull(DaemonLauncher.parseEtimeMs("1:2:3:4"))
        assertNull(DaemonLauncher.parseEtimeMs("x-01:02"))
        assertNull(DaemonLauncher.parseEtimeMs(":30"))
    }

    @Test
    fun `a young unresponsive daemon is still starting and is not killed`() {
        // The regression: the old code killed at any age.
        assertEquals(StaleAction.WAIT, DaemonLauncher.unresponsiveCameraAction(30_000, grace))
    }

    @Test
    fun `an unresponsive daemon past its grace is killed`() {
        assertEquals(StaleAction.KILL_AND_RELAUNCH, DaemonLauncher.unresponsiveCameraAction(181_000, grace))
        assertEquals(StaleAction.KILL_AND_RELAUNCH, DaemonLauncher.unresponsiveCameraAction(grace, grace))
    }

    @Test
    fun `an unknown age kills, so recovery can never wedge`() {
        assertEquals(StaleAction.KILL_AND_RELAUNCH, DaemonLauncher.unresponsiveCameraAction(null, grace))
    }

    @Test
    fun `the grace covers the slowest startup measured`() {
        // 2026-12-07: permission granting alone took 109 s on the reboot that ended the loop.
        assertTrue(grace >= 150_000L)
    }

    @Test
    fun `daemon age comes from the exact process name only`() {
        val ps = """
            |     ELAPSED ARGS
            |    08:56:15 byd_cam_daemon
            |       00:00 grep byd_cam_daemon
            |    08:56:20 sh /data/local/tmp/start_cam_daemon.sh
            |""".trimMargin()
        assertEquals(32_175_000L, DaemonLauncher.parseCameraDaemonAgeMs(ps))
    }

    @Test
    fun `two daemons report the younger one`() {
        val ps = "  10:00 byd_cam_daemon\n  00:42 byd_cam_daemon\n"
        assertEquals(42_000L, DaemonLauncher.parseCameraDaemonAgeMs(ps))
    }

    @Test
    fun `no daemon line means no age`() {
        assertNull(DaemonLauncher.parseCameraDaemonAgeMs("   00:00 grep byd_cam_daemon\n"))
        assertNull(DaemonLauncher.parseCameraDaemonAgeMs(""))
    }

    @Test
    fun `the first three health-check relaunches are not held back`() {
        for (n in 0 until 3) assertTrue(DaemonLauncher.healthRelaunchAllowed(n, lastRelaunchMs = 1_000, nowMs = 1_000))
    }

    @Test
    fun `after three failed relaunches the next check thirty seconds later is skipped`() {
        assertFalse(DaemonLauncher.healthRelaunchAllowed(3, lastRelaunchMs = 0, nowMs = 30_000))
    }

    @Test
    fun `once the gap has passed a relaunch is allowed again`() {
        assertTrue(DaemonLauncher.healthRelaunchAllowed(3, lastRelaunchMs = 0, nowMs = 60_000))
        assertFalse(DaemonLauncher.healthRelaunchAllowed(4, lastRelaunchMs = 0, nowMs = 60_000))
        assertTrue(DaemonLauncher.healthRelaunchAllowed(4, lastRelaunchMs = 0, nowMs = 120_000))
    }

    @Test
    fun `the gap doubles and never exceeds fifteen minutes`() {
        assertEquals(
            listOf(0L, 0L, 0L, 60_000L, 120_000L, 240_000L, 480_000L, 900_000L, 900_000L),
            (0..8).map { DaemonLauncher.healthRelaunchGapMs(it) }
        )
        assertEquals(DaemonLauncher.HEALTH_RELAUNCH_MAX_GAP_MS, DaemonLauncher.healthRelaunchGapMs(Int.MAX_VALUE))
    }

    @Test
    fun `a reset counter allows the next failure immediately`() {
        // The launcher zeroes its count whenever it finds the daemon responsive.
        assertTrue(DaemonLauncher.healthRelaunchAllowed(0, lastRelaunchMs = 10_000, nowMs = 10_001))
    }
}
