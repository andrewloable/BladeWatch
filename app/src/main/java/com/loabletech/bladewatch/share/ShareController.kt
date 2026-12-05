package net.bladewatch.app.share

/**
 * The running share, as ShareService sees it. Implemented by TripShareManager (BladeWatch-1ux8.7);
 * an interface so the service and its tests do not depend on the trip machinery.
 */
interface ShareController {
    /** Start sharing the open manual trip, or return the share already running. */
    fun start(): StartResult

    /** Stop sharing (deletes the share on the server); a no-op when none is running. */
    fun stop()

    fun snapshot(): Snapshot

    /** Upload everything pending now (BladeWatch-1ux8.17). Blocks the caller for the network. */
    fun syncNow(): SyncResult

    data class SyncResult(val success: Boolean, val error: String)

    /** [url] on success; otherwise [error], one of ShareService's StartShare codes. */
    data class StartResult(val url: String?, val error: String?)

    data class Snapshot(val active: Boolean, val url: String, val lastUploadMs: Long, val lastError: String)
}
