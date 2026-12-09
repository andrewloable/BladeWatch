package net.bladewatch.app.camera

import net.bladewatch.app.logging.DaemonLogger
import net.bladewatch.app.monitor.AccMonitor

/**
 * AVC HAL Warmup — ensures the BYD camera HAL is initialized by com.byd.avc
 * BEFORE our daemon opens the camera.
 *
 * PROBLEM: When ACC turns ON, both our daemon and the native DVR (com.byd.cdr)
 * race to open the panoramic camera. If our daemon opens first, the HAL enters
 * a state where the native DVR can't attach its surface → "no video signal."
 *
 * SOLUTION:
 * 1. Launch com.byd.avc silently (the camera HAL initializer, NOT the DVR)
 * 2. Wait 4 seconds for the HAL to fully initialize in multi-consumer mode
 * 3. THEN open our camera as a secondary consumer
 *
 * Additionally, a 60-second keep-alive watchdog re-pokes com.byd.avc while
 * the pipeline is running and the car is OFF. BYD's system can kill the
 * camera app after inactivity, which destabilizes the HAL for all consumers
 * during ACC OFF sentry mode when the head unit stays awake (charging,
 * surveillance armed). While the car is on it does not poke (BladeWatch-ot4d.3):
 * that would start BYD's camera activity every minute of a drive.
 *
 * MEASURED 2026-12-08 on build QKQ1.210910.001 (BladeWatch-ot4d.5): com.byd.avc has
 * no MainActivity there (only AutoVideoActivity, the reverse/360 view itself, which
 * must NEVER be started from here). `am start` prints "Error type 3 ... does not
 * exist" and still exits 0, so the launch was a silent no-op: nothing is warmed and
 * nothing appears on screen. The launch is now detected as failed ([componentMissing]),
 * logged once, and not repeated. The 4 s wait is skipped then ([SKIP_WAIT_WHEN_MISSING]):
 * five daemon starts without it, with the car on and BYD's dashcam app on screen, left
 * both that app and our own recording working (measured the same day).
 *
 * LIFECYCLE:
 * - start() when pipeline starts (any mode, any ACC state)
 * - stop() when pipeline stops OR daemon shuts down
 */
class AvcHalWarmup(
    private val runLaunch: () -> String = ::runAmStart,
    private val sleep: (Long) -> Unit = { Thread.sleep(it) },
) {

    /** True once a launch reported that the activity does not exist on this firmware. */
    @Volatile
    var componentMissing: Boolean = false
        private set

    @Volatile
    private var keepAliveThread: Thread? = null

    /** Whether the keep-alive watchdog is currently running. */
    @Volatile
    var isActive: Boolean = false
        private set

    @Volatile
    var lastStartedAtMs: Long = 0L
        private set

    @Volatile
    var lastResult: Boolean = false
        private set

    @Volatile
    var lastReason: String = ""
        private set

    @Volatile
    var lastError: String = ""
        private set

    // ==================== One-Shot Warmup ====================

    /**
     * Launches com.byd.avc and blocks for [HAL_WARMUP_DELAY_MS].
     * Call this BEFORE opening the camera on ACC ON transitions.
     *
     * This is a blocking call — run it on a background thread.
     *
     * @param reason human-readable caller reason for logging/status
     * @return true if warmup completed, false if interrupted
     */
    @JvmOverloads
    @Synchronized
    fun warmupAndWait(reason: String? = "unspecified"): Boolean {
        lastStartedAtMs = System.currentTimeMillis()
        lastReason = reason ?: ""
        lastError = ""
        logger.info(
            "Warming up camera HAL via com.byd.avc (waiting " +
                HAL_WARMUP_DELAY_MS + "ms, reason=" + lastReason + ")..."
        )

        if (!componentMissing) launchAvc()

        return try {
            sleep(waitMsFor(componentMissing))
            logger.info("HAL warmup complete — safe to open camera")
            lastResult = true
            true
        } catch (e: InterruptedException) {
            logger.warn("HAL warmup interrupted")
            Thread.currentThread().interrupt()
            lastResult = false
            lastError = e.message ?: ""
            false
        }
    }

    // ==================== Keep-Alive Watchdog ====================

    /**
     * Starts the 60-second keep-alive watchdog.
     * Periodically re-launches com.byd.avc to prevent the system from killing it.
     *
     * Call this after the pipeline has started successfully.
     */
    @Synchronized
    fun startKeepAlive() {
        if (isActive) {
            logger.info("Keep-alive already running")
            return
        }

        isActive = true
        val thread = Thread({
            logger.info(
                "AVC keep-alive watchdog started (interval=" +
                    KEEP_ALIVE_INTERVAL_MS / 1000 + "s)"
            )

            while (isActive && !Thread.currentThread().isInterrupted) {
                try {
                    Thread.sleep(KEEP_ALIVE_INTERVAL_MS)
                } catch (e: InterruptedException) {
                    break
                }

                // Double-check conditions before poking
                if (!isActive) break

                // Re-poke com.byd.avc to keep the camera HAL alive while the car is
                // off: when the head unit stays awake during ACC OFF (charging, sentry
                // mode), the system reaps com.byd.avc and the HAL goes cold. The owning
                // pipeline (CameraDaemon) calls stopKeepAlive() on shutdown.
                //
                // Not while the car is on (BladeWatch-ot4d.3): this starts the activity
                // of BYD's own camera app, once a minute, possibly under the driver's
                // reverse or 360 view, and BYD's apps keep the camera alive themselves then.
                if (!shouldPoke(AccMonitor.isAccOn())) {
                    logger.debug("Keep-alive: car is on, not launching com.byd.avc")
                    continue
                }
                if (componentMissing) continue // nothing to launch on this firmware
                logger.info("Keep-alive: re-launching com.byd.avc")
                launchAvc()
            }

            logger.info("AVC keep-alive watchdog stopped")
        }, "AvcKeepAlive")

        keepAliveThread = thread
        thread.isDaemon = true
        thread.start()
    }

    /**
     * Stops the keep-alive watchdog.
     * Call when pipeline stops, ACC goes OFF, or daemon shuts down.
     */
    @Synchronized
    fun stopKeepAlive() {
        if (!isActive) return

        isActive = false
        keepAliveThread?.interrupt()
        keepAliveThread = null
        logger.info("AVC keep-alive stopped")
    }

    // ==================== Internal ====================

    /**
     * Silently launches com.byd.avc via am start.
     * Runs as UID 2000 (shell) — has permission to launch activities.
     * Uses FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_NO_ANIMATION to avoid
     * bringing it to the foreground or showing any visual disruption.
     *
     * @return false when am reported that the activity does not exist.
     */
    private fun launchAvc(): Boolean {
        if (!launchFailed(runLaunch())) return true
        componentMissing = true
        // incident, not warn: only incident lines reach cam_daemon.log on the car.
        logger.incident("com.byd.avc/.MainActivity does not exist on this firmware: HAL warmup launch is a no-op")
        return false
    }

    companion object {
        /** Whether the keep-alive may launch com.byd.avc now: only while the car is off. */
        internal fun shouldPoke(accOn: Boolean): Boolean = !accOn

        /** Whether am's output says the start failed. Its exit code is 0 either way. */
        internal fun launchFailed(output: String): Boolean =
            output.contains("Error:") || output.contains("Error type")

        /**
         * Skip the wait when there is nothing to wait for. On since five cold camera starts on
         * the car showed BYD's own dashcam app and our recording still work without it
         * (BladeWatch-ot4d.5 part B, 2026-12-08). Set to false to get the 4 s back.
         */
        internal const val SKIP_WAIT_WHEN_MISSING = true

        internal fun waitMsFor(componentMissing: Boolean): Long =
            if (componentMissing && SKIP_WAIT_WHEN_MISSING) 0L else HAL_WARMUP_DELAY_MS

        /** Runs [AVC_LAUNCH_CMD] and returns everything it printed ("" when it could not run). */
        private fun runAmStart(): String = try {
            val process = ProcessBuilder(*AVC_LAUNCH_CMD).redirectErrorStream(true).start()
            val output = process.inputStream.bufferedReader().readText()
            process.waitFor()
            output
        } catch (e: Exception) {
            logger.warn("Failed to launch com.byd.avc: " + e.message)
            ""
        }

        private const val TAG = "AvcHalWarmup"
        private val logger = DaemonLogger.getInstance(TAG)

        /** Time to wait after launching com.byd.avc before opening our camera. */
        private const val HAL_WARMUP_DELAY_MS = 4000L

        /** Interval for keep-alive pokes to prevent system from killing com.byd.avc. */
        private const val KEEP_ALIVE_INTERVAL_MS = 60_000L

        /** The am start command to silently launch com.byd.avc without bringing it to foreground. */
        private val AVC_LAUNCH_CMD = arrayOf(
            "am", "start",
            "--user", "0",
            "-n", "com.byd.avc/.MainActivity",
            "-f", "0x10020000" // FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_NO_ANIMATION
        )
    }
}
