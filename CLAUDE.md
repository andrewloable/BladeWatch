# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**BladeWatch** is an advanced sentry mode / dashcam Android app for BYD vehicles with DiLink v3. It targets `arm64-v8a` only (BYD head units), runs on Android 10+ (API 29+), and deploys to the car's head unit via ADB.

It ships as **two APKs that share one UID**:

| APK | Package | Built from | Role |
|---|---|---|---|
| Service host | `net.bladewatch.app` | `app/` (Gradle `:app`) | Daemons, receivers, foreground services, BYD integration. **No launcher entry, no UI.** |
| In-car UI | `net.bladewatch.incarapp` | `flutter_ui/` (its own Flutter project) | The Flutter app the driver opens. The only launcher icon. |

Both are signed with the same key and declare `android:sharedUserId="net.bladewatch.app"`. That is **load-bearing**: the daemon's loopback IPC on 19876/19877 authorises by peer UID (`PeerCredentials.isTrusted`), and `CoResidentAttackerTest` pins that a separate app holding the world-readable IPC token is rejected. A shared UID lets the Flutter APK pass that gate unchanged — **never widen the gate instead.**

This project was forked from "Overdrive" and rebranded to BladeWatch (package `com.loabletech.bladewatch`). The legacy BladeWatch app is kept at `/Volumes/mandark-1Tb/projects/loabletech/BladeWatch-Legacy` for reference only — do not modify it.

## Execution Mode

Do **not** use subagents, the `Agent` tool, or the `Workflow` tool in this project. Do all work directly in the foreground yourself — investigation, ADB commands, code reads, and edits included. Do not launch background tasks; run commands in the foreground and wait for their result before continuing.

## Git Workflow

Do **not** run `git add`, `git commit`, or `git push` automatically. All commits are reviewed and made manually by the developer. Make code changes and stop — do not stage or commit them.

**Beads commit model**: `.beads/issues.jsonl` and `.beads/export-state.json` are tracked snapshots. Never stage `.beads/backup/*.darc` files — they are large binary Dolt chunks, gitignored, and should never appear in source commits. When running `git add`, target specific source files only, never `git add .` or `git add -A`.

## Device Connection

The test device (BYD head unit) is reached over ADB TCP at **`$CAR_IP:5555`**.
Export `CAR_IP` with your own head unit's LAN address before running any of the
commands below — it is deliberately not hardcoded in this repo:

```bash
export CAR_IP=<your head unit's LAN IP>
```

```bash
# Connect to device
adb connect $CAR_IP:5555

# "No route to host" here does NOT mean the head unit is down. The LOCAL adb
# server gets into this state routinely while the car is up and answering — seen
# repeatedly on this project, including a deploy on 2026-09-19 where the very next
# command after this restart connected first try. Restart the local server and
# retry BEFORE doing any network diagnosis (ping sweeps, ARP scans, checking the
# car's Wi-Fi): those cost minutes and usually find nothing wrong.
adb kill-server && adb start-server
adb connect $CAR_IP:5555

# Verify connection
adb -s $CAR_IP:5555 devices

# Always target this device explicitly when multiple devices may be listed
adb -s $CAR_IP:5555 <command>
```

Always pass `-s $CAR_IP:5555` to every `adb` command to avoid ambiguity if a USB device is also attached.

## Build Commands

The two APKs build independently. `./gradlew` builds the **service host** only;
the Flutter APK is built from `flutter_ui/` with the Flutter toolchain.

```bash
# --- in-car UI (net.bladewatch.incarapp), from flutter_ui/ ---
cd flutter_ui && flutter analyze && flutter test
cd flutter_ui && flutter build apk --target-platform android-arm64 --debug
cd flutter_ui && flutter run -d "$CAR_IP:5555"   # hot reload; no Gradle, no daemon restart

# --- companion (net.bladewatch.companionapp, phones/desktops), from companion/ ---
# NOT a head-unit app: never install it on the car. See "Platform Scope".
cd companion && flutter analyze && flutter test
cd companion && flutter build apk --debug --target-platform android-arm64   # one ABI; omit for all three
cd companion && flutter build macos --debug

# --- every Dart package at once (melos workspace), from the repo root ---
# once: dart pub global activate melos
melos bootstrap && melos run analyze && melos run test

# --- service host (net.bladewatch.app), from the repo root ---
# Debug build
./gradlew assembleDebug

# Release build. With KEYSTORE_FILE/KEYSTORE_PASSWORD/KEY_PASSWORD/KEY_ALIAS set it
# is signed; WITHOUT them BOTH projects now build UNSIGNED (signingConfig = null),
# to be signed later with apksigner. Sign the two APKs with the SAME key or the
# shared UID will not resolve.
./gradlew assembleRelease

# Run unit tests
./gradlew test

# APK filename convention — the git branch is always embedded:
#   app/build/outputs/apk/debug/bladewatch-<branch>-arm64-v8a-debug.apk
# e.g. on branch flutter-refactor:
#   bladewatch-flutter-refactor-arm64-v8a-debug.apk
# This is enforced by applicationVariants.all { } in app/build.gradle.kts.

# Install debug APK to device (branch name is in the filename — see above)
#
# IMPORTANT: Always STOP all running BladeWatch daemons and UNINSTALL the old
# app BEFORE installing a new APK. The shell-launched daemons run as detached
# `app_process` processes (NOT bound to the package manager), so they keep
# running after an uninstall and a plain `install -r` — leaving stale daemons
# with an old native `.so`/lock that block the fresh build (e.g. "Another
# CameraDaemon instance is already running"). Clean reinstall:
adb -s $CAR_IP:5555 shell '
  # Kill watcher launcher scripts first so they do not respawn daemons.
  # Bracket trick (start_[c]am_daemon) prevents the grep from matching this
  # very command line, which would kill the adb shell itself.
  for p in $(ps -A -o PID,ARGS 2>/dev/null | grep -E "start_[c]am_daemon|start_[a]cc_sentry|start_[s]entry|net.bladewatch.[a]pp.daemon" | awk "{print \$1}"); do kill -9 $p 2>/dev/null; done
  sleep 1
  # Kill the daemon processes by name, SPELLED IN FULL. killall matches comm or
  # basename(argv[0]) -- both "sh" for this adb shell -- so it cannot kill the
  # session, and it needs no bracket trick.
  #
  # This block used to say acc_sentry_daemon had to be truncated to
  # acc_sentry_daem because the kernel caps /proc/<pid>/comm at 15 characters.
  # The cap is real; the conclusion was wrong, and the truncated spelling is the
  # one that matches NOTHING. toybox falls back to basename(argv[0]), and these
  # daemons are launched with --nice-name, so argv[0] IS the full name while comm
  # is just "main". Measured on this head unit 2026-09-15:
  #   pidof acc_sentry_daemon -> 4571
  #   pidof acc_sentry_daem   -> (nothing)
  #   pidof main              -> 2851 3102 4571   (comm for all three is "main")
  killall -9 byd_cam_daemon sentry_daemon acc_sentry_daemon pear_daemon 2>/dev/null
  # NO `pkill -9 -f` belt-and-braces line here, and never add one. There used to be
  # one, claiming the bracket trick kept it from matching this shell. It does not, and
  # this is verified-on-device important: toybox pkill matches the pattern as a literal
  # SUBSTRING of each /proc/<pid>/cmdline, and this adb shell's own cmdline is the whole
  # script you are reading -- the pattern included, and the "[b]racketed" spelling too,
  # which substring matching finds in the script text just the same. It killed the adb
  # session mid-procedure (observed: exit 137), so every step after it silently never
  # ran. killall matches `comm` / basename(argv[0]), which is "sh" for this shell, so it
  # cannot match itself.
  #
  # A Tor tunnel left running by a v1.3.x install needs no step here: tor was removed in
  # v1.4.0.0 (BladeWatch-rdtj.12), and the service host kills a stale one on every launch
  # (BladeWatch-rdtj.23).
  am force-stop net.bladewatch.app
  # Remove launcher scripts + stale locks/sentinels so nothing relaunches.
  #
  # !! NEVER widen any of these globs to cover /data/local/tmp/pear (BladeWatch-rdtj.3):
  # !! pear_daemon's storage, which holds the car's permanent Pear identity once a companion
  # !! is paired. Delete it and every paired companion loses the car. Also keep it 0700:
  # !! pear-end creates its corestore inside it as 0777, so the parent's mode is the only
  # !! thing keeping it private. Only the lock FILE /data/local/tmp/pear_daemon.lock may be
  # !! removed.
  # !!
  # !! /data/local/tmp/tor is what a v1.3.x install left behind: the old onion identity key.
  # !! Nothing reads it since v1.4.0.0, but deleting it is still a deliberate owner decision,
  # !! never a side effect of this procedure.
  rm -f /data/local/tmp/start_*.sh /data/local/tmp/camera_daemon.lock /data/local/tmp/*sentry*.lock /data/local/tmp/*sentry*.pid /data/local/tmp/pear_daemon.lock 2>/dev/null
  sleep 1
  ps -A -o PID,ARGS 2>/dev/null | grep -E "byd_cam_daemon|sentry_daemon|acc_sentry|pear_daemo[n]" | grep -v grep || echo "all daemons stopped"
'
# NOTE: killing daemons can briefly drop the ADB-over-TCP connection; if so,
# reconnect: until [ "$(adb -s $CAR_IP:5555 get-state)" = device ]; do adb connect $CAR_IP:5555; sleep 3; done
adb -s $CAR_IP:5555 uninstall net.bladewatch.app
# APK filename includes the branch name (e.g. flutter-refactor):
# NOTE the tr: a branch name containing a slash (feature/v1.3.1.0) would otherwise put a
# DIRECTORY SEPARATOR in the path and adb fails with "failed to stat". Gradle sanitises the
# slash to a dash when it names the APK, so the lookup has to sanitise it the same way.
# Verified on 2026-09-15 -- the unsanitised form below failed on branch feature/v1.3.1.0.
adb -s $CAR_IP:5555 install "app/build/outputs/apk/debug/bladewatch-$(git rev-parse --abbrev-ref HEAD | tr '/' '-')-arm64-v8a-debug.apk"

# LAUNCHING AFTER THE REINSTALL NEEDS --activity-clear-task. MainActivity calls
# moveTaskToBack(true) immediately, so its task record survives force-stop and the
# uninstall/reinstall. A plain `am start` then reports "Activity not started, its
# current task has been brought to the front" (or "intent has been delivered to
# currently running top-most instance") and NO PROCESS IS CREATED -- `pidof
# net.bladewatch.app` stays empty, nothing is logged, and it looks like the app is
# crashing on startup when in fact it never ran. `am start -S` does NOT fix it.
# Measured on this head unit 2026-09-20: three failed launches, then this worked
# first try:
adb -s $CAR_IP:5555 shell 'am force-stop net.bladewatch.app; sleep 1; am start -n net.bladewatch.app/net.bladewatch.app.ui.MainActivity --activity-clear-task --activity-clear-top'
# Note the component is net.bladewatch.app.ui.MainActivity -- the Gradle package
# rename maps com/loabletech/bladewatch/** to net.bladewatch.app.**, so the source
# path and the runtime class name deliberately disagree.

# !! UNINSTALLING WIPES THE APP'S ADB KEY PAIR from its filesDir (AdbShellExecutor
# !! stores it at files/adbkey + files/adbkey.pub). The next launch generates a NEW,
# !! unauthorized key, so every AdbShellExecutor call fails with "ADB auth pending"
# !! and NO DAEMON STARTS until someone taps OK on the car's screen. It cannot be
# !! dismissed remotely: with the panel asleep, screencap is all black, uiautomator
# !! returns "null root node", and key events do not reach the dialog -- even though
# !! dumpsys power still reports "Display Power: state=ON". See BladeWatch-ssoh.
#
# PRESERVE THE KEY ACROSS THE REINSTALL and no tap is needed. Verified working on
# this device 2026-09-14, byte-exact in both directions. DEBUG BUILDS ONLY --
# run-as requires DEBUGGABLE, so a release reinstall always needs the tap.
#
#   # BEFORE the uninstall:
#   adb -s $CAR_IP:5555 exec-out run-as net.bladewatch.app cat files/adbkey     > /tmp/adbkey
#   adb -s $CAR_IP:5555 exec-out run-as net.bladewatch.app cat files/adbkey.pub > /tmp/adbkey.pub
#
#   # ... uninstall + install ... then launch once so filesDir exists, then:
#   adb -s $CAR_IP:5555 shell "run-as net.bladewatch.app sh -c 'cat > files/adbkey'"     < /tmp/adbkey
#   adb -s $CAR_IP:5555 shell "run-as net.bladewatch.app sh -c 'cat > files/adbkey.pub'" < /tmp/adbkey.pub
#
#   # THEN RELAUNCH -- MANDATORY, the restore alone starts nothing:
#   adb -s $CAR_IP:5555 shell 'am force-stop net.bladewatch.app; sleep 1; am start -n net.bladewatch.app/net.bladewatch.app.ui.MainActivity --activity-clear-task --activity-clear-top'
#
#   # AND VERIFY for up to ~90 s. If any line has no pid after that, the car has NO
#   # dashcam/sentry -- stop and fix it, do not move on:
#   adb -s $CAR_IP:5555 shell 'for n in byd_cam_daemon sentry_daemon acc_sentry_daemon; do printf "%s %s\n" $n "$(pidof $n)"; done'
#
#   # Only once all three are up -- until then it is the only copy that can redo the restore:
#   rm -f /tmp/adbkey /tmp/adbkey.pub       # it is a private key -- do not leave it lying around
#
# WHY: the "launch once so filesDir exists" above runs BEFORE the key is back, so that
# process loaded a freshly generated, UNAUTHORIZED key and could not launch a single
# daemon; rewriting the files later does not reach the already-running process. Skipping
# this relaunch left the car without dashcam or sentry overnight on 2026-09-23 while the
# procedure appeared to have succeeded (BladeWatch-10u6). Measured 2026-09-24: all three
# daemons back 55-65 s after the relaunch.
#
# Any LATER `install -r` kills the app process too, so re-run the relaunch + verify after
# it. (`install -r` itself never touches files/adbkey -- only an uninstall does.)
#
# NEVER move this key to shared storage to "solve" this. A world-readable ADB
# private key hands any installed app shell-level ADB on the head unit.

# !! EVERY install or update of EITHER APK (install -r included) makes BYD restrict the
# !! shared UID from starting at boot again: the NEXT REBOOT then starts no daemon, no dashcam,
# !! no sentry, until someone opens the app (BladeWatch-8net). After installing, allow both
# !! BladeWatch entries in BYD Auto-Start (uncheck both) on the head unit -- an owner action; no
# !! shell or app code can do it (signature permission). To open it:
# !!   adb -s $CAR_IP:5555 shell am start -n com.byd.appstartmanagement/.frame.AppStartManagement
# !! Details: docs/daemons-and-processes.md "After a reboot".

# The FLUTTER APK needs none of the above -- it installs over itself:
adb -s $CAR_IP:5555 install flutter_ui/build/app/outputs/flutter-apk/app-debug.apk

# Both packages MUST report the same UID or privileged IPC is refused:
adb -s $CAR_IP:5555 shell 'dumpsys package net.bladewatch.app | grep userId'
adb -s $CAR_IP:5555 shell 'dumpsys package net.bladewatch.incarapp | grep userId'

# Clear all logs (logcat buffer + daemon log files + debug app log)
adb -s $CAR_IP:5555 logcat -c
adb -s $CAR_IP:5555 shell 'rm -f /data/local/tmp/*.log /data/local/tmp/*.log.*; rm -f /storage/emulated/0/BladeWatch/data/debug_app.log'

# View live logcat (filter to BladeWatch tags)
adb -s $CAR_IP:5555 logcat -s BladeWatch:V CameraDaemon:V SentryDaemon:V AccSentryDaemon:V
```

Native dependencies (OpenH264, opencv-mobile) are auto-downloaded by Gradle before any CMake/ExternalNative task. No manual download step needed.

### Release builds in CI

`.github/workflows/release.yml` builds everything a `v*` tag on main releases and attaches it
to the GitHub Release: **five APKs** (the two car APKs and the companion for arm64-v8a,
armeabi-v7a and x86_64), the companion for macOS (arm64 and x86_64 zips), Windows and Linux, and
**the owner-run relay** as `bladewatch-relay-<tag>.tar.gz` (job `build-relay`: the relay's tests,
then exactly its six files, no node_modules; relay/README.md installs from that link). It needs
**no secrets**: every app comes out unsigned, and the workflow fails if any APK is signed or if
the APK count is not exactly five. Sign the car pair
afterwards with the same key — `android:sharedUserId` only collapses them into one
UID when the certificates are identical. The companion needs no matching key, but every
release of it must use the same key, or phones cannot update it.

A tag build is a **detached HEAD**, so the branch embedded in the service host APK
filename becomes the literal `HEAD`; the workflow globs for the file and stamps the
tag on the uploaded name rather than relying on that convention.

See `docs/build-and-operations.md` for the toolchain pins and the signing recipe.

## Architecture

BladeWatch is a hybrid Android + shell-daemon app. The critical design split:

**Flutter UI process** (`net.bladewatch.incarapp`) — every screen, in Dart under `flutter_ui/lib/`, with plain `ChangeNotifier` controllers (no Riverpod/BLoC). Talks to the daemon over ConnectRPC on 8080 with a JWT; privileged operations go through MethodChannels to a small Kotlin layer **in the same APK**, which uses loopback IPC on 19876. On first `onResume` it explicitly starts the service host's `MainActivity` (`wakeServiceHost()`) — an explicit component start, because BYD's `ssc_skip` suppresses broadcasts to the app package unless it is allowed in BYD Auto-Start, which every install/update resets (docs/daemons-and-processes.md, "After a reboot").

**Service host process** (`net.bladewatch.app`) — no UI: `BladeWatchApplication`, `MainActivity` (startup bootstrap only — extends `Activity`, never calls `setContentView`, `moveTaskToBack(true)` immediately; kept `exported` as the ADB recovery path), boot/power receivers, `DaemonKeepaliveService`, `DaemonStartupManager`, `StatusOverlayService`.

**Shell-launched daemon processes** — launched via `app_process` ADB shell, run outside Activity lifecycle:
- `CameraDaemon` — the central long-running process. Owns the camera/GPU pipeline, H.264/H.265 recording, WebSocket live streaming, HTTP API server (`127.0.0.1:8080` for the in-car UI, `127.0.0.1:8444` REMOTE TLS for the Pear pump, `0.0.0.0:8443` TLS when LAN access is on), TCP command server (`127.0.0.1:19876`), surveillance IPC server (`127.0.0.1:19877`), telemetry, trips.
- `SentryDaemon` / `AccSentryDaemon` — surveillance orchestration.
- `PearDaemon` (`pear_daemon`, launched by `PearLauncher`) — the Pear peer, BladeWatch's only remote-access path since v1.4.0.0 (epic BladeWatch-rdtj). Hosts a bare-kit worklet running pear-end and joins this car's Hyperswarm topic (`PearTopic`, seeded from the secret store). **Opt-in** (`PEAR_PEER`, off by default; pairing switches it on). Runs only with six verified runtime requirements — see its class doc; the two that bite first are a stand-in Application (bare-kit's worker-thread hook aborts on a null `currentApplication()`) and `-Djava.library.path` with the APK's lib dir FIRST. **`/data/local/tmp/pear` holds the car's permanent Pear identity — never delete it.**
- **No tunnel daemons.** The Tor onion service was removed in v1.4.0.0 (BladeWatch-rdtj.12), after cloudflared, Tailscale, sing-box and the Telegram daemon; do not re-add generic kills for any of them. Nothing on the car cleans up after tor any more; a v1.3.x car with a stale `bladewatch_tor` must have it stopped by hand. With tor went the REMOTE loopback listener on 8081 — nothing relays into 8080, which is why the Tier 2 loopback bypass no longer needs a tunnel-active check. See `docs/networking-and-tunnels.md`.

**No web app.** The Angular SPA under `web/`, its static serving in `HttpServer`, its `/auth/token` login and cookie session, and Web Push were removed in BladeWatch-rdtj.22: the in-car UI is Flutter and remote access is the companion (which collects alerts from the car's store-and-forward inbox). The car serves only Connect RPC, `/ws`, `/video/*`, `/thumb/*` and the companion's `/auth/pair` + `/auth/companion`; every other path is a 404 or 401. `/data/local/tmp/web` still exists on the car, but holds only `server-i18n` (the car's own localized error texts) and `shared/models` (the 3D model manifest `ModelsApiHandler` reads).

**BYD integrations** — local firmware APIs accessed via reflection (stubs in `android.hardware.*` and `android.os.*` compile against stubs; real classes loaded at runtime from boot classloader). **Local SDK only — there is no BYD cloud path.** The whole `byd/cloud/` package (client, MQTT subscriber, Bangcle white-box crypto) was deleted in `61b4d7f`; `VehicleCommandRouter.Path` is now `{SDK, NONE}`, and commands that only ever had a cloud implementation (Lock, Unlock, Flash, FindCar, SetBatteryHeat, charging schedule) resolve to `NOT_SUPPORTED`. See `docs/byd-integrations.md`.

### Startup Timing

Daemon launch is intentionally staggered to let the head unit settle: core daemons start ~45s after boot, optional daemons ~60s, health checks begin ~90s repeating every 30s. Camera daemon starts first; sentry daemons start behind it.

### Cross-Process Coordination

All cross-process config and secrets live under `/data/local/tmp`:
- Config: `/storage/emulated/0/BladeWatch/data/bladewatch_config.json` (canonical, owned by `UnifiedConfigManager`), mirrored to `/data/local/tmp/bladewatch_config.json` for older readers -- read the canonical file when checking a value
- Secrets: `/data/local/tmp/bladewatch_secrets.json` (owned by `SecretConfigStore`)
- Media: `/storage/emulated/0/BladeWatch/{recordings,surveillance,proximity,trips}`

The Android app cannot write secrets directly when running as app UID — it uses the TCP command bridge to have the daemon (shell UID) write them.

### Native Code

C++17 sources in `app/src/main/cpp/`:
- `camera/` — `HardwareBufferTextureBinder` (GPU texture binding)
- `surveillance/` — `motion_pipeline_v2`, `texture_tracker`, `native_motion` (OpenCV-based motion detection)
- CMakeLists.txt links OpenH264, opencv-mobile, and TensorFlow Lite GPU delegate

### Surveillance Pipeline

```
Camera frame → GPU downscale → native motion pipeline → per-quadrant state
  → optional TFLite YOLO11n gate → event decision
  → event recording + notification (the companion collects it from the car's inbox)
```

## Key Source Locations

- In-car UI (Flutter): [flutter_ui/lib/main.dart](flutter_ui/lib/main.dart), [flutter_ui/lib/shell/](flutter_ui/lib/shell/), [flutter_ui/lib/screens/](flutter_ui/lib/screens/), [packages/bladewatch_theme/lib/](packages/bladewatch_theme/lib/) (shared with the companion; flutter_ui/lib/theme re-exports it), [flutter_ui/lib/l10n/](flutter_ui/lib/l10n/)
- Connect client + generated messages, shared by both Flutter apps: [packages/bladewatch_rpc/lib/rpc/](packages/bladewatch_rpc/lib/rpc/), [packages/bladewatch_rpc/lib/gen/](packages/bladewatch_rpc/lib/gen/) (was `flutter_ui/lib/rpc` + `lib/gen/bladewatch` until BladeWatch-rdtj.10)
- Companion app (phones/TVs/desktops, flutter_pear): [companion/lib/main.dart](companion/lib/main.dart), [companion/lib/app.dart](companion/lib/app.dart) (shell), [companion/lib/tv.dart](companion/lib/tv.dart) (Android TV remote navigation), [companion/lib/transport/wifi_pairing.dart](companion/lib/transport/wifi_pairing.dart) (pairing by number; the car's half is [WifiPairing.kt](app/src/main/java/com/loabletech/bladewatch/auth/WifiPairing.kt)), [companion/lib/car/](companion/lib/car/) (session, store, connection-state page), [companion/lib/screens/](companion/lib/screens/) (one per web page), [companion/lib/transport/](companion/lib/transport/); strings are the web catalogs in [companion/assets/i18n/](companion/assets/i18n/) read by [companion/lib/i18n.dart](companion/lib/i18n.dart); workspace: [melos.yaml](melos.yaml)
- Flutter-side Kotlin (MethodChannels + Live View texture plugin): [flutter_ui/android/app/src/main/kotlin/net/bladewatch/bladewatch_ui/MainActivity.kt](flutter_ui/android/app/src/main/kotlin/net/bladewatch/bladewatch_ui/MainActivity.kt)
- Service host entry: [BladeWatchApplication.kt](app/src/main/java/com/loabletech/bladewatch/BladeWatchApplication.kt), [MainActivity.kt](app/src/main/java/com/loabletech/bladewatch/ui/MainActivity.kt) (bootstrap only)
- Daemon launch: [DaemonStartupManager.kt](app/src/main/java/com/loabletech/bladewatch/ui/daemon/DaemonStartupManager.kt), [AdbDaemonLauncher.kt](app/src/main/java/com/loabletech/bladewatch/launcher/AdbDaemonLauncher.kt), [DaemonBootstrap.kt](app/src/main/java/com/loabletech/bladewatch/daemon/DaemonBootstrap.kt)
- Central daemon: [CameraDaemon.kt](app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt)
- HTTP server: [HttpServer.kt](app/src/main/java/com/loabletech/bladewatch/server/HttpServer.kt)
- Auth: [AuthManager.kt](app/src/main/java/com/loabletech/bladewatch/auth/AuthManager.kt), [AuthMiddleware.kt](app/src/main/java/com/loabletech/bladewatch/server/AuthMiddleware.kt)
- GPU pipeline: [GpuSurveillancePipeline.kt](app/src/main/java/com/loabletech/bladewatch/surveillance/GpuSurveillancePipeline.kt), [PanoramicCameraGpu.kt](app/src/main/java/com/loabletech/bladewatch/camera/PanoramicCameraGpu.kt)
- BYD local: [BydDataCollector.kt](app/src/main/java/com/loabletech/bladewatch/byd/BydDataCollector.kt)
- Config: [UnifiedConfigManager.kt](app/src/main/java/com/loabletech/bladewatch/config/UnifiedConfigManager.kt), [SecretConfigStore.kt](app/src/main/java/com/loabletech/bladewatch/config/SecretConfigStore.kt)
- Owner-run share server (optional, epic BladeWatch-1ux8): [share/README.md](share/README.md), [share/API.md](share/API.md) (the wire contract), Go server [share/server/](share/server/), Angular pages [share/web/](share/web/); car side [app/src/main/java/com/loabletech/bladewatch/share/](app/src/main/java/com/loabletech/bladewatch/share/) (ShareSettings, ShareServerClient, TripTrack, TripShareManager) and [ShareServiceImpl.kt](app/src/main/java/com/loabletech/bladewatch/server/connect/impl/ShareServiceImpl.kt). No default server, no domain in the repo.
- Owner-run Pear relay (optional, epic BladeWatch-a7mu): [relay/relay.js](relay/relay.js) is the server AND the reference for how the 12-digit relay key becomes key pairs; setup guide [relay/README.md](relay/README.md); design in `docs/networking-and-tunnels.md` "Owner-run relay". Never ship a relay key, address or default relay.

## BYD SDK Stub Pattern

Classes in `android.hardware.*` and `android.os.*` are **compile-time stubs only**. At runtime on BYD devices, the real SDK classes are loaded by the boot classloader (higher priority). All manager code uses `Class.forName()` reflection — the stubs in the APK are never instantiated. Do not change this pattern.

## Logging

`DaemonLogConfig.java` controls log verbosity. The release build Gradle script auto-detects if any logging flags are `true` — if so, `proguard-rules-strip-logs.pro` is excluded and log calls survive R8. In production (all flags false), R8 strips all log calls from bytecode. Do not enable logging flags in commits intended for release.

## Platform Scope (read before writing or running any test)

Three front-ends with **different** platform scopes. Confusing them wastes effort on targets that
do not exist, or skips a target that does.

**Native Flutter app (`flutter_ui/`) — BYD Android head unit ONLY.**
One device: arm64, BYD DiLink v3, Android 10 / API 29. There is no in-car UI on a phone, a
tablet, a desktop or a browser — the owner's phones and desktops get the companion app below,
never a build of this one.

- **Do NOT test, build, or debug for iOS, macOS, Windows, Linux or Flutter web.** Not with
  simulators, not with `flutter test -d chrome`, not "just to check".
- **Do NOT add or restore those platform directories.** `flutter create .`, some `flutter pub
  get` paths, and plugins that run platform scaffolding will silently recreate them; they are
  removed on purpose and `app/build.gradle.kts` enforces their absence.
- An iOS build failure is **not a bug to fix** — it is a target that should not exist. The same
  goes for a plugin that "supports only desktop/web": it resolves fine on a dev machine and
  fails at APK build time.
- macOS hosts complicate this: a transitive dependency (`objective_c`, pulled in by
  `video_player` / `webview_flutter`'s darwin implementations) runs a native-asset build hook
  that calls `xcrun`, so an unaccepted Xcode licence blocks `flutter test` entirely. That is a
  host-toolchain problem, not an iOS target — fix it with `sudo xcodebuild -license accept`,
  never by adding iOS support.

**Companion app (`companion/`) — phones, TVs and desktops: Android (Android TV included), iOS, macOS, Windows, Linux.**
The owner's app for reaching the car from anywhere over Pear (flutter_pear, the same stack the
car's `pear_daemon` runs), or directly when on the car's LAN (epic BladeWatch-rdtj). It is the
**one** place in this repo where iOS/macOS/Windows/Linux targets are correct — a platform
directory belongs here, never under `flutter_ui/`. It never runs on the head unit.

- **Android TV** (1.4.1.2) is the same Android build: `isAndroidTv()` (the leanback feature) switches
  on remote-control navigation in `companion/lib/tv.dart` -- the focus ring, `TvPane` columns,
  scroll-before-leave, `tvReadable` rows, `tvSlider`, the map without focus -- and Wi-Fi pairing by
  number instead of the camera scan (desktops get Wi-Fi pairing too; phones keep the scan). Test TV
  behaviour with widget tests under `DpadFieldExit` (see `companion/test/tv_test.dart`), and on a real
  TV with `adb shell input keyevent 19/20/21/22/23/4`. Mind the TV's screensaver: keys sent while it is
  up drive Google TV's own settings panel, not the app.

- flutter_pear is pinned **exactly** (`flutter_pear: 0.4.15`) — never a caret; before 1.0 its
  minor versions may break the API.
- Android ships arm64-v8a, armeabi-v7a (Android TV, since flutter_pear 0.4.8) and x86_64, and
  releases ship **one APK per ABI**: `abiFilters` follows `--target-platform`
  (`flutter build apk --release --target-platform android-arm` = the TV APK). That holds **only**
  because `companion/android/gradle.properties` sets `disable-abi-filtering=true`: without it the
  Flutter Gradle plugin silently replaces the app's `abiFilters` with its own list.
  `--split-per-abi` therefore fails at configuration — intended; build once per ABI instead.
- macOS builds universal; `tools/thin_macos_app.sh` makes the per-architecture copies releases
  ship. Windows and Linux are x64 only (all flutter_pear ships).
- `flutter test` covers Dart logic (flutter_pear_test ships fakes). `integration_test/` boots
  the REAL worklet and needs a real target: `flutter test integration_test -d macos`, or an
  API 29+ arm64 emulator. Never treat two peers on one machine or behind one NAT as a real P2P
  test — router hairpinning fails it with no flutter_pear code involved.

**Web app — removed (BladeWatch-rdtj.22).** There is no browser client any more, so there is no
web toolchain: no Node/npm requirement to build, no `web/` project, no Playwright. The only phone and
desktop client is the companion above.

**Share server pages — `share/web` (BladeWatch-1ux8).** The one Angular/Node project left: the public
viewer page and LAN-only admin page of the OPTIONAL owner-run share server, embedded in its Go binary
(`share/server`). Not a car or companion client, not built by Gradle; `cd share/web && npm ci && npx
ng test --watch=false` and `cd share/server && go test ./...`. Never put an owner's domain, admin
password or tunnel token in the repo: `tools/check_no_share_domain.sh` (CI) fails on them.

## Testing

**Service host (Kotlin/Java)** — 290 JVM test files (2080 tests) under `app/src/test/java/com/loabletech/bladewatch/`, covering auth (`AuthMiddlewareTest`, `AuthManagerTest`), the Settings PIN lock (`SettingsLockTest`, `SettingsLockHandlersTest`, BladeWatch-hr6r), secrets (`SecretConfigStoreTest`, `SecretRedactorTest`), the Connect wire contract, server handlers, vehicle formatting/i18n, and the Phase 4 structural guards (`ServiceHostManifestTest`, `NoSelfLaunchIntentTest`). Run with `./gradlew test`; coverage gate is `./gradlew koverVerify`.

```bash
# NOTE: `:app:test` is an aggregate lifecycle task and does NOT accept --tests
# ("Unknown command-line option '--tests'"). Target the variant task:
./gradlew :app:testDebugUnitTest --tests "com.loabletech.bladewatch.auth.AuthManagerTest"
```

**In-car UI (Dart)** — 110 test files under `flutter_ui/test/`, 1628 tests. **Android head unit only — see "Platform Scope" above; never test this app for iOS or any other platform.** There are deliberately **no golden tests** — visual parity is verified on the head unit. Note that `flutter test` uses a fixed-width placeholder font, so any text-fit or overflow assertion in a widget test is meaningless; measure on the device.

```bash
cd flutter_ui && flutter analyze && flutter test
cd flutter_ui && flutter test --coverage --coverage-package '^(bladewatch_ui|bladewatch_theme)$' && cd .. && tools/check_flutter_coverage.sh
```

**Shared RPC package (Dart)** — `packages/bladewatch_rpc/` is the Connect client, the generated
messages and `FakeRpcClient`, moved out of `flutter_ui/lib` in BladeWatch-rdtj.10 so the
companion shares one copy: 22 test files, 190 tests, gated at **100%**. Its tests left
`flutter_ui/test` with it, so `cd flutter_ui && flutter test` no longer runs them:

```bash
cd packages/bladewatch_rpc && flutter analyze && flutter test
```

**Companion (Dart)** — see "Platform Scope"; 32 test files, 377 tests, gated at 98% (measured 98.36% at 1.4.1.4). `integration_test/relay_key_test.dart` checks the relay-key derivation on the REAL worklet: `flutter test integration_test/relay_key_test.dart -d macos` (or an arm64 Android target).

**Relay (Node.js)** — `cd relay && npm ci && npm test`: 8 tests on a local hyperdht testnet, including the key-derivation test vector that flutter_pear's pear-end must reproduce.

**In-car UI (Kotlin)** — the Flutter APK's privileged layer (IPC client, JWT
minting, daemon control, secret/public config, the Live View texture plugin) has
its own test suite under `flutter_ui/android/app/src/test/kotlin/`, gated by
Kover at a **100%** bound with documented per-class exclusions.

`flutter_ui/android` is a **separate Gradle build** with its own wrapper. The
repo-root `./gradlew koverVerify` verifies the SERVICE HOST only and will pass
while this gate is failing, so it has to be run on its own:

```bash
cd flutter_ui/android && ./gradlew koverVerify
```

This was not previously written down, and the gate had silently dropped to 96.2%
— `PublicConfigChannel.getCameraProbe()` shipped for the Diagnostics camera tile
with no test. Run it whenever you touch `flutter_ui/android/app/src/main/kotlin/`.

All five coverage gates — service host Kover, `flutter_ui/android` Kover, and the Dart gates for
`flutter_ui`, `bladewatch_rpc` and `companion` — **ratchet upward and may never be lowered**.
The three Dart gates live in the in-car UI's Gradle build:
`cd flutter_ui/android && ./gradlew checkFlutterCoverage checkRpcCoverage checkCompanionCoverage`.
Bounds, measurements and history: "Coverage gates" in `docs/build-and-operations.md`.

**Gradle up-to-date blindness:** a test that reads a file which is not on the classpath (a manifest, a source tree scanned as data) will not re-run when that file changes, so it can pass against a mutation. Declare such files as explicit test `inputs` — `app/build.gradle.kts` does this for `AndroidManifest.xml` and `src/main/java`. A guard that cannot fail is worse than no guard.

**Moving code can drop it out of a scan.** The structural guards that read source trees as data
(`NoRemovedTunnelReferencesTest`, `NoSelfMatchingProcessCommandsTest`) list their directories
explicitly. Moving `flutter_ui/lib/rpc` into `packages/bladewatch_rpc` silently took it out of
both until the new path was added to each guard AND to the Gradle `inputs` list. When code moves
to a new tree, add the tree to both.

## Shell Command Safety

Always use non-interactive flags for file operations — some shells alias `cp`/`mv`/`rm` to interactive mode which will hang:

```bash
cp -f source dest      # not: cp source dest
mv -f source dest      # not: mv source dest
rm -f file             # not: rm file
rm -rf directory       # not: rm -r directory
```

## Issue Tracking

Use `bd` (beads) for all task tracking. See `AGENTS.md` for the full workflow. Never use markdown TODOs or other tracking systems.

When creating a `bd` task, write the `--description` for a **low-context implementing agent that has none of your current context**. Put everything needed into the description: problem/context, exact file paths + class/function names + line numbers, step-by-step instructions, constraints (what NOT to change), and **always** a verifiable **acceptance criteria** checklist. **Always end the description with a warning to not make mistakes** — i.e. "Do not make mistakes. Read the referenced files fully before editing. Verify the build compiles and all acceptance criteria pass before closing. If anything is ambiguous, stop and ask rather than guessing." See the "Writing Task Descriptions (CRITICAL)" section in `AGENTS.md` for the required template.

## Documentation Maintenance

When changing route handlers, daemon ports, config paths, startup timing, tunnel behavior, BYD vehicle behavior, or storage paths, update the relevant file in `docs/`:
- Runtime/lifecycle changes → `architecture.md`, `daemons-and-processes.md`
- HTTP route changes → `http-api-reference.md`
- Tunnel/proxy/network changes → `networking-and-tunnels.md`
- BYD local SDK / vehicle-control changes → `byd-integrations.md`
- Storage/config/media changes → `data-flow-and-storage.md`
- Auth / IPC token / secret store / cross-process file permission changes → `ipc-auth-and-secrets.md`
- User-facing changes → `features.md`
- UI/UX, design-language, theme, or color/typography/shape/motion token changes → `ui-ux-design-language.md`
- Surveillance/sentry detection pipeline changes (motion pipeline thresholds, shadow/oscillation filtering, YOLO gating, texture tracker, deterrent suppression) → `detection-invariants.md` — read it *before* changing a threshold, not just after

`docs/webview-migration.md` is **retired** — it describes a superseded
architecture (WebView → native fragments, both since replaced by Flutter). Do not
update it; read it only for its WebView-quirk notes.

## Security Notes

- `/data/local/tmp/bladewatch_secrets.json` contains device tokens and remote-access secrets. Never log or copy these values. It is mode `600` (shell-only); the app fetches values it needs over token-gated IPC, not by reading this file.
- `/data/local/tmp/bladewatch_ipc_token` MUST stay world-readable (`644`). It is the bootstrap token the app uses to authenticate IPC to the daemon; if it reverts to `600`, every app→daemon secret fetch fails and the UI shows "Camera unavailable". See `docs/ipc-auth-and-secrets.md`.
- LAN HTTP (`http://<car-ip>:8080`) is disabled by default and must remain opt-in. The server binds to `127.0.0.1` by default.
- Remote access (the Pear pump into 8444, LAN TLS on 8443) runs on `REMOTE` listener trust: every request needs a JWT, and the loopback bypass must never reach it.
- **BYD vehicle control APIs affect the physical car — test conservatively.** This applies to the local SDK commands that still exist (climate, windows, seats, trunk, lights, ADAS, charge cap), which actuate real hardware. The cloud control path is gone (see Architecture above), so the risk now lives entirely in `VehicleCommandRouter`'s SDK path — not a reason to relax the rule.
- VLESS proxy credentials use encrypted `Safe.s("...")` values — use `generate_safe_enc.py` to encrypt before committing.

<!-- rtk-instructions v2 -->
## RTK (token-optimized command proxy)

A hook rewrites shell commands through `rtk`, which compacts noisy output. It is a
pass-through when it has no filter for a command, so it is always safe.

Only a few of its filters are relevant here — this project is Android/Gradle/Flutter,
not cargo/jest/pnpm/docker, so most of RTK's catalogue never applies:

| Command | Why it matters here |
|---|---|
| `rtk git status` / `log` / `diff` | Compacts large diffs — this repo has some very large ones |
| `rtk grep` / `find` / `ls` | Grouped, compact search output |
| `rtk gh pr` / `run list` | Compact GitHub CLI output |
| `rtk gain` | Token savings so far |

**`rtk proxy <cmd>` runs a command completely unfiltered.** Reach for it when you need
*exact* output rather than a summary — notably `rtk proxy git diff`, since the
compacted diff drops the `+`/`-` line prefixes that patch-parsing depends on.

Run `rtk --version` to confirm you have the right binary: an unrelated tool
(reachingforthejack/rtk) shares the name, and `rtk gain` failing is the giveaway.
<!-- /rtk-instructions -->

## Issue tracking and session completion

The full beads workflow lives in **[AGENTS.md](AGENTS.md)** — it is not repeated here,
because two copies drift. Run `bd prime` for the command reference.

> **This project overrides the generic beads "Session Completion" protocol.** That
> protocol ends with "PUSH TO REMOTE — this is MANDATORY ... YOU must push". It does
> not apply here: see **Git Workflow** above. Do not run `git add`, `git commit` or
> `git push`. Finish by leaving the work tree clean-but-uncommitted and handing the
> developer a summary. Everything else in that protocol (file issues for remaining
> work, run the quality gates, update issue status, hand off context) does apply.
>
> If a regenerated beads block reintroduces the mandatory-push wording, this
> paragraph wins.
