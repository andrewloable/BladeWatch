package net.bladewatch.app.share

import org.json.JSONArray
import org.json.JSONObject

/**
 * The share of the open manual trip (BladeWatch-1ux8.7): creates it on the owner's server when the
 * owner presses Share, then, from [tick] (the trip sampler, every 5 s), uploads what the [TripTrack]
 * has that the server has not acknowledged -- the backlog from the trip's start at once, then live
 * points at most every [UPLOAD_INTERVAL_MS] to save the car's mobile data (owner, 2026-12-01). The
 * route loses nothing: the points wait in the track and go two ticks at a time. Deleted when sharing
 * stops, the trip ends or the car is unpaired.
 *
 * Offline: points wait in the track (nothing is lost; the server ignores seqs it already holds) and
 * attempts back off up to [MAX_BACKOFF_MS]. A delete that fails is kept and retried, so the link stops
 * as soon as the car is back online. A server that answers 401 (car revoked) or 404 (share gone) ends
 * the share here too.
 *
 * Network calls happen on the caller's thread under this object's lock: the sampler thread and the
 * StartShare/StopShare RPC threads serialise, which is the point.
 */
class TripShareManager(
    private val settings: ShareSettings,
    private val client: ShareServerClient,
    private val track: TripTrack,
    /** Start time of the open MANUAL trip, or null when none is open. */
    private val manualTripStartMs: () -> Long?,
    private val now: () -> Long = System::currentTimeMillis,
    /** Called after the persisted state changed (saves the manual trip state). */
    private val persist: () -> Unit = {},
) : ShareController {

    private var shareId: String? = null
    private var shareUrl: String? = null
    private var lastAckedSeq = 0L
    private var lastUploadMs = 0L
    private var lastError = ""
    private var nextAttemptMs = 0L
    private var backoffMs = 0L
    private val pendingDeletes = LinkedHashSet<String>()

    @Synchronized
    override fun start(): ShareController.StartResult {
        shareUrl?.let { return ShareController.StartResult(it, null) }
        val tripStart = manualTripStartMs() ?: return ShareController.StartResult(null, "no_manual_trip")
        val base = settings.serverUrl
        val token = settings.token
        if (base == null || token == null) return ShareController.StartResult(null, "not_paired")
        return try {
            val created = client.createShare(base, token, tripStart)
            shareId = created.id
            shareUrl = created.url
            lastAckedSeq = 0
            lastUploadMs = 0
            lastError = ""
            nextAttemptMs = 0
            backoffMs = 0
            persist()
            ShareController.StartResult(created.url, null)
        } catch (e: ShareServerException) {
            lastError = e.code
            ShareController.StartResult(null, e.code)
        }
    }

    @Synchronized
    override fun stop() {
        val id = shareId ?: return
        clearShare()
        pendingDeletes.add(id)
        flushDeletes()
        persist()
    }

    @Synchronized
    override fun snapshot() = ShareController.Snapshot(shareUrl != null, shareUrl.orEmpty(), lastUploadMs, lastError)

    /** The manual trip ended (Stop Trip, or its 7-day auto-stop): the link ends with it. */
    @Synchronized
    fun onTripEnded() {
        stop()
    }

    /** Upload what is pending; retry deletes. Call every few seconds while a manual trip is open. */
    @Synchronized
    fun tick() {
        if (pendingDeletes.isNotEmpty()) flushDeletes()
        val id = shareId ?: return
        val t = now()
        if (t < nextAttemptMs) return
        val base = settings.serverUrl
        val token = settings.token
        if (base == null || token == null) {
            clearShare()
            persist()
            return
        }
        try {
            var pending = track.since(lastAckedSeq)
            // Nothing new (a parked car adds no points) sends nothing: no heartbeat.
            if (pending.isEmpty() || t - lastUploadMs < UPLOAD_INTERVAL_MS) return
            do {
                val batch = pending.take(ShareServerClient.MAX_BATCH)
                val speed = (batch.lastOrNull() ?: pending.lastOrNull())?.speedKmh ?: 0.0
                val acked = client.postPoints(base, token, id, batch.map { SharePoint(it.seq, it.tMs, it.lat, it.lon, it.speedKmh) },
                    track.distanceKm, speed)
                lastAckedSeq = maxOf(lastAckedSeq, acked, batch.lastOrNull()?.seq ?: 0L)
                lastUploadMs = now()
                pending = pending.drop(batch.size)
            } while (pending.isNotEmpty())
            lastError = ""
            backoffMs = 0
            nextAttemptMs = 0
            persist()
        } catch (e: ShareServerException) {
            lastError = e.code
            if (e.code == "unauthorized" || e.code == "not_found") {
                // Revoked, or ended on the server (the owner pressed End, or the janitor): over.
                clearShare()
                persist()
            } else {
                backoffMs = if (backoffMs == 0L) MIN_BACKOFF_MS else minOf(backoffMs * 2, MAX_BACKOFF_MS)
                nextAttemptMs = now() + backoffMs
            }
        }
    }

    private fun clearShare() {
        shareId = null
        shareUrl = null
        lastAckedSeq = 0
    }

    private fun flushDeletes() {
        val base = settings.serverUrl
        val token = settings.token
        if (base == null || token == null) {
            pendingDeletes.clear() // unpaired: the server's janitor removes what is left
            return
        }
        val it = pendingDeletes.iterator()
        while (it.hasNext()) {
            val id = it.next()
            try {
                client.deleteShare(base, token, id)
                it.remove()
            } catch (e: ShareServerException) {
                if (e.code == "not_found" || e.code == "unauthorized") it.remove() else return
            }
        }
    }

    /** The state to keep with the open manual trip (TripAnalyticsManager's extras, key "share"). */
    @Synchronized
    fun toJson(): JSONObject = JSONObject()
        .put("id", shareId ?: JSONObject.NULL)
        .put("url", shareUrl ?: JSONObject.NULL)
        .put("ackedSeq", lastAckedSeq)
        .put("pendingDeletes", JSONArray(pendingDeletes.toList()))

    /** Resume after a daemon restart. */
    @Synchronized
    fun restore(j: JSONObject?) {
        clearShare()
        pendingDeletes.clear()
        if (j == null) return
        shareId = j.optString("id").takeIf { !j.isNull("id") && it.isNotEmpty() }
        shareUrl = j.optString("url").takeIf { !j.isNull("url") && it.isNotEmpty() }
        if (shareId == null || shareUrl == null) {
            shareId = null
            shareUrl = null
        }
        lastAckedSeq = j.optLong("ackedSeq", 0L)
        j.optJSONArray("pendingDeletes")?.let { a -> for (i in 0 until a.length()) pendingDeletes.add(a.getString(i)) }
    }

    companion object {
        /** New points go at most this often while the car moves. */
        const val UPLOAD_INTERVAL_MS = 10_000L
        const val MIN_BACKOFF_MS = 5_000L
        const val MAX_BACKOFF_MS = 60_000L
    }
}
