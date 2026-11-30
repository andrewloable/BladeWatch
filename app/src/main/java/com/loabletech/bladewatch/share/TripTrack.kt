package net.bladewatch.app.share

import java.io.File
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt
import org.json.JSONObject

/**
 * A downsampled path of the open MANUAL trip (BladeWatch-1ux8.7), kept on the car so a share
 * started late still shows the route from the start. Local only: nothing leaves the car unless the
 * owner shares.
 *
 * Read from GpsMonitor directly, not from TripTelemetryRecorder: the recorder samples every 200 ms
 * into a gzip file and PAUSES while ACC is off, and a missed ACC ON left it paused for the rest of a
 * trip on 2026-11-30 (BladeWatch-4eop).
 *
 * A fix is kept when it is the first or moved at least [MIN_MOVE_M] from the last kept point: a car
 * that is not moving adds nothing, so a shared trip uploads nothing while parked (owner, 2026-12-01:
 * save the car's mobile data; the viewer says the position is old). (0,0) is ignored, and so is a fix
 * older than [MAX_FIX_AGE_MS] once the track has a point (the first is the last known position,
 * whatever its age). Persisted append-only, one JSON line per point; a torn last line
 * after a crash is skipped on load. Thread-safe.
 */
class TripTrack(private val file: File?) {

    data class Point(val seq: Long, val tMs: Long, val lat: Double, val lon: Double, val speedKmh: Double)

    private val points = ArrayList<Point>()

    /** Kilometres between consecutive kept points. */
    @get:Synchronized
    var distanceKm = 0.0
        private set

    @get:Synchronized
    val lastSeq: Long get() = points.lastOrNull()?.seq ?: 0L

    @get:Synchronized
    val size: Int get() = points.size

    /**
     * Offer a GPS fix taken at [fixTimeMs] when the clock reads [nowMs]. Returns whether it was kept.
     */
    @Synchronized
    fun onFix(fixTimeMs: Long, lat: Double, lon: Double, speedKmh: Double, nowMs: Long): Boolean {
        if (lat == 0.0 && lon == 0.0) return false
        if (lat !in -90.0..90.0 || lon !in -180.0..180.0) return false
        val last = points.lastOrNull()
        // The FIRST point is taken whatever its age: the location sidecar stops updating while the
        // car is parked, and a share started before driving off must still show where the car is
        // (with its true time, so the page says how old it is). Measured 2026-12-01: a parked car's
        // last fix was 5.6 h old and the share showed no position at all.
        if (last != null && nowMs - fixTimeMs > MAX_FIX_AGE_MS) return false
        val moved = if (last == null) 0.0 else metres(last.lat, last.lon, lat, lon)
        if (last != null && fixTimeMs <= last.tMs) return false
        if (last != null && moved < MIN_MOVE_M) return false
        val p = Point(lastSeq + 1, fixTimeMs, lat, lon, speedKmh.coerceAtLeast(0.0))
        points.add(p)
        distanceKm += moved / 1000.0
        append(p)
        return true
    }

    /** Points with a seq above [seq], oldest first. */
    @Synchronized
    fun since(seq: Long): List<Point> = points.filter { it.seq > seq }

    /** Read the persisted track back (after a daemon restart). */
    @Synchronized
    fun load() {
        points.clear()
        distanceKm = 0.0
        val f = file ?: return
        if (!f.isFile) return
        f.forEachLine { line ->
            val p = try {
                val j = JSONObject(line)
                Point(j.getLong("seq"), j.getLong("t"), j.getDouble("lat"), j.getDouble("lon"), j.optDouble("v", 0.0))
            } catch (e: Exception) {
                null // a line torn by a crash
            }
            if (p != null && p.seq > lastSeq) {
                points.lastOrNull()?.let { distanceKm += metres(it.lat, it.lon, p.lat, p.lon) / 1000.0 }
                points.add(p)
            }
        }
    }

    /** Forget the track (a new manual trip, or the trip ended). */
    @Synchronized
    fun clear() {
        points.clear()
        distanceKm = 0.0
        file?.delete()
    }

    private fun append(p: Point) {
        val f = file ?: return
        try {
            f.appendText(
                JSONObject().put("seq", p.seq).put("t", p.tMs).put("lat", p.lat).put("lon", p.lon).put("v", p.speedKmh)
                    .toString() + "\n"
            )
        } catch (e: Exception) {
            // Losing a line only thins the route after a restart; the in-memory track is complete.
        }
    }

    companion object {
        const val MIN_MOVE_M = 20.0
        const val MAX_FIX_AGE_MS = 30_000L

        /** Great-circle distance in metres. */
        @JvmStatic
        fun metres(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Double {
            val r = 6_371_000.0
            val dLat = Math.toRadians(lat2 - lat1)
            val dLon = Math.toRadians(lon2 - lon1)
            val a = sin(dLat / 2) * sin(dLat / 2) +
                cos(Math.toRadians(lat1)) * cos(Math.toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2)
            return 2 * r * asin(sqrt(a))
        }
    }
}
