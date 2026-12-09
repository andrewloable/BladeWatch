package net.bladewatch.app.launcher

import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * BladeWatch-di3g.3: the ACC sentry watchdog respawned a dying daemon every 2 s for ever. It still
 * never gives up, but the pause grows while the daemon keeps dying young.
 *
 * Runs [DaemonLauncher.ACC_SENTRY_RESPAWN_LINES] -- the real script text -- under /bin/sh, with a
 * fake daemon that always exits 1 and a `sleep` that prints its argument instead of sleeping.
 */
class AccSentryRespawnTest {

    /** The sleep argument after each of [deaths] deaths; each run lasted [ranSeconds]. */
    private fun delays(deaths: Int, ranSeconds: (Int) -> Int = { 0 }): List<Int> {
        val script = buildString {
            appendLine("LOG_FILE=/dev/null")
            appendLine("sleep() { echo \"\$1\"; }")
            appendLine("FAILS=0")
            for (n in 1..deaths) {
                appendLine("STARTED=\$((\$(date +%s) - ${ranSeconds(n)}))")
                appendLine("EXIT_CODE=1")
                DaemonLauncher.ACC_SENTRY_RESPAWN_LINES.forEach(::appendLine)
            }
        }
        val p = ProcessBuilder("/bin/sh", "-c", script).redirectErrorStream(true).start()
        val out = p.inputStream.bufferedReader().readText().trim()
        assertEquals("script failed: $out", 0, p.waitFor())
        return out.lines().map { it.trim().toInt() }
    }

    @Test
    fun delaysGrowWhenTheDaemonKeepsDying() {
        assertEquals(listOf(2, 4, 8, 16, 32), delays(5))
    }

    @Test
    fun delayIsCapped() {
        assertEquals(300, delays(12).last())
    }

    @Test
    fun aLongRunResetsTheDelay() {
        assertEquals(listOf(2, 4, 8, 2), delays(4) { n -> if (n == 4) 3600 else 0 })
    }

    @Test
    fun neverGivesUp() {
        // No `break` and no `exit`: every one of 20 deaths is followed by a sleep, then a respawn.
        assertEquals(20, delays(20).size)
    }
}
