package net.bladewatch.app.storage

import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.Collections
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

/**
 * Media-scan commands run one at a time (2026-12-09): dozens at once used up system_server's
 * binder threads and Android's watchdog restarted the head unit's system.
 */
class SerialShellQueueTest {

    @Test
    fun manyCallers_neverMoreThanOneCommandAtATime_andAllRunInOrderPerCaller() {
        val running = AtomicInteger()
        val most = AtomicInteger()
        val ran = Collections.synchronizedList(ArrayList<String>())
        val done = CountDownLatch(40 * 2)
        val queue = SerialShellQueue { cmd ->
            most.accumulateAndGet(running.incrementAndGet(), ::maxOf)
            Thread.sleep(2)
            ran.add(cmd[0])
            running.decrementAndGet()
            done.countDown()
        }

        val callers = (0 until 40).map { i ->
            Thread { queue.submit(arrayOf("broadcast$i"), arrayOf("insert$i")) }.apply { start() }
        }
        callers.forEach { it.join() }

        assertEquals(true, done.await(10, TimeUnit.SECONDS))
        assertEquals(1, most.get())
        assertEquals(80, ran.size)
        for (i in 0 until 40) assertEquals(ran.indexOf("broadcast$i") + 1, ran.indexOf("insert$i"))
    }

    @Test
    fun submit_doesNotWaitForTheCommand() {
        val release = CountDownLatch(1)
        val queue = SerialShellQueue { release.await(5, TimeUnit.SECONDS) }
        val start = System.nanoTime()
        queue.submit(arrayOf("am", "broadcast"))
        val tookMs = (System.nanoTime() - start) / 1_000_000
        release.countDown()
        assertEquals(true, tookMs < 1000)
    }
}
