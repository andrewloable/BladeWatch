package net.bladewatch.app.share

import java.net.URI
import net.bladewatch.app.config.SecretConfigStore

/**
 * The car's pairing with the owner's share server (BladeWatch-1ux8.6): the server's address and the
 * car token it issued. Both live in ONE daemon-only secret section ([SECTION], listed in
 * TcpCommandServer.DAEMON_ONLY_SECRET_SECTIONS), so the token never reaches the app UID and pairing
 * and unpairing change both together. There is no default server: unpaired until the owner pairs.
 */
class ShareSettings(private val store: SecretConfigStore) {

    val serverUrl: String? get() = store.getString(SECTION, KEY_SERVER_URL)?.takeIf { it.isNotEmpty() }

    /** The car token. Never logged, never sent to a client. */
    val token: String? get() = store.getString(SECTION, KEY_TOKEN)?.takeIf { it.isNotEmpty() }

    val isPaired: Boolean get() = serverUrl != null && token != null

    /** Store a pairing. The token goes first: a crash between the two leaves "not paired". */
    fun save(serverUrl: String, token: String): Boolean =
        store.putString(SECTION, KEY_TOKEN, token) && store.putString(SECTION, KEY_SERVER_URL, serverUrl)

    fun clear(): Boolean = store.putString(SECTION, KEY_SERVER_URL, null) && store.putString(SECTION, KEY_TOKEN, null)

    /** A checked server address: [url] when usable, otherwise null and an [error] code. */
    data class UrlCheck(val url: String?, val error: String?)

    companion object {
        const val SECTION = "trip_share"
        const val KEY_SERVER_URL = "server_url"
        const val KEY_TOKEN = "token"

        /**
         * The server address the owner typed, as an origin ("https://host[:port]"), or an error:
         * "insecure_url" for anything but https (http only for localhost, the adb-reverse test
         * setup), "bad_url" for anything that is not a bare origin.
         */
        @JvmStatic
        fun checkUrl(raw: String?): UrlCheck {
            val s = raw?.trim()?.trimEnd('/') ?: return UrlCheck(null, "bad_url")
            val uri = try { URI(s) } catch (e: Exception) { return UrlCheck(null, "bad_url") }
            val host = uri.host?.lowercase()
            if (host.isNullOrEmpty() || !uri.rawPath.isNullOrEmpty() || uri.rawQuery != null ||
                uri.rawFragment != null || uri.rawUserInfo != null
            ) {
                return UrlCheck(null, "bad_url")
            }
            val scheme = uri.scheme?.lowercase()
            val local = host == "localhost" || host == "127.0.0.1"
            if (scheme != "https" && !(scheme == "http" && local)) return UrlCheck(null, "insecure_url")
            val port = if (uri.port > 0) ":${uri.port}" else ""
            return UrlCheck("$scheme://$host$port", null)
        }
    }
}
