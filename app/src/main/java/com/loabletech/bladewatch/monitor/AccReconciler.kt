package net.bladewatch.app.monitor

/**
 * Corrects a missed ACC transition (BladeWatch-4eop).
 *
 * ACC reaches CameraDaemon only as an IPC message from AccSentryDaemon, and nothing re-checked it
 * afterwards: on 2026-11-30 the ON after a charging stop never arrived, so the daemon believed the
 * car was off for 90 minutes of driving and a manual trip stopped recording its route. This compares
 * what CameraDaemon believes with the hardware power level, read periodically by the caller, and
 * says when to apply the hardware state.
 *
 * It acts only on [required] CONSECUTIVE definite disagreements. A wrong OFF while driving would arm
 * surveillance, so one reading is never enough, and an unknown reading (a failed read, or the ACC
 * level between OFF and ON, which AccSentryDaemon itself treats as context-dependent) resets the
 * count rather than counting against the belief.
 *
 * Pure and not thread-safe: one caller thread.
 */
class AccReconciler(private val required: Int = 2) {

    private var streak = 0

    /**
     * [believedOn] is CameraDaemon's state, [hardwareLevel] the BYD power level (null when the read
     * failed). Returns the ACC-on state to apply now, or null to do nothing.
     */
    fun check(believedOn: Boolean, hardwareLevel: Int?): Boolean? {
        val hardwareOn = when {
            hardwareLevel == null -> null
            hardwareLevel >= POWER_LEVEL_ON -> true
            hardwareLevel == POWER_LEVEL_OFF -> false
            else -> null
        }
        if (hardwareOn == null || hardwareOn == believedOn) {
            streak = 0
            return null
        }
        streak++
        if (streak < required) return null
        streak = 0
        return hardwareOn
    }

    companion object {
        const val POWER_LEVEL_OFF = 0
        const val POWER_LEVEL_ON = 2

        /**
         * Whether the hardware shows the car mid-way between states relative to what the daemon
         * believes (BladeWatch-xr14.6): the ACC level (1) either way, or a definite ON/OFF the daemon
         * has not applied. A failed read (null) is no evidence of a transition.
         */
        @JvmStatic
        fun transitionUnderway(believedOn: Boolean, hardwareLevel: Int?): Boolean = when {
            hardwareLevel == null -> false
            hardwareLevel >= POWER_LEVEL_ON -> !believedOn
            hardwareLevel == POWER_LEVEL_OFF -> believedOn
            else -> true
        }

        /** How often the caller reads the hardware. Two readings: a missed ACC is fixed within ~60 s. */
        const val INTERVAL_SECONDS = 30L
    }
}
