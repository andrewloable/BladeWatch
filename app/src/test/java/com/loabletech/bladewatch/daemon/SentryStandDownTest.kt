package net.bladewatch.app.daemon

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-di3g.5: a low 12 V battery stopped surveillance but never let the head unit sleep, and
 * the recharge loop had no end.
 */
class SentryStandDownTest {

    private val minute = 60_000L

    @Test
    fun healthyVoltage_noStandDown() = assertFalse(SentryPowerRules.shouldStandDown(12.6, true, 0))

    @Test
    fun lowButCharging_noStandDownYet() =
        assertFalse(SentryPowerRules.shouldStandDown(12.0, true, 10 * minute))

    @Test
    fun belowFloor_standsDown() = assertTrue(SentryPowerRules.shouldStandDown(11.4, true, 0))

    @Test
    fun chargingTooLong_standsDown() =
        assertTrue(SentryPowerRules.shouldStandDown(12.0, true, 30 * minute))

    @Test
    fun invalidReading_neverStandsDown() =
        assertFalse(SentryPowerRules.shouldStandDown(3.0, false, 60 * minute))
}
