package net.bladewatch.app.daemon

/**
 * Decisions AccSentryDaemon makes about the head unit's screen and power while the car is parked.
 * Pure, so a JVM test can pin them without loading the daemon.
 */
internal object SentryPowerRules {

    /** BYD power level at which the car is on (0 OFF, 1 ACC, 2 ON, 3 OK). */
    const val POWER_LEVEL_ON = 2

    /**
     * Whether the sentry keep-alive may switch the backlight off (BladeWatch-di3g.1). The loop used
     * to do so every 10 s until one listener callback ended sentry mode; had that callback been
     * missed, the screen -- reverse camera included -- would have gone dark every 10 s of a drive.
     * [hardwareLevel] is the power level read just now, null when the read failed: an unknown level
     * keeps the old behaviour, a car that reads ON is never blacked out.
     */
    @JvmStatic
    fun mayForceBacklightOff(hardwareLevel: Int?): Boolean =
        hardwareLevel == null || hardwareLevel < POWER_LEVEL_ON

    // Calibration values (BladeWatch-di3g.5), chosen from the code and confirmed by the owner on
    // 2026-12-08, not measured on the car: tune them here.
    /** Below this the 12 V battery is too low to keep the head unit awake for sentry. */
    const val STAND_DOWN_VOLTS = 11.5

    /** How long the MCU may be pulsed to recharge the 12 V battery before sentry gives up. */
    const val MAX_CHARGE_CYCLE_MS = 30 * 60_000L

    /**
     * Whether sentry must stop keeping the head unit awake (BladeWatch-di3g.5). A low battery used
     * to stop surveillance only: the wake lock, the peripheral power hold and the keep-alive stayed
     * on, and the recharge loop pulsed the MCU every 45 s with no end. [chargingCycleMs] is how long
     * the current recharge loop has run, 0 when none. A reading outside the valid range decides
     * nothing: a broken sensor must not end sentry.
     */
    @JvmStatic
    fun shouldStandDown(voltage: Double, voltageValid: Boolean, chargingCycleMs: Long): Boolean =
        voltageValid && (voltage < STAND_DOWN_VOLTS || chargingCycleMs >= MAX_CHARGE_CYCLE_MS)
}
