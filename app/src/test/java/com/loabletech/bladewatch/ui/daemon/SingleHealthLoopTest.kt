package net.bladewatch.app.ui.daemon

import net.bladewatch.app.ui.daemon.DaemonStartupManager.Companion.SingleActive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test

/**
 * BladeWatch-xr14.3: every MainActivity launch and the boot path built their own manager with its
 * own health-check loop, and none was ever stopped -- three launches left three loops in one
 * process on the head unit (2026-12-07). Only the newest manager's schedule may survive.
 */
class SingleHealthLoopTest {

    /** Stand-in for a manager: armed until cancelled. */
    private class Loop(val name: String) {
        var armed = true
    }

    private fun registry(): Pair<SingleActive<Loop>, MutableList<Loop>> {
        val cancelled = mutableListOf<Loop>()
        return SingleActive<Loop> { it.armed = false; cancelled += it } to cancelled
    }

    @Test
    fun `a second manager cancels the first`() {
        val (active, cancelled) = registry()
        val a = Loop("a")
        val b = Loop("b")
        assertNull(active.claim(a))
        assertSame(a, active.claim(b))
        assertEquals(listOf(a), cancelled)
        assertEquals(listOf(b), listOf(a, b).filter { it.armed })
    }

    @Test
    fun `the same manager claiming again does not cancel itself`() {
        // The ADB-auth recovery path calls initializeOnAppLaunch twice on one instance (BladeWatch-3lbz).
        val (active, cancelled) = registry()
        val a = Loop("a")
        active.claim(a)
        assertNull(active.claim(a))
        assertEquals(emptyList<Loop>(), cancelled)
        assertEquals(true, a.armed)
    }

    @Test
    fun `boot then three app launches leave exactly one armed loop`() {
        val (active, _) = registry()
        val all = listOf(Loop("boot"), Loop("launch1"), Loop("launch2"), Loop("launch3"))
        all.forEach { active.claim(it) }
        assertEquals(listOf("launch3"), all.filter { it.armed }.map { it.name })
    }
}
