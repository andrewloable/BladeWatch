package net.bladewatch.app.share

import java.util.concurrent.atomic.AtomicBoolean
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
 * Nothing here blocks anything else (BladeWatch-1ux8.16): no network call is made while this object's
 * monitor is held, so [snapshot], [toJson] and the trip's own threads never wait behind a slow
 * request. The sampler calls [tickAsync], which hands the upload to [background] (one dedicated
 * thread in the car) and returns at once; [stop] only marks the share gone and queues the delete.
 * [ioLock] serialises uploads and deletes, [startLock] serialises Start, and an upload that finishes
 * after its share was stopped or replaced is discarded.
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
    /** Runs network work off the caller's thread. The default runs it inline (tests). */
    private val background: (Runnable) -> Unit = Runnable::run,
) : ShareController {

    private var shareId: String? = null
    private var shareUrl: String? = null
    private var lastAckedSeq = 0L
    private var lastUploadMs = 0L
    private var lastError = ""
    private var nextAttemptMs = 0L
    private var backoffMs = 0L
    private val pendingDeletes = LinkedHashSet<String>()

    /** Held for the length of an upload or a delete round: one at a time. Never taken while holding `this`. */
    private val ioLock = Any()

    /** Held for the length of a Start, so two taps make one share. Never taken while holding `this`. */
    private val startLock = Any()
    private val inFlight = AtomicBoolean(false)

    override fun start(): ShareController.StartResult = synchronized(startLock) {
        val (tripStart, base, token) = synchronized(this) {
            shareUrl?.let { return ShareController.StartResult(it, null) }
            val ts = manualTripStartMs() ?: return ShareController.StartResult(null, "no_manual_trip")
            val b = settings.serverUrl
            val t = settings.token
            if (b == null || t == null) return ShareController.StartResult(null, "not_paired")
            Triple(ts, b, t)
        }
        val created = try {
            client.createShare(base, token, tripStart) // no lock held
        } catch (e: ShareServerException) {
            synchronized(this) { lastError = e.code }
            return ShareController.StartResult(null, e.code)
        }
        synchronized(this) {
            shareId = created.id
            shareUrl = created.url
            lastAckedSeq = 0
            lastUploadMs = 0
            lastError = ""
            nextAttemptMs = 0
            backoffMs = 0
        }
        persist()
        ShareController.StartResult(created.url, null)
    }

    /** Ends the share here at once; the delete on the server is queued and never waited for. */
    override fun stop() {
        synchronized(this) {
            val id = shareId ?: return
            clearShare()
            pendingDeletes.add(id)
        }
        persist()
        background {
            synchronized(ioLock) { flushDeletes() }
            persist()
        }
    }

    @Synchronized
    override fun snapshot() = ShareController.Snapshot(shareUrl != null, shareUrl.orEmpty(), lastUploadMs, lastError)

    /** The manual trip ended (Stop Trip, or its 7-day auto-stop): the link ends with it. */
    fun onTripEnded() {
        stop()
    }

    /**
     * What the trip sampler calls every few seconds: starts one [tick] on [background] unless one is
     * already running, and returns at once. The sampler never waits for the network.
     */
    fun tickAsync() {
        if (!inFlight.compareAndSet(false, true)) return
        background {
            try {
                tick()
            } finally {
                inFlight.set(false)
            }
        }
    }

    /** Upload what is pending; retry deletes. Blocks the caller for the network: use [tickAsync]. */
    fun tick() {
        synchronized(ioLock) {
            flushDeletes()
            upload(force = false)
        }
    }

    /**
     * Sync now (BladeWatch-1ux8.17): upload everything the server has not acknowledged right away,
     * ignoring the 10 s interval and the retry delay. Blocks only the caller (an RPC thread), and
     * waits its turn behind an upload already in flight. Nothing waiting is a success.
     */
    override fun syncNow(): ShareController.SyncResult {
        var error = ""
        synchronized(ioLock) {
            flushDeletes()
            error = upload(force = true)
        }
        return ShareController.SyncResult(error.isEmpty(), error)
    }

    private class Upload(val id: String, val base: String, val token: String, val pending: List<TripTrack.Point>)

    /**
     * One upload round: "" when it succeeded or there was nothing due, otherwise the error code of
     * the attempt. [force] (Sync now) skips the interval and the retry delay.
     */
    private fun upload(force: Boolean): String {
        var code = ""
        var unpaired = false
        val u = synchronized(this) {
            val id = shareId
            val t = now()
            val base = settings.serverUrl
            val token = settings.token
            when {
                id == null -> {
                    code = "no_share"
                    null
                }
                !force && t < nextAttemptMs -> null
                base == null || token == null -> {
                    clearShare()
                    unpaired = true
                    code = "not_paired"
                    null
                }
                else -> {
                    val pending = track.since(lastAckedSeq)
                    when {
                        pending.isEmpty() -> {
                            // Nothing new (a parked car adds no points) sends nothing: no heartbeat.
                            // A manual sync with nothing waiting means everything is delivered.
                            if (force) {
                                lastError = ""
                                backoffMs = 0
                                nextAttemptMs = 0
                            }
                            null
                        }
                        !force && t - lastUploadMs < UPLOAD_INTERVAL_MS -> null
                        else -> Upload(id, base, token, pending)
                    }
                }
            }
        }
        if (unpaired) persist()
        if (u == null) return code
        var pending = u.pending
        try {
            do {
                val batch = pending.take(ShareServerClient.MAX_BATCH)
                val speed = (batch.lastOrNull() ?: pending.lastOrNull())?.speedKmh ?: 0.0
                val acked = client.postPoints(u.base, u.token, u.id, batch.map { SharePoint(it.seq, it.tMs, it.lat, it.lon, it.speedKmh) },
                    track.distanceKm, speed) // no lock held
                val current = synchronized(this) {
                    if (shareId != u.id) {
                        false // stopped or replaced while the request was out: its result is void
                    } else {
                        lastAckedSeq = maxOf(lastAckedSeq, acked, batch.lastOrNull()?.seq ?: 0L)
                        lastUploadMs = now()
                        true
                    }
                }
                if (!current) return "no_share"
                pending = pending.drop(batch.size)
            } while (pending.isNotEmpty())
            synchronized(this) {
                if (shareId != u.id) return "no_share"
                lastError = ""
                backoffMs = 0
                nextAttemptMs = 0
            }
            persist()
            return ""
        } catch (e: ShareServerException) {
            var ended = false
            synchronized(this) {
                if (shareId != u.id) return "no_share"
                lastError = e.code
                if (e.code == "unauthorized" || e.code == "not_found") {
                    // Revoked, or ended on the server (the owner pressed End, or the janitor): over.
                    clearShare()
                    ended = true
                } else {
                    backoffMs = if (backoffMs == 0L) MIN_BACKOFF_MS else minOf(backoffMs * 2, MAX_BACKOFF_MS)
                    nextAttemptMs = now() + backoffMs
                }
            }
            if (ended) persist()
            return e.code
        }
    }

    /** Must run under [ioLock], never under `this`: takes the lock only to read and update the set. */
    private fun flushDeletes() {
        var base: String? = null
        var token: String? = null
        val ids = synchronized(this) {
            base = settings.serverUrl
            token = settings.token
            if (base == null || token == null) {
                pendingDeletes.clear() // unpaired: the server's janitor removes what is left
                emptyList()
            } else {
                pendingDeletes.toList()
            }
        }
        val b = base ?: return
        val t = token ?: return
        for (id in ids) {
            try {
                client.deleteShare(b, t, id) // no lock held
                synchronized(this) { pendingDeletes.remove(id) }
            } catch (e: ShareServerException) {
                if (e.code == "not_found" || e.code == "unauthorized") synchronized(this) { pendingDeletes.remove(id) } else return
            }
        }
    }

    private fun clearShare() {
        shareId = null
        shareUrl = null
        lastAckedSeq = 0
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
