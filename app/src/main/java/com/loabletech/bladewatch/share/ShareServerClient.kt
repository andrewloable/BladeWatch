package net.bladewatch.app.share

import java.io.IOException
import java.util.concurrent.TimeUnit
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject

/** One position uploaded to the share server (share/API.md). */
data class SharePoint(val seq: Long, val tMs: Long, val lat: Double, val lon: Double, val speedKmh: Double)

/** A failed call, as a code the apps can show: see ShareService's error codes in share.proto. */
class ShareServerException(val code: String) : Exception(code)

/**
 * The car's side of share/API.md (BladeWatch-1ux8.6), over HTTPS with OkHttp. Blocking: call it
 * off any UI or listener thread. The token is sent only in the Authorization header and never
 * logged.
 */
open class ShareServerClient(private val http: OkHttpClient = defaultClient()) {

    /** Created share: its id and the viewer link. */
    data class Created(val id: String, val url: String)

    /** Exchange a pairing code for the car's token. */
    open fun pair(serverUrl: String, code: String, carName: String): String {
        val body = JSONObject().put("code", code).put("carName", carName)
        val res = call(serverUrl, "POST", "/api/v1/car/pair", null, body)
        return res.optString("token").takeIf { it.isNotEmpty() } ?: throw ShareServerException("server_error")
    }

    open fun createShare(serverUrl: String, token: String, tripStartedAt: Long): Created {
        val res = call(serverUrl, "POST", "/api/v1/car/shares", token, JSONObject().put("tripStartedAt", tripStartedAt))
        val id = res.optString("id")
        val url = res.optString("url")
        if (id.isEmpty() || url.isEmpty()) throw ShareServerException("server_error")
        return Created(id, url)
    }

    /** Upload a batch (at most [MAX_BATCH]); returns the highest seq the server holds. */
    open fun postPoints(serverUrl: String, token: String, id: String, points: List<SharePoint>, distanceKm: Double, speedKmh: Double): Long {
        val arr = JSONArray()
        for (p in points) {
            arr.put(JSONObject().put("seq", p.seq).put("tMs", p.tMs).put("lat", p.lat).put("lon", p.lon).put("speedKmh", p.speedKmh))
        }
        val body = JSONObject().put("points", arr)
            .put("distanceKm", distanceKm.coerceAtLeast(0.0)).put("speedKmh", speedKmh.coerceAtLeast(0.0))
        val res = call(serverUrl, "POST", "/api/v1/car/shares/$id/points", token, body)
        // Only the share server says lastSeq. Anything else answering 200 (a captive portal, a proxy)
        // must not count the batch as delivered, or those points would never be sent again.
        if (!res.has("lastSeq")) throw ShareServerException("server_error")
        return res.optLong("lastSeq", 0L)
    }

    open fun deleteShare(serverUrl: String, token: String, id: String) {
        call(serverUrl, "DELETE", "/api/v1/car/shares/$id", token, null)
    }

    private fun call(serverUrl: String, method: String, path: String, token: String?, body: JSONObject?): JSONObject {
        val origin = ShareSettings.checkUrl(serverUrl).url ?: throw ShareServerException("insecure_url")
        val req = Request.Builder().url(origin + path)
            .method(method, body?.toString()?.toRequestBody(JSON))
            .apply { if (token != null) header("Authorization", "Bearer $token") }
            .build()
        try {
            http.newCall(req).execute().use { res ->
                val text = res.body?.string().orEmpty()
                val json = try { if (text.isBlank()) JSONObject() else JSONObject(text) } catch (e: Exception) { JSONObject() }
                if (res.isSuccessful) return json
                // 401 and 404 END a share, so they count only with the share server's own JSON body:
                // the same status from a captive portal, a proxy or an error page while the car's
                // internet is half up is "try again later", and the share carries on once it is back.
                val error = json.optString("error")
                throw ShareServerException(
                    when {
                        res.code == 400 && error == "invalid_code" -> "invalid_code"
                        res.code == 401 && error == "unauthorized" -> "unauthorized"
                        res.code == 404 && error == "not_found" -> "not_found"
                        else -> "server_error"
                    }
                )
            }
        } catch (e: IOException) {
            throw ShareServerException("unreachable")
        }
    }

    companion object {
        /** share/API.md's batch limit. */
        const val MAX_BATCH = 500

        private val JSON = "application/json".toMediaType()

        fun defaultClient(): OkHttpClient = OkHttpClient.Builder()
            .connectTimeout(10, TimeUnit.SECONDS)
            .readTimeout(10, TimeUnit.SECONDS)
            .writeTimeout(10, TimeUnit.SECONDS)
            .followRedirects(false)
            .build()
    }
}
