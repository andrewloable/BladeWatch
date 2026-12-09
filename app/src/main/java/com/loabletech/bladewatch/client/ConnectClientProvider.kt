package net.bladewatch.app.client

import com.connectrpc.Code
import com.connectrpc.ResponseMessage
import com.connectrpc.extensions.GoogleJavaJSONStrategy
import com.connectrpc.impl.ProtocolClient
import com.connectrpc.ProtocolClientConfig
import com.connectrpc.ProtocolClientInterface
import com.connectrpc.okhttp.ConnectOkHttpClient
import com.connectrpc.protocols.NetworkProtocol
import kotlinx.coroutines.runBlocking
import net.bladewatch.app.auth.AuthManager
import net.bladewatch.app.daemon.CameraDaemon
import net.bladewatch.app.grpc.v1.AuthServiceClient
import net.bladewatch.app.grpc.v1.GetStatusRequest
import net.bladewatch.app.grpc.v1.GetStatusResponse
import net.bladewatch.app.grpc.v1.NotificationsServiceClient
import net.bladewatch.app.grpc.v1.RecordingsServiceClient
import net.bladewatch.app.grpc.v1.SafeLocationsServiceClient
import net.bladewatch.app.grpc.v1.SetConfigRequest
import net.bladewatch.app.grpc.v1.SettingsServiceClient
import net.bladewatch.app.grpc.v1.StorageServiceClient
import net.bladewatch.app.grpc.v1.StreamServiceClient
import net.bladewatch.app.grpc.v1.SurveillanceServiceClient
import net.bladewatch.app.grpc.v1.SystemServiceClient
import net.bladewatch.app.grpc.v1.TripsServiceClient
import net.bladewatch.app.grpc.v1.VehicleServiceClient
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import java.net.Proxy
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Singleton ConnectRPC client provider for the Android app.
 *
 * Lazily initialises a single OkHttpClient + ProtocolClient. All service
 * accessors share the same transport. JWT caching: a
 * 4-minute window keyed to AuthManager.getStateVersion() so a rotated secret
 * triggers an immediate re-mint without waiting out the TTL.
 */
object ConnectClientProvider {

    private const val BASE_URL = "http://127.0.0.1:${CameraDaemon.HTTP_PORT}"
    private const val JWT_CACHE_TTL_MS = 4 * 60 * 1000L

    @Volatile private var cachedJwt: String? = null
    @Volatile private var cachedAt: Long = 0L
    @Volatile private var cachedStateVersion: Long = -1L

    /** [withAuth] false only in tests: the JWT interceptor needs the Android auth store. */
    internal fun okHttpFor(connectSecs: Long, readSecs: Long, withAuth: Boolean = true): OkHttpClient =
        OkHttpClient.Builder()
            .proxy(Proxy.NO_PROXY)
            .connectTimeout(connectSecs, TimeUnit.SECONDS)
            .readTimeout(readSecs, TimeUnit.SECONDS)
            .apply { if (withAuth) addInterceptor(jwtInterceptor) }
            .build()

    private fun buildProtocolClient(readTimeoutSecs: Long, connectTimeoutSecs: Long = 5): ProtocolClientInterface {
        return ProtocolClient(
            httpClient = ConnectOkHttpClient(okHttpFor(connectTimeoutSecs, readTimeoutSecs)),
            config = ProtocolClientConfig(
                host = BASE_URL,
                serializationStrategy = GoogleJavaJSONStrategy(),
                networkProtocol = NetworkProtocol.CONNECT,
            )
        )
    }

    private val protocolClient: ProtocolClientInterface by lazy { buildProtocolClient(10) }

    // Long-timeout client for slow operations: volume format (~30-60s), trips DB sync (~120s).
    private val longTimeoutClient: ProtocolClientInterface by lazy { buildProtocolClient(120) }

    // The status overlay's poll (BladeWatch-ot4d.6): a half-started daemon held one poll on the
    // 10 s client, with its retry, for 43 s, and the pill sat frozen that long (2026-12-08).
    internal const val QUICK_CONNECT_SECS = 2L
    internal const val QUICK_READ_SECS = 2L
    private val quickSystemSvc by lazy {
        SystemServiceClient(buildProtocolClient(QUICK_READ_SECS, QUICK_CONNECT_SECS))
    }

    private val jwtInterceptor = Interceptor { chain ->
        val jwt = currentJwt()
        val req = if (jwt != null) {
            chain.request().newBuilder()
                .header("Authorization", "Bearer $jwt")
                .build()
        } else {
            chain.request()
        }
        chain.proceed(req)
    }

    private fun currentJwt(): String? {
        val now = System.currentTimeMillis()
        val cur = cachedJwt
        val curVersion = AuthManager.getStateVersion()
        if (cur != null && (now - cachedAt) < JWT_CACHE_TTL_MS && cachedStateVersion == curVersion) return cur

        val fresh = try {
            if (AuthManager.getState() == null) AuthManager.initialize()
            AuthManager.generateJwt()
        } catch (e: Exception) {
            null
        }
        if (fresh != null) {
            cachedJwt = fresh
            cachedAt = now
            cachedStateVersion = AuthManager.getStateVersion()
        }
        return fresh
    }

    /** Clear the cached JWT — call when the device token is regenerated. */
    @JvmStatic
    fun invalidate() {
        cachedJwt = null
        cachedAt = 0L
        cachedStateVersion = -1L
    }

    private val authSvc by lazy { AuthServiceClient(protocolClient) }
    private val notificationsSvc by lazy { NotificationsServiceClient(protocolClient) }
    private val recordingsSvc by lazy { RecordingsServiceClient(protocolClient) }
    private val longRecordingsSvc by lazy { RecordingsServiceClient(longTimeoutClient) }
    private val safeLocationsSvc by lazy { SafeLocationsServiceClient(protocolClient) }
    private val settingsSvc by lazy { SettingsServiceClient(protocolClient) }
    private val storageSvc by lazy { StorageServiceClient(protocolClient) }
    private val longStorageSvc by lazy { StorageServiceClient(longTimeoutClient) }
    private val streamSvc by lazy { StreamServiceClient(protocolClient) }
    private val surveillanceSvc by lazy { SurveillanceServiceClient(protocolClient) }
    private val longSurveillanceSvc by lazy { SurveillanceServiceClient(longTimeoutClient) }
    private val systemSvc by lazy { SystemServiceClient(protocolClient) }
    private val tripsSvc by lazy { TripsServiceClient(protocolClient) }
    private val longTripsSvc by lazy { TripsServiceClient(longTimeoutClient) }
    private val vehicleSvc by lazy { VehicleServiceClient(protocolClient) }

    @JvmStatic fun authService(): AuthServiceClient = authSvc
    @JvmStatic fun notificationsService(): NotificationsServiceClient = notificationsSvc
    @JvmStatic fun recordingsService(): RecordingsServiceClient = recordingsSvc
    @JvmStatic fun longRecordingsService(): RecordingsServiceClient = longRecordingsSvc
    @JvmStatic fun safeLocationsService(): SafeLocationsServiceClient = safeLocationsSvc
    @JvmStatic fun settingsService(): SettingsServiceClient = settingsSvc
    @JvmStatic fun storageService(): StorageServiceClient = storageSvc
    @JvmStatic fun longStorageService(): StorageServiceClient = longStorageSvc
    @JvmStatic fun streamService(): StreamServiceClient = streamSvc
    @JvmStatic fun surveillanceService(): SurveillanceServiceClient = surveillanceSvc
    @JvmStatic fun longSurveillanceService(): SurveillanceServiceClient = longSurveillanceSvc
    @JvmStatic fun systemService(): SystemServiceClient = systemSvc
    @JvmStatic fun tripsService(): TripsServiceClient = tripsSvc
    @JvmStatic fun longTripsService(): TripsServiceClient = longTripsSvc
    @JvmStatic fun vehicleService(): VehicleServiceClient = vehicleSvc

    /**
     * One short status call for the overlay's 3 s poll; null when the daemon does not answer in
     * time. No retry in here: the next poll is the retry.
     *
     * The cached token is kept after a plain failure and dropped only when the daemon REFUSED it.
     * Dropping it after every failure made the next poll mint a new one, and minting asks the
     * daemon for the secret: on a half-started daemon that waited about 30 s, outside OkHttp's
     * timeouts, and the pill froze for 32 s (measured on the car, 2026-12-08). A restarted daemon
     * keeps its secret, so the cached token is still good. [within] is the hard limit for
     * whatever else may block (the token expiring in the middle of a restart).
     */
    @JvmStatic fun fetchStatusQuickSync(): GetStatusResponse? = within(QUICK_CALL_MS) {
        runBlocking {
            val resp = quickSystemSvc.getStatus(GetStatusRequest.getDefaultInstance(), emptyMap())
            if (resp is ResponseMessage.Success) return@runBlocking resp.message
            if ((resp as? ResponseMessage.Failure)?.cause?.code == Code.UNAUTHENTICATED) {
                AuthManager.refresh()
                invalidate()
            }
            null
        }
    }

    /** Connect 2 s + read 2 s; with the 3 s poll interval the pill is never more than 7 s stale. */
    internal const val QUICK_CALL_MS = 4000L

    // One thread: while a call is stuck, later ones wait behind it and are cancelled unrun.
    private val quickExecutor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "QuickStatus").apply { isDaemon = true }
    }

    /** [block]'s result, or null when it has not returned after [ms]. */
    internal fun <T> within(ms: Long, block: () -> T?): T? {
        val task = quickExecutor.submit(Callable { block() })
        return try {
            task.get(ms, TimeUnit.MILLISECONDS)
        } catch (e: Exception) {
            task.cancel(true)
            null
        }
    }

    /** Blocking helper for Java callers on background threads. */
    @JvmStatic fun postTripsConfigSync(enabled: Boolean) = runBlocking {
        val req = SetConfigRequest.newBuilder().setEnabled(enabled).setHasEnabled(true).build()
        tripsSvc.setConfig(req, emptyMap())
    }
}
