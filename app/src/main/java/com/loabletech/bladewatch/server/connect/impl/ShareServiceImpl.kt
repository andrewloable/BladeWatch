package net.bladewatch.app.server.connect.impl

import net.bladewatch.app.server.connect.ConnectDispatcher
import net.bladewatch.app.server.connect.ConnectException
import net.bladewatch.app.server.connect.ConnectResponse
import net.bladewatch.app.share.ShareController
import net.bladewatch.app.share.ShareServerClient
import net.bladewatch.app.share.ShareServerException
import net.bladewatch.app.share.ShareSettings
import org.json.JSONObject

/**
 * bladewatch.v1.ShareService (proto/bladewatch/v1/share.proto, BladeWatch-1ux8.6): pairing with the
 * owner's share server and starting/stopping the share of the open manual trip. The car makes the
 * HTTPS calls itself; the in-car UI and the companion only send the server address and the code.
 * Nothing here ever returns the car token.
 */
class ShareServiceImpl(
    private val settings: ShareSettings,
    private val client: ShareServerClient,
    /** The running share engine; null until trip analytics is up. */
    private val controller: () -> ShareController?,
    private val carName: String = "BladeWatch",
) {

    /** Literal names, not a constant: rpc_surface_parity_test.dart scans for them. */
    fun register(dispatcher: ConnectDispatcher) {
        dispatcher.register("bladewatch.v1.ShareService", "GetShareStatus") { _, _ -> respond(JSONObject().put("status", status())) }
        dispatcher.register("bladewatch.v1.ShareService", "PairShareServer") { req, _ -> pair(req) }
        dispatcher.register("bladewatch.v1.ShareService", "UnpairShareServer") { _, _ -> unpair() }
        dispatcher.register("bladewatch.v1.ShareService", "StartShare") { _, _ -> start() }
        dispatcher.register("bladewatch.v1.ShareService", "StopShare") { _, _ -> stop() }
        dispatcher.register("bladewatch.v1.ShareService", "SyncShare") { _, _ -> sync() }
    }

    internal fun status(): JSONObject {
        val snap = controller()?.snapshot()
        return JSONObject()
            .put("paired", settings.isPaired)
            .put("serverUrl", settings.serverUrl.orEmpty())
            .put("shareActive", snap?.active == true)
            .put("shareUrl", snap?.url.orEmpty())
            .put("lastUploadMs", (snap?.lastUploadMs ?: 0L).toString())
            .put("lastError", snap?.lastError.orEmpty())
    }

    internal fun pair(req: String?): ConnectResponse {
        val body = parse(req)
        val check = ShareSettings.checkUrl(body.optString("serverUrl"))
        val url = check.url ?: return result(false, check.error)
        val code = body.optString("code").trim()
        if (code.isEmpty()) return result(false, "invalid_code")
        val token = try {
            client.pair(url, code, carName)
        } catch (e: ShareServerException) {
            return result(false, e.code)
        }
        // A share on the previous server cannot continue on this one.
        controller()?.stop()
        if (!settings.save(url, token)) return result(false, "server_error")
        return result(true, null)
    }

    internal fun unpair(): ConnectResponse {
        controller()?.stop()
        settings.clear()
        return respond(JSONObject().put("status", status()))
    }

    internal fun start(): ConnectResponse {
        if (!settings.isPaired) return startResult(null, "not_paired")
        val c = controller() ?: return startResult(null, "no_manual_trip")
        val r = c.start()
        return startResult(r.url, r.error)
    }

    internal fun stop(): ConnectResponse {
        controller()?.stop()
        return respond(JSONObject().put("status", status()))
    }

    internal fun sync(): ConnectResponse {
        if (!settings.isPaired) return result(false, "not_paired")
        val c = controller() ?: return result(false, "no_share")
        val r = c.syncNow()
        return result(r.success, r.error.ifEmpty { null })
    }

    private fun result(success: Boolean, error: String?): ConnectResponse = respond(
        JSONObject().put("success", success).put("error", error.orEmpty()).put("status", status())
    )

    private fun startResult(url: String?, error: String?): ConnectResponse = respond(
        JSONObject().put("success", url != null).put("error", error.orEmpty()).put("url", url.orEmpty()).put("status", status())
    )

    private fun respond(json: JSONObject) = ConnectResponse.of(json.toString())

    private fun parse(req: String?): JSONObject = try {
        if (req.isNullOrBlank()) JSONObject() else JSONObject(req)
    } catch (e: Exception) {
        throw ConnectException("invalid_argument", "Malformed request")
    }

}
