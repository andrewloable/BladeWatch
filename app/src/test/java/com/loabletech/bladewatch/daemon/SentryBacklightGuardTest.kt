package net.bladewatch.app.daemon

import net.bladewatch.app.monitor.AccReconciler
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-di3g.1: the sentry keep-alive forced the backlight off every 10 s and only one
 * listener callback could stop it. It now asks the hardware first.
 */
class SentryBacklightGuardTest {

    @Test
    fun carOff_mayForceOff() = assertTrue(SentryPowerRules.mayForceBacklightOff(0))

    @Test
    fun accLevel_mayForceOff() = assertTrue(SentryPowerRules.mayForceBacklightOff(1))

    @Test
    fun carOn_mustNotForceOff() = assertFalse(SentryPowerRules.mayForceBacklightOff(2))

    @Test
    fun carOk_mustNotForceOff() = assertFalse(SentryPowerRules.mayForceBacklightOff(3))

    @Test
    fun unreadable_keepsOldBehaviour() = assertTrue(SentryPowerRules.mayForceBacklightOff(null))

    /** The loop's exit rule: believed OFF (in sentry), hardware ON on two cycles in a row. */
    @Test
    fun twoOnReadingsExitSentry() {
        val reconciler = AccReconciler()
        assertNull("one reading is never enough to leave sentry mode", reconciler.check(false, 2))
        assertEquals(true, reconciler.check(false, 2))
    }
}
