package net.bladewatch.app.daemon

import java.io.File
import org.json.JSONArray
import org.json.JSONObject

/**
 * What the Pear peer tells the rest of the car about itself (BladeWatch-rdtj.17): pear_daemon
 * writes it, byd_cam_daemon's `pearStatus` IPC command reads it for the in-car UI.
 *
 * "Running" and "reachable" are different questions, and only the second answers "can I check on
 * my car from work": the process can be alive with the head unit offline. A peer that only waits to
 * be found sits in pear-end's `discovering` state either way, so reachability comes from HyperDHT
 * itself -- pear-end's `dht.status` (flutter_pear 0.4.4+), polled every sweep.
 *
 * Holds counts, times and close stats only -- never the topic, a peer key or anything a companion
 * sent. Mode 600: both daemons run as shell.
 */
class PearStatus(private val file: File, private val now: () -> Long = System::currentTimeMillis) {

    /** pear-end acknowledged `swarm.join` for this car's topic. */
    @Volatile var joined = false

    /** HyperDHT is online; null when this pear-end cannot say (a bundle without `dht.status`). */
    @Volatile var online: Boolean? = null

    @Volatile var companions = 0

    @Volatile var lastCompanionAt: Long? = null

    /**
     * BladeWatch-drsr: whether pear-end took the owner's relay -- "off", "on:" + the first 8 hex of the
     * relay's PUBLIC key (what the relay logs; never the relay key), or "failed:" + an error code. Null
     * before the first relay.set answer (or for a car that never had a relay).
     */
    @Volatile var relay: String? = null

    /** HyperDHT's view: true when peers cannot dial this car directly. Null when unknown. */
    @Volatile var firewalled: Boolean? = null

    /** Whether the most recent companion connection went through the relay. Null before one. */
    @Volatile var lastConnectionRelayed: Boolean? = null

    private val closes = ArrayDeque<JSONObject>()

    /**
     * BladeWatch-rdtj.34: records why a companion's connection closed (pear-end's `connection.close`
     * stats), keeping the last [MAX_CLOSES]; returns the logcat line for it. Only [CLOSE_FIELDS] are
     * copied, so nothing else pear-end sends -- a topic, a key -- can reach the file or the log.
     * Null when this pear-end sends no stats (flutter_pear 0.4.6 and older -- the field was added
     * in 0.4.7).
     */
    @Synchronized
    fun recordClose(stats: JSONObject?): String? {
        if (stats == null) return null
        val entry = JSONObject().put("at", now())
        for (key in CLOSE_FIELDS) if (stats.has(key)) entry.put(key, stats.get(key))
        closes.addLast(entry)
        while (closes.size > MAX_CLOSES) closes.removeFirst()
        return CLOSE_FIELDS.filter(entry::has).joinToString(" ") { "$it=${entry.get(it)}" }
    }

    /** Atomically replaces the file. A failure is only a stale status, never a reason to stop. */
    @Synchronized
    fun write(): Boolean = try {
        val json = JSONObject()
            .put("updatedAt", now())
            .put("joined", joined)
            .put("online", online ?: JSONObject.NULL)
            .put("companions", companions)
            .put("lastCompanionAt", lastCompanionAt ?: JSONObject.NULL)
            .put("relay", relay ?: JSONObject.NULL)
            .put("firewalled", firewalled ?: JSONObject.NULL)
            .put("lastConnectionRelayed", lastConnectionRelayed ?: JSONObject.NULL)
            .put("recentCloses", JSONArray(closes.toList()))
        val tmp = File(file.path + ".tmp")
        tmp.writeText(json.toString())
        tmp.setReadable(false, false)
        tmp.setWritable(false, false)
        tmp.setReadable(true, true)
        tmp.setWritable(true, true)
        tmp.renameTo(file)
    } catch (e: Exception) {
        false
    }

    companion object {
        const val PATH = "/data/local/tmp/pear_status.json"

        const val MAX_CLOSES = 20

        /** pear-end's close stats: counts and codes only (see flutter_pear's CHANGELOG). */
        val CLOSE_FIELDS = listOf("error", "ageMs", "bytesIn", "bytesOut", "rtt", "rtoCount", "retransmits", "ipv6", "relayed")

        /** The [relay] value for pear-end's relay.set answer: [ok] its result, [errCode] its error. */
        @JvmStatic
        fun relayState(ok: JSONObject?, errCode: String?): String {
            if (ok == null) return "failed:" + (errCode?.takeIf { it.isNotEmpty() } ?: "unknown")
            val key = ok.optString("relayPublicKey")
            return if (key.isEmpty()) "off" else "on:" + key.take(8)
        }

        /** Older than three sweeps: pear_daemon has stopped updating it, whatever it last said. */
        const val STALE_MS = 90_000L

        /**
         * The in-car UI's view. `reachable` is true only when the process runs, its status is fresh,
         * the topic is joined and HyperDHT is online; null when this pear-end cannot report DHT
         * state; false otherwise. The companion count only counts while the status is fresh.
         */
        @JvmStatic
        fun report(file: File, running: Boolean, enabled: Boolean, nowMs: Long): JSONObject {
            val stored = try {
                if (file.isFile) JSONObject(file.readText()) else null
            } catch (e: Exception) {
                null
            }
            val fresh = running && stored != null && nowMs - stored.optLong("updatedAt", 0L) in 0..STALE_MS
            val joined = fresh && stored!!.optBoolean("joined", false)
            val online: Boolean? = if (stored == null || stored.isNull("online")) null else stored.optBoolean("online")
            val reachable: Boolean? = when {
                !fresh || !joined -> false
                online == null -> null
                else -> online
            }
            return JSONObject()
                .put("status", "ok")
                .put("running", running)
                .put("enabled", enabled)
                .put("reachable", reachable ?: JSONObject.NULL)
                .put("companions", if (fresh) stored!!.optInt("companions", 0) else 0)
                .put(
                    "lastCompanionAt",
                    if (stored == null || stored.isNull("lastCompanionAt")) JSONObject.NULL else stored.optLong("lastCompanionAt"),
                )
        }
    }
}
