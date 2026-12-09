package net.bladewatch.app.ui.daemon

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

/**
 * BladeWatch-xr14.2: on 2026-12-07 system_server died and the health check's binder call threw
 * DeadSystemException on the main thread, crashing the service host. A failing check must be
 * logged, and the next one must still be scheduled.
 */
class HealthCheckResilienceTest {

    @Test
    fun `a check that throws still reschedules and does not propagate`() {
        var rescheduled = 0
        var reported: Exception? = null
        val boom = RuntimeException("android.os.DeadSystemException")
        DaemonStartupManager.healthTick(
            run = { throw boom },
            reschedule = { rescheduled++ },
            onError = { reported = it },
        )
        assertEquals(1, rescheduled)
        assertSame(boom, reported)
    }

    @Test
    fun `a normal check runs once and reschedules once`() {
        var ran = 0
        var rescheduled = 0
        var errors = 0
        DaemonStartupManager.healthTick(
            run = { ran++ },
            reschedule = { rescheduled++ },
            onError = { errors++ },
        )
        assertEquals(1, ran)
        assertEquals(1, rescheduled)
        assertEquals(0, errors)
    }

    @Test(expected = AssertionError::class)
    fun `an Error is not swallowed`() {
        DaemonStartupManager.healthTick(run = { throw AssertionError("bug") }, reschedule = {}, onError = {})
    }
}
