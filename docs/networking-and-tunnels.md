# Networking and Tunnels

BladeWatch exposes a local authenticated web server and can optionally front it with LAN access or a Pear (Hyperswarm) peer for the companion app — see [Pear Peer](#pear-peer-hyperswarm) below. Both are opt-in, and no proxy layer sits between either one and the local server. The Tor onion service of v1.3.x was removed in v1.4.0.0 — see [Tor Onion Service (removed)](#tor-onion-service-removed).

## Local Ports

| Port | Bind | Component | Purpose |
| --- | --- | --- | --- |
| `19876` | `127.0.0.1` | `TcpCommandServer` | JSON command IPC for camera daemon control and secret bridge |
| `19877` | `127.0.0.1` | `SurveillanceIpcServer` | JSON IPC for surveillance, GPS, and update actions |
| `8080` | `127.0.0.1` **always** | `HttpServer` | ConnectRPC (`/bladewatch.v1.*`), video, thumbnails, WebSocket streaming, the companion's pairing. Listener trust `LOCAL_APPS` |
| `8444` | `127.0.0.1` **always** | `HttpServer` (TLS) | Pear's way in: the stream pump (`PearStreamPump`, in pear_daemon) connects here, and the companion's TLS runs end to end through the Pear stream to it. Same pinned certificate as 8443, independent of the LAN opt-in. Listener trust `REMOTE` |
| `8443` | `0.0.0.0`, only while LAN access is on | `HttpServer` (TLS) | The same server over TLS for a companion on the same LAN; pinned self-signed certificate (`LanTls`). Listener trust `REMOTE` |
| `18443/udp` | all interfaces, only while LAN access is on | `LanDiscoveryResponder` | Answers a paired companion's HMAC-signed discovery probe with the car's LAN IP, 8443 and the TLS pin; silent to everything else |

Both IPC servers (`19876`/`19877`) authenticate callers with the bootstrap token
in `/data/local/tmp/bladewatch_ipc_token` (`IpcTokenManager`). That file is
world-readable (`644`) on purpose so the app UID can authenticate to the
shell-UID daemon; the secret store it gates remains `600`. The IPC token is not
exposed over HTTP — see `docs/ipc-auth-and-secrets.md`.

## Embedded HTTP Server

The HTTP server serves (all on a single port so the tunnel can expose both
HTTP and WebSocket):

- The companion's auth endpoints (`/auth/pair`, `/auth/companion`).
- The REST API (`/api/*`, `/status`, `/video/*`, `/thumb/*`).
- The ConnectRPC / gRPC-style API under the `/bladewatch.v1.*` route prefix,
  consumed by the in-car UI and the companion. Unary calls use `application/json`, streaming
  uses `application/connect+json`; both require `Connect-Protocol-Version: 1`.
  The Connect handlers wrap the REST handlers, so they share the same auth and
  the same bind. See `docs/http-api-reference.md` for the full surface.
- WebSocket streaming on the `/ws` upgrade path.

Plain HTTP binds `127.0.0.1:8080` under every configuration — plaintext never
leaves the device (BladeWatch-rdtj.4). Before v1.4.0.0, "LAN mode" rebound this
same plain listener to `0.0.0.0:8080`, which put the Bearer JWT, and with it every
vehicle-control endpoint, on a shared Wi-Fi in the clear. That mode is gone.

LAN access is now a SECOND listener: TLS on `0.0.0.0:8443`, opened only while the
owner's opt-in `network.lanHttpEnabled` is on (the key name predates TLS). It is
off by default. The listener re-reads the flag every 5 s, so switching it off
closes the port within seconds, with no daemon restart. TLS 1.2 and 1.3 only.

The certificate is self-signed, EC P-256, and pinned by the companion: its
SHA-256 fingerprint (lowercase hex over the certificate DER) reaches the companion
out of band in the pairing QR, via the `lanTlsInfo` IPC command — never from the
connection being trusted. The key and certificate live in the 600 secret store
(section `lanTls`). **It is never rotated on expiry**: this head unit's clock jumps
at boot, a rotation changes the fingerprint and strands every paired companion,
and pinning never evaluates validity anyway. It is replaced only if missing or
unreadable, which is logged as an error.

A browser pointed at `https://<car>:8443` gets a certificate warning: there is no
CA to vouch for the car, and nothing is served to a browser any more (the web app was removed,
BladeWatch-rdtj.22). The companion app does not need the warning, because it pins.

What turning LAN access on exposes to the rest of the LAN (BladeWatch-cjhz), before any
credential:

- **Any client is served, pinned or not.** Only the companion pins, and every route but
  `/auth/pair` and `/auth/companion` needs a JWT.
- **That a car is there.** Port 8443 answers. The certificate subject used to say
  `CN=BladeWatch`; identities created now say `CN=localhost`. An existing certificate keeps
  its subject, because re-minting it would unpair every companion. The discovery responder (udp/18443)
  stays silent to anything that is not signed with the pairing key.

`SystemService/GetStatus` reports `network.httpBind` (always `127.0.0.1`) and
`network.lanHttpEnabled` (the opt-in). The listener's port and fingerprint reach the in-car UI
over IPC (`lanTlsInfo`), and reach a companion through the pairing QR.

### LAN discovery (udp/18443)

A companion finds the car on its own network by sending it a signed probe, not by
reading the Wi-Fi SSID (which needs `ACCESS_FINE_LOCATION` on Android 10+). If the
car answers, the two share a segment by definition, and the companion connects
straight to 8443 — the path that works even where Hyperswarm cannot (same NAT).

**Probes must be UNICAST — broadcast never reaches the car.** Measured on the head
unit 2026-09-24 (BladeWatch-rdtj.5): valid probes sent to the subnet-directed
broadcast address and to `255.255.255.255` got no reply in six tries, while the same
probes sent to the car's own address were answered every time. The Qualcomm Wi-Fi
firmware drops broadcast and multicast unless someone holds a
`WifiManager.MulticastLock` (`dumpsys wifi`: no locks held), and the daemon cannot
take one — it runs as shell, which lacks `CHANGE_WIFI_MULTICAST_STATE`. Holding one
from the app process would also keep Wi-Fi awake for every multicast packet through
a whole sentry night. iOS independently forbids SENDING broadcast without Apple's
multicast entitlement. So the companion (BladeWatch-rdtj.8) probes the car's
last-known address first, then sweeps its own /24 with the same probe — 254 packets
of 256 bytes, answered only by the car holding the key. Nothing on the car changes:
the responder has always answered unicast.

**The last-known address is probed ALONE, before any sweep (BladeWatch-rdtj.38).**
Measured from a Mac on the car's LAN, 30 tries each: a lone probe to the car was
answered 30 times; the /24 sweep only 12. Every probe to an empty address costs an ARP
request, and that storm (233 incomplete ARP entries after a few sweeps) starved the
car's own resolution — the car's address first in the burst still got 7 of 30, and
pacing or repeating the sweep made it worse. The companion learns the address from the
car itself: each time the route comes up it reads `GetStatus.network` and, when the
type is `wifi` (a cellular address is private too, but on no LAN), keeps the `ip` as
`PairedCar.lanHint`. Only when that address is silent does the sweep run.

**The sweep goes out in slices of 32, each on its own socket, 100 ms apart (BladeWatch-z7s6).**
From a Sony BRAVIA (Android TV 12) a 254-probe burst on one socket never reached the car, near the end of the
/24, in a minute of searching (measured with the pairing probe, 2026-10-04): a probe to an empty address waits in
the kernel for an ARP lookup that will fail, holding socket send buffer, and once that is full Dart's
non-blocking send drops the rest without a word. Sliced, the same TV found the car by sweep alone (its
`lanHint` ignored) 3 times in 3. Staggered rather than one slice after another's timeout, because route
selection waits for the LAN before it tries Pear: a whole /24 still takes about 1.5 s (7 x 100 ms, then the
800 ms reply window), where sequential slices would have cost every connection from away about 6 s.

The exact wire format is in `LanDiscoveryResponder`'s class doc. In short: a probe
is exactly 256 bytes — magic, 16-byte nonce, timestamp, HMAC-SHA256 under the
per-car probe key (`lanDiscovery.probeKey`, carried by the pairing payload), zero
padding. The reply goes unicast to the sender, echoes the nonce, is signed with the
same key, and carries `{ip, port, fp, id}` — routing data and a public certificate
pin only, never a secret.

- **Silent to anything unsigned, replayed, stale or mis-sized.** Answering would
  tell every device on the network that a BladeWatch car is parked there.
- **Never an amplifier.** Probes must be exactly 256 bytes and a reply is enforced
  to be smaller.
- **Freshness is ±24 h, replay protection is a nonce cache on the MONOTONIC clock.**
  This head unit's wall clock jumps after boot, and a tight window silently refuses
  every probe during the skew. Known ceiling: the cache is in memory, so after a
  daemon restart a probe captured in the last 24 h can be answered once more.
- **The car answers; it never advertises.** No unsolicited announcements.

### Pairing over Wi-Fi by number (BladeWatch 1.4.1.2)

A device with no camera to scan the QR -- an Android TV, a desktop -- pairs over the car's Wi-Fi
instead, by comparing a six-digit number on both screens, Bluetooth-style numeric comparison.
Phones always scan the QR. The protocol is `WifiPairing`'s class doc
(`app/src/main/java/com/loabletech/bladewatch/auth/WifiPairing.kt`); the companion's half is
`companion/lib/transport/wifi_pairing.dart`. In short:

1. The owner opens **Pair a device** in the car. That opens the pairing window: the dialog
   refreshes it every 2 s and it lapses 15 s after the last refresh, so it is shut whenever the
   dialog is. Needs **Direct connection** (LAN access) on -- the window's two halves below live on
   the LAN listener.
2. The device looks for the car with an UNSIGNED pairing probe on udp/18443:
   `"BWPAIRQ1" | nonce(16) | zero padding`, exactly 256 bytes. The responder answers it ONLY
   while the window is open, with `"BWPAIRR1" | nonce | {"port":8443}` from its own address --
   routing only, no device id, no pin. Silence otherwise, so the car is invisible on the network
   except while the owner asks. Unicast, like the signed probe, swept 32 hosts at a time: from a
   Sony BRAVIA a 254-probe burst never reached the car, near the end of the /24, in a minute, where slices of 32
   found it on the first pass (2026-10-04).
3. Over TLS to 8443, accepting whatever certificate it is shown and remembering its fingerprint,
   the device sends `start {name, commitment = SHA-256(nonce)}` and gets `{id, carNonce}`; then
   `reveal {id, deviceNonce}`. Both sides compute the number from the car's certificate
   fingerprint and both nonces; the car shows it with the device's name, the device shows it too.
4. The owner taps **Pair** in the car only if the numbers match. The device's `result` poll then
   receives a freshly minted pairing payload -- exactly the QR's -- once. The device checks the
   payload names the certificate it talked to, and redeems the code as usual.

**Why the number means something.** A device in the middle presents ITS certificate to the
victim, so the two numbers are computed from different fingerprints; making them agree means
choosing a nonce after seeing the other side's, which the commitment rules out on both legs. That
leaves a one-in-a-million guess per attempt, five attempts per window, one request at a time.

**Exposure.** Nothing works unless someone in the car has the dialog open and LAN access on, and
nothing pairs without a tap there. The three endpoints answer on the LAN listener only, never over
Pear (`/auth/wifi-pair/*` in `docs/http-api-reference.md`). State is in memory: a daemon restart
cancels everything.

### Listener trust

Every listener declares a `ListenerTrust` (`AuthMiddleware.kt`), and trust belongs
to the listener, not to the peer address. A loopback address proves nothing: the Pear
stream pump connects from `127.0.0.1`, as tor did before it. Only `LOCAL_APPS`
(8080) can reach the Tier 2 loopback safety net or skip the vehicle-action second
factor; every other listener is `REMOTE`. `checkAuth` overloads that do not name a
listener assume `REMOTE`, so a listener added later fails closed.

And even on 8080, `LOCAL_APPS` is for BladeWatch, not for every app on the head unit:
Android loopback is shared. Each connection's peer UID is resolved from `/proc/net`
(`PeerCredentials`, the same check the IPC ports use), and only the BladeWatch app UID,
shell, system and root keep `LOCAL_APPS`; any other app -- or a peer whose UID cannot be
resolved -- is served as `REMOTE` (`AuthMiddleware.effectiveTrust`, BladeWatch-g5u7).
Before that, a debug build handed any installed app the whole API, vehicle control
included, with no credential.

Remote traffic therefore enters on its own listener, never on 8080: the Pear pump on the
TLS listener **8444** (BladeWatch-rdtj.6/.8). tor once landed on 8080, so every remote
request over it skipped the vehicle-control second factor; BladeWatch-ur11 moved it to a
listener of its own (8081), which went with tor. That keeps a remote peer out of the in-car
UI's privileges by construction, not by remembering to mark a tunnel as active — which is
why the Tier 2 bypass no longer asks whether a tunnel is running (that check went with tor,
BladeWatch-rdtj.12): nothing relays into 8080, and `RemoteLoopbackListenerTest` pins the pump
to 8444.

## Authentication

`AuthMiddleware` protects the HTTP server.

Public paths (no auth at all): the companion's `/auth/pair` and `/auth/companion`. Every
`/bladewatch.v1.*` Connect call is protected by the same middleware. The web login
(`/auth/token`, `/auth/logout`, `/auth/status`), the login page, the PWA assets and the static
prefixes were removed with the web app (BladeWatch-rdtj.22).

Note: `/auth/*` paths are routed in `HttpServer.handleClient` before the auth
middleware runs, so they are always reachable; an unknown `/auth/*` path is a 404.

Protected requests require:

- Bearer JWT (`Authorization: Bearer <jwt>`).

There is no cookie session any more.

Release builds require JWT auth even from loopback clients because Android loopback is shared across apps. Debug builds can bypass loopback auth only when tunnel-forwarding headers are absent.

Tunnel-forwarding headers checked by the middleware include:

- `X-Forwarded-*`.
- `CF-*`.
- `X-Real-IP`.
- `Forwarded`.

## Device Token and JWT

The auth manager derives access from a device token shaped from device id and secret. It issues HMAC-SHA256 JWTs with a token epoch so all sessions can be invalidated.

Important behavior:

- JWTs are time-limited.
- Token epoch invalidation can revoke old tokens.
- Device secret belongs in the secret store.
- Tunnel URLs should never be shared without considering token exposure.

## WebSocket Streaming

The HTTP server handles WebSocket upgrades for live H.264 streaming.

Streaming behavior includes:

- Token query promotion for WebSocket auth.
- Cached SPS/PPS delivery.
- IDR frame request support.
- Fragmenting large frames into smaller chunks.
- Separate streaming encoder path from recording.

## Android WebView Networking (REMOVED — historical)

`WebViewFragment` was deleted in Phase 4 (`BladeWatch-81g9.2`) along with the rest
of the native UI. The in-car UI is Flutter and calls the daemon over ConnectRPC directly; the
SPA itself is gone (BladeWatch-rdtj.22).

What it used to do is recorded here because the underlying head-unit quirks have
not gone away and will bite anything that puts a WebView on `127.0.0.1:8080`
again. It loaded `http://127.0.0.1:8080/<page>` and:

- Injected the auth JWT cookie.
- Cleared/restored WebView proxy state around local server access.
- Injected JavaScript routing mutating API requests through `AndroidBridge.httpRequest`.
- Left normal GET navigation asynchronous.
- Bypassed the proxy for local server requests.

The one WebView left is the Vehicle hero (`webview_flutter` on
`assets/web/hero/hero.html`), which loads a Flutter asset over `file://` and does
**not** talk to the daemon, so none of the above applies to it.

## Pear Peer (Hyperswarm)

`pear_daemon` (`PearDaemon`, see `docs/daemons-and-processes.md`) is the remote-access
transport since v1.4.0.0, when it replaced tor. It hosts a bare-kit worklet running pear-end and joins this car's
Hyperswarm topic as both server and client, so a paired companion finds the car through the
public DHT with no account, relay or central server. Opt-in (`PEAR_PEER`, off by default).

**Network footprint.** It opens no listening TCP port. Hyperswarm speaks UDP (UDX) from
ephemeral ports: outbound to the public DHT bootstrap nodes, then peer-to-peer after UDP
hole-punching. Connections are end-to-end encrypted by Hyperswarm itself (Noise handshake).

**The topic is a capability to find the car, not to use it.** It comes from `PearTopic` — a
SHA-256 over a domain tag and a random per-car seed held in the 600 secret store — so it is
unguessable and unique per car, never a hash of a public string. Anyone who learns it can only
attempt a connection; the HTTP API still demands a JWT. The daemon never logs it.

**Same-NAT limitation.** Two peers behind the same NAT generally cannot reach each other
(router hairpinning breaks the hole-punch), which is the common "phone on the same home Wi-Fi
as the parked car" case. That is what the LAN TLS path (BladeWatch-rdtj.4/.5) is for.

**Wire shape to the worklet.** BareKit IPC frames: 4-byte big-endian length, 1-byte type,
UTF-8 JSON body (`PearIpc`). pear-end delivers connection bytes per PEER, base64-encoded in
those JSON frames, so any HTTP carried over it must be multiplexed per stream by BladeWatch.
Only one IPC write may be in flight: bare-kit's `IPC.write(buf, cb)` finishes a partial
write from a `writable()` callback, and a second write issued meanwhile jumps ahead of the
first one's remainder (read off bare-kit 2.5.5's `IPC.class`), so `PearDaemon` queues them.

### Stream multiplexing (`PearMux`, BladeWatch-rdtj.6)

A companion needs several TCP connections to the car at once -- ConnectRPC calls, stills,
clip playback -- over its ONE Pear connection. Each Pear message is one frame (Protomux keeps
message boundaries, so there is no length prefix). Protocol version 2 (BladeWatch-bbvx):

| byte 0 | bytes 1-4 | rest |
|---|---|---|
| `1` OPEN | stream id, u32 BE | 1 byte: protocol version (`2`) |
| `2` DATA | stream id | 1..32768 payload bytes |
| `3` CLOSE | stream id | nothing |
| `4` WINDOW | stream id | u32 BE credit, > 0; u64 BE bytes received so far |
| `5` OPENED | stream id | 16-byte reattach token (car -> companion) |
| `6` REATTACH | stream id | token; u64 BE bytes received; u64 BE receive limit (companion -> car) |
| `7` REATTACHED | stream id | u64 BE bytes received; u64 BE receive limit (car -> companion) |

Only the companion opens streams; the car answers OPEN with OPENED, connects to 127.0.0.1:8444
(`PearStreamPump`, in pear_daemon) and copies bytes both ways, opaque. The bytes are TLS
records -- see "Car authentication over Pear" below -- and inside the TLS, ConnectRPC needs no
changes. Each direction of each stream starts with 256 KiB of credit and the receiver sends
WINDOW as it consumes; a sender never has more than that unacknowledged. This is the only
backpressure there is: pear-end's `connection.write` ignores Protomux's, so without it a stream
on a slow link would pile up in the worklet. CLOSE is a handshake: the side that finishes first
keeps its stream until the other answers with CLOSE, and a side receiving CLOSE delivers what it
already received before closing its socket. Limits, because anyone who knows the topic can
connect: 16 streams per peer, 64 in total, a 15 s connect deadline (byd_cam_daemon may be
restarting), 5 minutes idle, and a peer that sends past its credit loses the stream. The class
docs of `PearMux` and `PearStreamPump` are the spec; the companion's `pear_mux.dart` and
`mux_bridge.dart` implement the mirror. Both ends must speak the same version: the car refuses
an OPEN of any other.

**Streams survive a reconnect (BladeWatch-bbvx).** A Pear connection is reliable while it lives,
so bytes are only lost when it dies. Each side keeps what it sent until a WINDOW says the other
received it. When the connection drops, neither side closes its streams: the car keeps its TCP
connection to 8444, the companion keeps the app's local socket, and both wait up to 60 s
(`PearStreamPump.Limits.graceMs`, `MuxBridge.defaultGrace`). When the companion finds the car
again, the new connection's bridge adopts the old one's streams (`TransportSelector._route`)
and sends REATTACH with each stream's token; the car rebinds the stream to the new connection
and answers REATTACHED, and both resend from the other's received offset and take their credit
from the other's limit. TLS, ConnectRPC and players on top never notice. The token is 128 random
bits from the car, sent only inside the Noise-encrypted connection and compared in constant
time, so another peer on the topic cannot take a stream; a companion only sends it to a peer
that has already proved to be the car (the pinned TLS check). Until REATTACHED arrives the
companion ignores DATA and WINDOW on that stream: after a reconnect the car usually sees the SAME
peer key, pear-end then never reports the old connection closing, and the car may still be
sending into the gap. Local connections the app opens during the gap wait and open once adopted.
The car caps what it keeps for resending at 4 MiB per stream and 32 MiB in total, so a peer
that grants credit and never acknowledges cannot grow its memory. After the grace period, or if
the car is found on the LAN instead, the streams close as before and the app's own retries take
over (`media.dart`). There is no live-video case to handle here: the companion's Live page polls
stills over ordinary requests.

**The companion grants the car a 2 MiB receive window (BladeWatch-rdtj.28).** One stream moves
at most window / round-trip. With the protocol's 256 KiB that is ~50 Mbit/s on the car's LAN
(~41 ms; 41 Mbit/s measured) but only ~2.4 Mbit/s over mobile data (~850 ms; 2.3-5 Mbit/s
measured), below a 6 Mbit/s recording. So `MuxBridge` sends one extra WINDOW right after OPEN
(`MuxBridge.remoteReceiveWindow` minus the initial window) and accepts that much in flight. The
car's `grant()` is uncapped; what bounds it is the resend cap above (4 MiB per stream, 32 MiB in
total), and in pear-end the per-peer stream cap x 2 MiB = 32 MiB in flight. The companion's own
sends toward the car keep the 256 KiB window.

### Car authentication over Pear (TLS inside Pear, BladeWatch-rdtj.8)

Hyperswarm encrypts every connection, but that says nothing about WHO is at the other end.
pear-end's Hyperswarm key pair is random on every worklet start and never exposed to the app,
so a companion cannot pin the car's Pear identity. And the topic is shared: pear-end joins it
as server and client, so the owner's other companions connect to each other there too, and
anyone who ever learned the topic -- a revoked phone, a photographed QR -- could answer as the
car, or relay between a companion and the real car and read its token, JWT and video.

So the companion runs TLS through the Pear stream, end to end to the car's 8444 listener, and
checks the certificate against the same fingerprint pinned at pairing for the LAN path. Only
the car holds that key. A peer counts as the car only once that handshake completes; the
companion tries every peer on the topic at once and drops the ones that never answer
(`findCarOverPear`: 60 s per handshake, `LocalGateway.pearHandshakeTimeout`, within a 90 s
search). A relay sees only TLS records.

### The car's pear-end must tag inbound connections (BladeWatch-ekbp)

pear-end forwards a peer's messages only for topics Hyperswarm has tagged on the connection,
and Hyperswarm tags a connection only when THIS side's own DHT query finds the peer. The car
has usually been on its topic for hours when a phone joins, so the phone's lookup finds the
car and the phone dials in: the car is the accepting side, starts untagged, and flutter_pear
0.4.2's pear-end ignores it -- no connection event, every message dropped -- until the car's
next scheduled refresh, 10 minutes plus up to 2 of jitter. Measured on the head unit
2026-09-24: Hyperswarm connected every time, the pump never saw a single frame.

The fix is upstream, in flutter_pear's pear-end (`tagInboundConnection`): on an inbound
connection the accepting side re-runs discovery straight away, which tags exactly the topics
the peer announces, and holds the peer's messages until then instead of dropping them. The
car's `app/src/main/assets/pear/pear-end.bundle` must be built from a flutter_pear with that
fix -- flutter_pear 0.4.3 or later; 0.4.2's does not work. Until 2026-09-26 the car's copy was
byte-identical to the one inside the published 0.4.4 package (sha256 `089e42ee…`, checked against
the pub.dev archive on 2026-09-24); it is now the published 0.4.5 one, which carries the
accept-unannounced option below. 0.4.4 adds what the car's Pear status needs:
`dht.status`, so "reachable" is HyperDHT's own answer, not a guess from process liveness (rdtj.17).
It also lowers the held-message cap to 256 KiB per untagged connection. Only the car needs it -- a companion is normally the dialing side,
and when it is not, its own lookup right after joining tags the connection in seconds -- and it
changes nothing on the wire, so a fixed car works with a 0.4.2 companion. With it, the first
pinned handshake through Pear took 11.3 s and the whole route 19.9-25 s (same network, public
DHT, 2026-09-24): the car's tagging query is most of that.

### The car accepts companions it cannot find announced (BladeWatch-lw0o)

Tagging by announcement is a race. The accepting side retries discovery at 0, 1, 3, 7, 15 and
30 s and then gives up, and a companion behind a slow or randomizing NAT often has not landed
its announcement by then: its Pear connection forms, the car never uses it, and the route fails
after the 90 s search. Measured 2026-09-26 from a phone hotspot (HyperDHT randomized=true): 5 of
8 routes failed, the companion seeing "swarm connected" and a peer while the car's
`lastCompanionAt` never moved.

So the car joins its topic with `acceptUnannounced` (`PearDaemon.joinParams`): pear-end
attributes an inbound connection to the car's topic the moment it arrives, because it is the
worklet's only topic with that option. The car's `app/src/main/assets/pear/pear-end.bundle` is
the published flutter_pear bundle, byte-identical to the one inside the pub.dev package, and the
companion is pinned to the same release: 0.4.5 added this option, and 0.4.6 added
`--persistent-identity` (BladeWatch-rdtj.24; the 0.4.6 bundle is sha256 `4393af22…`, checked
2026-09-27). An older bundle ignores either flag. From the same hotspot afterwards, every attempt whose Pear
connection formed reached the car (13 of 13); the 7 of 20 that failed never formed a connection
at all -- NAT traversal from a randomizing NAT, BladeWatch-idfn.

The same option lets the companion join WITHOUT announcing (`announce: false`,
`CarSession.open`), so a session no longer leaves a DHT record that outlives it by 20 minutes
and costs every later dialer a failing dial (BladeWatch-qryk). A companion that announces still
works: the car accepts it either way. The car itself still leaves one dead record per
`pear_daemon` restart: pear-end's key pair is random per start.

### Known limitation: hard NATs (BladeWatch-idfn, accepted 2026-09-26)

From a phone hotspot behind a randomizing NAT (HyperDHT `randomized=true`), hole punching to the
car is probabilistic and slow: 7 of 20 cold starts never formed a Pear connection, and the 13
that did took a median of 44 s. The companion reports this as "can't reach the car" and keeps
retrying by itself. The owner's own relay (below) covers this case too, once both sides have the
relay key: Hyperswarm falls back to it after a failed punch.

**Car on its built-in SIM, phone on mobile data: no direct path.** A carrier's CGNAT puts the car
behind a randomizing NAT too. When BOTH ends randomize, hyperdht does not even try to punch: it
aborts with `HOLEPUNCH_DOUBLE_RANDOMIZED_NATS` (`hyperdht/lib/connect.js`), so a phone on mobile
data never reaches a car on cellular. Observed 2026-10-03 from iOS and Android companions on mobile
data: no connection at all. With the car still on its SIM, a phone on home Wi-Fi connected. That
home network is Starlink, CGNAT but consistent (`randomized=false`), so it was the probabilistic
case above, not a guaranteed one. A relay is the only fix. One at home would not work: there is no
port forward behind Starlink's CGNAT, and hyperdht exchanges IPv4 addresses only (`addresses6:
null` in `hyperdht/lib/server.js`), so Starlink's public IPv6 does not help. On 2026-10-03 the
owner declined running a relay; on 2026-10-06 they reversed that, on condition that it is
optional and serves only its owner. That is the next section.

### Owner-run relay (BladeWatch-a7mu)

> **Status (v1.4.1.3):** built, tested and verified on real hardware: the relay server in
> [`relay/`](../relay/), pear-end's `relay.set` (flutter_pear 0.4.9), `PearDaemon`, and "Relay
> access" in both apps. With a relay set up from `relay/README.md` and its key entered in both
> apps, the companion on mobile data connected to a car that was online only through its own SIM.

An owner who needs the SIM-and-mobile-data case runs a **blind relay** (holepunchto/blind-relay)
on a server with a public IPv4 address. It forwards the Noise-encrypted Hyperswarm stream and
cannot read it. Setup: [`relay/README.md`](../relay/README.md). BladeWatch ships no relay, no relay
address and no default key: an owner without a relay connects exactly as before.

**One key, three places.** The owner creates a relay key of 12 digits (`node relay.js --new-key`)
and enters it on the relay, in the in-car app and in every companion, under Settings > **Relay
access** > **Use my relay**. Twelve digits, not six: anyone can scan the DHT for the relay each
candidate key derives, and a million candidates is a short scan that would find every owner's relay
at once.

**What the key becomes.** Every side derives two Ed25519 key pairs from it:

1. salt = BLAKE2b, 16-byte output, of `flutter_pear relay v1 salt`;
2. root = Argon2id13 of the 12 digits with that salt, opslimit 2, memlimit 64 MiB, 32 bytes;
3. seed(role) = BLAKE2b-256 of `flutter_pear relay v1 <role>` followed by root;
4. key pair(role) = `DHT.keyPair(seed)`, for `server` and `member`.

The relay listens under the server key pair, so a member knows which relay to dial. Its firewall
accepts only the member public key. Argon2id makes each guess cost real time and 64 MiB even for
someone who sees the relay's public key on the DHT. The reference implementation and its test
vector are in `relay/relay.js` and `relay/test/relay.test.js`; flutter_pear's pear-end must
reproduce the vector.

**Why the companion needs the key too.** hyperdht opens relay connections with the DHT's
`defaultKeyPair`, not with Hyperswarm's identity: both `connect.js` and `server.js` call
`dht.connect(relayPublicKey)` with no key pair. So each side sets its DHT `defaultKeyPair` to the
member key pair, through pear-end's `relay.set` call (flutter_pear 0.4.9, `Pear.setRelayKey` in
Dart). Hyperswarm itself still connects and listens with `swarm.keyPair`, so the car's permanent
Pear identity is unchanged. If only the car has the key, the car offers the relay and the relay
turns the phone away: the connection fails as it did before.

**When it is used.** Hyperswarm's own policy decides: only while the peer's own NAT randomizes,
or after a punch failed for a reason relaying fixes. A car on its SIM randomizes, so it offers the
relay in every handshake; hyperdht hands that to the dialing companion, which follows it.
Connections that work directly today stay direct.

**What the relay sees.** IP addresses of the car and phones, connection times and volumes. Not
content: the stream is end-to-end encrypted between car and companion. The relay never logs the
key, and logs how many pairings it has matched every 10 minutes, so an owner can spot use that is
not theirs and change the key.

### The companion's side (`companion/lib/transport/`)

The companion's UI talks plain HTTP to `LocalGateway`, a listener on the phone's own loopback,
which forwards each connection to the car over whichever route `TransportSelector` picked:

1. **LAN**, when the car answers a discovery probe (`LanProber`, udp/18443): pinned TLS
   straight to 8443. Lower latency, full bandwidth, and the only path that works when phone
   and car share a NAT.
2. **Pear** otherwise: each connection becomes one `PearMux` stream (`MuxBridge`) with TLS
   through it to 8444, pinned the same way.

Plain HTTP on the loopback needs an explicit allowance on each platform, and it is granted for
the loopback address only: Android's `res/xml/network_security_config.xml` permits cleartext to
`127.0.0.1` and nothing else (without it ExoPlayer refuses every clip, BladeWatch-rdtj.32), and
the iOS and macOS Info.plists set `NSAllowsLocalNetworking`.

The selector reports `discovering` and `failed` as different phases (a DHT lookup can take
30 s or more, and "still looking" must not read as "can't reach the car"). It re-evaluates
when the phone's addresses change (polled every 5 s: it joined or left a Wi-Fi) and when the
Pear connection drops, and retries on its own 30 s after a failure. Either way the phone
never accepts a certificate other than the pinned one.

**Every search for the car is a fresh join (BladeWatch-rdtj.24).** `CarSession` leaves the
topic's old swarm and joins again each time the selector looks for the car -- at start, after a
drop, on a retry, after a network change. A long-lived dial-only swarm did not find the car
again after a car-side restart, and a new swarm also gets the replay of already-established
connections, which `PearSwarm.connections` gives its FIRST listener only. Together with the car's
persistent identity (`--persistent-identity`, see `docs/daemons-and-processes.md`), a car-side
`pear_daemon` restart mid-download measured 3.2 s back to the Pear route, with the download
resuming byte-exact (`companion/integration_test/pear_drop_test.dart`).

## Owner-run share server: live trip location links (BladeWatch-1ux8)

An optional server the owner runs, so a link can show other people where the car is during a manual
trip: the current position and the route since Start Trip. Code in [`share/`](../share/) (Go server,
Angular pages, Docker Compose with `cloudflared`); setup in [`share/README.md`](../share/README.md);
the wire contract in [`share/API.md`](../share/API.md). BladeWatch ships no server, no domain and no
default: with nothing paired, nothing is ever uploaded.

**Push over HTTPS, not Pear.** The car pushes positions to the owner's public domain with OkHttp
(`ShareServerClient`); the server never connects to the car. So sharing works wherever the car has
internet, including a car on its SIM behind CGNAT, and does not depend on the Pear paths above.

**Pairing.** The owner opens the server's admin page (LAN only, see below), makes a pairing code
(8 characters, 10 minutes, single use) and enters it with the server address in the in-car app or
the companion (Settings > Trip Sharing). The car calls `POST /api/v1/car/pair` and keeps the
returned car token (256 random bits; the server stores only its SHA-256) in the daemon-only secret
section `trip_share` with the server address. The address must be `https` (plain `http` only for
`localhost`, the `adb reverse` test setup), and the client follows no redirects.

**Sharing.** Only a MANUAL trip can be shared, on demand (`ShareService.StartShare`). The car keeps a
downsampled track of every open manual trip (`TripTrack`: a point per 20 m of movement, read from
`GpsMonitor`, independent of the trip recorder that pauses with ACC), so a share started late still
shows the route from the start: `TripShareManager` creates the share, uploads the backlog in
500-point batches, then the new points at most every 10 s (the 5 s trip sampler, every other tick,
to save the car's mobile data). A car that is not moving adds no points and so sends nothing at all:
no heartbeat (owner, 2026-12-01); after 2 minutes the viewer says the position is old and the car may
be parked. The server's 24-hour idle expiry therefore ends a share left open on a car parked that long.
Offline it backs off (5 s to 60 s) and loses nothing (the server ignores a seq it holds): the share
stays on through an outage, and the points recorded meanwhile arrive, with their own times, once the
car is back online (at most 60 s later). Only the share server's own JSON answer ends a share (401
`unauthorized`, 404 `not_found`); the same status from a captive portal, a proxy or an error page,
and a 200 without `lastSeq`, are retried like an outage (BladeWatch-1ux8.13). The share never blocks
the car (BladeWatch-1ux8.16): every upload and delete runs on one dedicated daemon thread
(`share-upload`) and no network call is made while `TripShareManager`'s lock is held, so a hanging
server (10 s timeouts) delays only the share itself, never the trip sampler, the status read, or Stop
Share, which returns at once and queues the delete. A request that finishes after its share was
stopped is discarded.

**Sync now** (BladeWatch-1ux8.17): `ShareService.SyncShare`, a button in the in-car share dialog and in
the companion's share controls, makes the car upload everything the server has not acknowledged at
once, ignoring the 10 s interval and the retry delay. It answers success (nothing waiting counts) or
the error code of that attempt (`unreachable`, `server_error`, `unauthorized`/`not_found` when the
server ended the share, `no_share`, `not_paired`). It blocks only its own RPC call, and waits its turn
behind an upload already in flight.
Stop sharing, Stop Trip, the 7-day auto-stop and unpairing all delete the share; a delete that fails
is retried until it lands. One link per trip: sharing again makes a new one.

**Server side.** Two listeners: the public one (8080) that only `cloudflared` reaches (viewer page
`/s/{id}`, viewer API, car API), and the admin one (8081), published only on the owner's LAN address
and never routed by the tunnel; each listener's routes do not exist on the other. The viewer page and API send no Referer (the link is a secret), except the OpenStreetMap tiles,
which send only the origin (`strict-origin`): OSM answers tile requests with no Referer with a 403
"Access blocked" image (BladeWatch-1ux8.14). A viewer polls
every 10 s; an unknown, ended and expired share all get the same 404. The server deletes a share with
no update for 24 hours, or older than 8 days, even if the car never says so. A link is a bearer
secret: anyone who has it sees the car until the share ends. `tools/check_no_share_domain.sh` (run by
CI) keeps any real domain and tunnel credential out of the repository.

## Tor Onion Service (removed)

v1.3.x reached the car through a Tor v3 onion service. v1.4.0.0 removed it
(BladeWatch-rdtj.12): `TorLauncher`, the `TOR_TUNNEL` daemon type, the `tunnelStatus` IPC
command, the REMOTE loopback listener on 8081, the build-time `libtor.so` download, and the
Dashboard's Connect card (onion QR, device ID, web access code). Saved onion URLs and QR codes
stop working, and nothing migrates them: an owner pairs the companion instead.

Nothing on the car cleans up after tor any more (the `LegacyTunnelCleanup` that killed a stale
`bladewatch_tor` and dropped the `TOR_TUNNEL` config key was removed). A car upgraded from v1.3.x
that still has a running tor would keep forwarding its onion port to a now-unbound 127.0.0.1:8081,
so stop it by hand (`killall`, never `pkill -f`). `/data/local/tmp/tor` holds the old onion key and
can be deleted.

For comparison with the Pear numbers, tor measured on the head unit (2026-09-14): 62–75 KB/s,
2.1–6.5 s warm request TTFB, ~82 s cold bootstrap, and the address opened only in Tor Browser
or Onion Browser.

## Still-frame live view (BladeWatch-y78o.1)

`GET /api/stream/still` serves a periodically refreshed JPEG of the full 4-camera mosaic
(1280×960, quality 80; 640×480 before BladeWatch-rdtj.68), or with `?camera=0..3` (Front, Right,
Rear, Left) ONE camera at its native 1280×960. The response header `X-Still-View: mosaic|0..3`
says which it holds: the first second after a switch can still be the previous view. It was built
for browsers with no usable H.264 decoder (Tor Browser on Linux); the web client that selected it is
gone, and the companion labels it "still image, not live video" so the owner never mistakes a stale
frame for a live one.

The companion's live view uses this tier on every platform (BladeWatch-rdtj.11). Stills flow
only while streaming is enabled, and streaming idles out 30 s after the last WebSocket viewer
leaves, which a still-frame viewer never was. Each `/api/stream/still` request therefore
counts as viewer activity (`WebSocketStreamServer.noteStillViewer`), so streaming lasts
exactly as long as someone keeps looking. A 503 means it has not started yet: the companion
calls `StreamService/Enable`, no more than once every 10 s.

**Source (BladeWatch-rdtj.68).** `GpuStillCapture` renders the camera's texture on the GL thread
into a 1280×960 FBO twice a second (by the clock, not a frame count: sentry runs the camera slower) while streaming is enabled: the 2×2 mosaic,
or the requested camera's slice of the 5120×960 strip. It reads back straight into a Bitmap.
Before rdtj.68 the still was sentry's 640×480 AI frame, so a single camera was 320×240. The view
is whatever the last still request asked for: one view for everyone, and two viewers of different
views get alternating frames, each labelled.

**No JPEG encode on the hot camera path.** Sentry's 640×480 buffer
(`SurveillanceEngineGpu.getLatestMosaicFrame()`) still feeds `SurveillanceApiHandler`'s
quadrant-snapshot route. With sentry on, the AI lane refreshes it. With sentry OFF (ACC on)
nothing else reads the mosaic back, so while streaming is enabled the camera reads one frame back
twice a second just for it (`PanoramicCameraGpu`, `STILL_READBACK_FRAME_MODULO`). Before
BladeWatch-rdtj.61 there was no such readback: with ACC on, the still froze at the last sentry
frame, and the companion showed it under a Live badge. The buffer is double-buffered, so the
encoder never reads a half-overwritten frame.

The JPEG encode runs on its own **1-second** timer (`StillFrameRefresher`, the owner's choice,
rdtj.61; it was 5 s), fully decoupled from camera FPS. It encodes only when the buffer holds a new
frame (`mosaicVersion`); otherwise the retained still is served again, byte for byte. Requests
between refreshes cost no encoding. The companion polls once a second, and replaces the picture
only when the bytes differ.

**Step Zero viability (BladeWatch-y78o.1, no physical head unit available this session — see
the issue's own close reason for the full methodology and caveats):** a synthetic
detail-heavy 640×480 JPEG at quality 80 measured 122 KB, chosen as a conservative
(worst-case-compression) proxy for a real camera frame in the absence of device access. At
the then-documented **101 KB/s** sustained onion throughput
(`docs/evaluations/overdrive-remote-communication.md`), a 5-second refresh costs ~24 KB/s —
about a quarter of the budget, leaving headroom for the rest of the page. A 2-second refresh
would use ~60%, too tight; 5 seconds was chosen as the default for that reason. That budget
went with Tor (removed in v1.4.0.0): over Pear, a real 640×480 still is 40–70 KB, so one a second
is 0.3–0.6 Mbit/s, well inside even the 2.3–5 Mbit/s measured on mobile data.

## BladeWatch's Own Network Usage (BladeWatch-t1lg.1)

On a metered head-unit SIM, streaming a live view to a companion over Pear costs real money, and nothing previously told the owner what it costs. `NetworkMonitor` now
tracks BladeWatch's own (own-UID) `TrafficStats.getUidRxBytes`/`getUidTxBytes` totals — **not**
whole-device usage, and not per-app attribution (`NetworkStatsManager`/`PACKAGE_USAGE_STATS` are
deliberately not used; own-UID totals need no permission).

A background sampler (`DataUsageSampler`, `Thread.MIN_PRIORITY`, every 60s) reads both counters
and feeds them to `DataUsageAccumulator` — a pure, `android.*`-free class specifically so its
hardest case (a device reboot resets the cumulative-since-boot counter to near zero) is
unit-testable without a device. The rule: if the new reading is `>=` the last one, add the delta;
if it went backward, a reboot happened and the whole new reading is credited as new traffic,
never subtracted. The running total also rolls over to a new bucket on the local-time month
boundary, keeping the just-finished month's total for "last month."

State (`rxLastReading`, `rxAccumulatedThisMonth`, `rxCurrentMonthKey`, `rxLastMonthTotal`,
`rxLastMonthKey`, and the `tx` equivalents) persists to `UnifiedConfigManager`'s `dataUsage`
section after every sample, so a daemon restart resumes from where it left off instead of
re-crediting a large reading as if it were a reboot. Surfaced as `thisMonthBytes`/`lastMonthBytes`
(rx+tx combined) on `NetworkInfo` in `GetStatus`, and shown on the Flutter Diagnostics screen's
network tile as "X this month."

## Remote Access Security Model

Recommended exposure order:

1. Loopback only.
2. The Pear peer, for paired companions: TLS end to end into 8444 with a pinned certificate,
   JWT on every request.
3. LAN mode only when needed and trusted.

Risk notes:

- LAN mode binds all interfaces and should remain disabled by default.
- The Pear topic is a **rendezvous point, not authentication**. Anyone who learns it can
  find the car on the DHT and attempt a connection; the pinned TLS and JWT auth behind it
  stay mandatory (`PearTopic`).
- Auth tokens must not be logged.
- Release builds intentionally protect loopback.

## Source References

- Local daemon and server ports: [CameraDaemon.java:51](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.java#L51), [CameraDaemon.java:243](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.java#L243), [CameraDaemon.java:381](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.java#L381).
- HTTP bind mode and LAN opt-in: [HttpServer.java:171](../app/src/main/java/com/loabletech/bladewatch/server/HttpServer.java#L171), [UnifiedConfigManager.kt:618](../app/src/main/java/com/loabletech/bladewatch/config/UnifiedConfigManager.kt#L618).
- Connect/gRPC dispatch and service registration: [HttpServer.java:568](../app/src/main/java/com/loabletech/bladewatch/server/HttpServer.java#L568), [ConnectDispatcher.java:72](../app/src/main/java/com/loabletech/bladewatch/server/connect/ConnectDispatcher.java#L72), [CameraDaemon.java:387](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.java#L387).
- Auth middleware, public paths, JWTs, and cookies: [AuthMiddleware.java:40](../app/src/main/java/com/loabletech/bladewatch/server/AuthMiddleware.java#L40), [AuthMiddleware.java:95](../app/src/main/java/com/loabletech/bladewatch/server/AuthMiddleware.java#L95), [AuthApiHandler.java:170](../app/src/main/java/com/loabletech/bladewatch/server/AuthApiHandler.java#L170), [AuthManager.java:446](../app/src/main/java/com/loabletech/bladewatch/auth/AuthManager.java#L446), [AuthManager.java:561](../app/src/main/java/com/loabletech/bladewatch/auth/AuthManager.java#L561).
- IPC token bootstrap: [IpcTokenManager.java:54](../app/src/main/java/com/loabletech/bladewatch/server/IpcTokenManager.java#L54).
- WebSocket streaming path: [HttpServer.java:344](../app/src/main/java/com/loabletech/bladewatch/server/HttpServer.java#L344), [HttpServer.java:1042](../app/src/main/java/com/loabletech/bladewatch/server/HttpServer.java#L1042), [WebSocketStreamServer.java:19](../app/src/main/java/com/loabletech/bladewatch/streaming/WebSocketStreamServer.java#L19).
- Android WebView proxy bypass and cookie injection: `WebViewFragment.kt`, deleted in `BladeWatch-81g9.2` — recover from git history if the behaviour is ever needed again.
- Pear launch path, stream pump and topic: [PearLauncher.kt](../app/src/main/java/com/loabletech/bladewatch/launcher/PearLauncher.kt), [PearDaemon.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearDaemon.kt), [PearStreamPump.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearStreamPump.kt), [PearTopic.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearTopic.kt).
- Pear status over IPC: `pearStatus` in [TcpCommandServer.kt](../app/src/main/java/com/loabletech/bladewatch/server/TcpCommandServer.kt), [PearStatus.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearStatus.kt).
