package net.bladewatch.app.daemon

import java.util.concurrent.atomic.AtomicLong

/**
 * Retries a send until it succeeds, while letting a NEWER send supersede an older one
 * (BladeWatch-4eop).
 *
 * AccSentryDaemon tells CameraDaemon about ACC over one IPC attempt; when that attempt failed the
 * transition was lost. Retrying fixes that, but a retried OFF must never land after the ON that
 * followed it, so each [begin] starts a new generation and an older [run] stops as soon as it is no
 * longer the latest. Callers run [run] on ONE serial thread so the sends themselves stay ordered.
 */
class LatestWinsRetry(
    private val attempts: Int = 5,
    private val delayMs: Long = 2000,
    private val sleep: (Long) -> Unit = { Thread.sleep(it) },
) {
    private val generation = AtomicLong()

    /** Start a new send; any older one still retrying gives up. */
    fun begin(): Long = generation.incrementAndGet()

    /**
     * Call [send] until it returns true, [attempts] run out, or a newer [begin] happened. Returns
     * whether this generation's send succeeded.
     */
    fun run(gen: Long, send: () -> Boolean): Boolean {
        for (i in 1..attempts) {
            if (generation.get() != gen) return false
            if (send()) return true
            if (i < attempts) sleep(delayMs)
        }
        return false
    }
}
