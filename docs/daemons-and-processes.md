# Daemons and Processes

BladeWatch is built around long-running processes that survive normal Android UI lifecycle changes. Android components start and supervise shell-launched daemons, while local TCP and HTTP servers provide control and data access.

## Android Components

### Application

`BladeWatchApplication` initializes:

- Locale.
- Theme.
- Logging.
- Preferences.
- Foreground keepalive service startup.

### Activities

- `MainActivity`: the **startup bootstrap**, not UI. Since Phase 4 it extends
  `Activity`, never calls `setContentView`, and calls `moveTaskToBack(true)`
  immediately. It has **no launcher `intent-filter`** — `net.bladewatch.incarapp`
  is the only launcher icon — but stays `exported="true"` so
  `am start -n net.bladewatch.app/.ui.MainActivity` remains the ADB recovery path.
  It is started in normal operation by the Flutter APK's `wakeServiceHost()` on
  first resume. `ServiceHostManifestTest` pins both manifest properties.
- `LocationStarterActivity`: internal activity.

### Receivers

- `BootReceiver`: handles boot, screen/user actions, power events, network changes, BYD ACC events, and package replacement.
- `ProcessRevivalReceiver`: internal explicit receiver used to revive processes.
- `LocationBootReceiver`: starts location-related behavior at boot.

### Foreground and Accessibility Services

- `DaemonKeepaliveService`: sticky foreground service, wake lock holder, daemon kickoff, process revival scheduling, status overlay coordination.
- `LocationSidecarService`: foreground location service that sends GPS to daemon IPC.
- `StatusOverlayService`: overlay status display.
- `KeepAliveAccessibilityService`: accessibility-backed keepalive. On DiLink 3.0 it binds only once the service host is already running, so it protects a running process but never starts one (see "After a reboot" below).

## ssc_skip also blocks SERVICE starts, not just broadcasts

BYD's `ssc_skip` is known here for suppressing broadcasts to the app package (BladeWatch-5rew,
and why the Flutter APK's `wakeServiceHost()` uses an explicit component start rather than a
broadcast). It applies the same rule to **service starts**: a shell-UID (2000) `am
start-foreground-service` targeting the app UID is ignored outright when that UID is not already
running. Measured on the head unit 2026-09-19:

```text
ActivityManager: ssc_skip startServiceLocked 2000 want to start 10073, package net.bladewatch.app
ActivityManager: UID 10073 is not running
ActivityManager: packageName 10073  NOT RUNNING
ActivityManager: ssc_skip startServiceLocked 2000 want to start 10073 package net.bladewatch.app ignored !!!
```

**ActivityManager reports this as `Error: Not found; no service started.` with exit 255**, which
reads like a missing component and is why it went undiagnosed — the component resolves fine, and
`dumpsys activity services` shows a `ServiceRecord` for it with `app=null`. The real reason is
only in logcat.

The fix is the same explicit-component start used for the broadcast case: bring the host up with
`am start -n net.bladewatch.app/.ui.MainActivity` (a bootstrap that calls `moveTaskToBack(true)`
immediately, so nothing appears on screen), then issue the service start, which then exits 0.
`SentryDaemon.restartLocationService` does this automatically, gated on
`needsServiceHostWake(...)` so a live host is not restarted.

This only affects callers running as the shell UID. `ServiceLauncher` runs inside the app
process, so the UID is by definition already up and the rule does not bite.

## After a reboot: allow BladeWatch in BYD Auto-Start (BladeWatch-8net)

**Out of the box, nothing starts BladeWatch after the head unit reboots**: no dashcam, no sentry
until someone opens the app. The fix is an owner action, not code. On the head unit, open
**BYD Auto-Start** (`com.byd.appstartmanagement`; the in-car Setup Guide's auto-start step opens
it, and it reappears after every new build to say so; from a shell:
`am start -n com.byd.appstartmanagement/.frame.AppStartManagement`) and allow BOTH BladeWatch entries (it lists
one per APK and it *restricts*, so allowing means unchecking both; the rule itself is keyed by
the UID the two share). **Every install or update of
EITHER APK undoes it**: on `PACKAGE_ADDED`, `PACKAGE_REPLACED` and `MY_PACKAGE_REPLACED` BYD writes
`1` ("restricted") for the UID and persists it (`AppOps$UserTableData.putInt(uid, 1)`), and an
uninstall deletes the entry. So redo it after every `adb install`, `install -r` included -- which
is how 8net happened: a reinstall the evening before re-restricted the UID, and the 02:07 boot
started nothing. The persisted table (`content://appops/settings`, `com.byd.providers.appops`)
is not exported (system UID), so shell cannot restore it either.

Measured on the head unit 2026-09-24. Before, a cold boot left all three daemons down
(`ssc_skip reciever ... BOOT_COMPLETED ... ignored !!!`). After allowing it, the next reboot
(no UI touched) started the service host for `BootReceiver` 26 s after boot
(`am_proc_start ... broadcast, {.../BootReceiver}`); `BOOT_COMPLETED` was delivered with no
"ignored"; all three daemons were up at 88 s.

Why, read from the firmware (services.jar / framework.jar, disassembled): `ssc_skip` -- on while
`persist.sys.relatestart` is true, the default -- skips a broadcast, service start or provider
start to a third-party UID unless the package is on BYD's `AutoStartWhite` strategy list or
`isTargetAppEnabledStartedBy3rd(uid)` holds. That reads a per-UID value from the
`bg_datacache` system service (`AppOpsDataCachedService`): exactly `1` means "only while the app
is already running"; no entry or anything else means allowed. So once BladeWatch runs, starts get
through (which is why this hides during development); after a cold boot nothing runs and
everything is skipped. The value is writable only with `android.permission.ACCESS_APPOPSDATA`,
**protection level signature**, held solely by `com.byd.appstartmanagement` -- a binder call from
shell fails with "Neither user 2000 nor current process has android.permission.ACCESS_APPOPSDATA",
and the app UID fails the same way. Hence the owner step. It also means these never worked here:
the `ssc_whitelist` settings `ServiceLauncher` wrote (BYD does not read them),
`setAppOpsData`/`setAppStartupData` from `BydDataCacheWhitelist`, `AccSentryDaemon`,
`SentryDaemon` and `AccModeHelper`, and `content://com.byd.appstartup` (no such provider) --
all deleted in BladeWatch-mgvv. The service host's BYD ACC whitelist call
(`accmodemanager.setPkg2AccWhiteList`) went the same way in BladeWatch-ese8: it needs
`android.permission.DEVICE_ACC`, **protection level signature**, and failed on every launch with
"Neither user 10073 nor current process has android.permission.DEVICE_ACC" (measured on the head
unit; shell does not hold it either). When the daemons once ran as system (UID 1000), where the
call worked, it raised BladeWatch's camera priority above BYD's own dashcam and took its feed.
The last shell-side copies went in BladeWatch-u43d: `AccSentryDaemon`'s direct binder
transactions and `ServiceLauncher`'s `service call accmodemanager` / `setprop
persist.sys.acc.whitelist` lines. They were measured first: the binder calls fail as shell with
the same DEVICE_ACC SecurityException, the property was always empty, and the codes they used were
wrong anyway -- the head unit's `android.os.IAccModeManager` numbers them 1 setPkg2AccWhiteList,
2 rmPkg2AccWhiteList, 3 getAccModeStatus, 4 requestSuspending, 5 acquireAccLock,
6 releaseAccLock, 7 addListener, 8 removeListener, so "code 5" was taking an ACC lock, not
whitelisting. The manifest no longer requests DEVICE_ACC or ACCESS_APPOPSDATA; the installer
stripped both (signature level) on every install. Newer firmware (Android 12+, `byd_datacached`) is a different
service that other BYD apps call from a shell-UID daemon; if DiLink 4+ support is ever added,
measure it there rather than assume either way.

`KeepAliveAccessibilityService` stays in `enabled_accessibility_services`, but the accessibility
manager's own bind at boot does not stick on this firmware. Before the grant it sat in "Binding
services" with every connection record DEAD; after the grant and a reboot it was listed as enabled
only. It does bind while the service host runs (BladeWatch-0z74, measured 2026-09-24).
`ServiceLauncher.enableAccessibilityKeepAlive` writes `accessibility_enabled 1`, the accessibility
manager rebinds on that write, and "AccessibilityService connected" follows within half a second.
After a force-stop, SentryDaemon revived the host 2 s later and the service was bound again 5 s
after that. While it is bound the service host runs at oom adj 50. It restarts nothing, though:
the boot broadcast is what brings the daemons back.

## Boot and Revival Behavior

`BootReceiver` responds to:

- Boot completion.
- Locked boot completion.
- Screen and user-present events.
- Power connected/disconnected.
- BYD ACC events.
- Network and Wi-Fi changes.
- Package replacement.

Normal boot behavior starts the keepalive service and schedules daemon startup. Package replacement is handled specially: the receiver launches `MainActivity` with a post-update flag and does not start daemons directly. This lets update recovery perform a cleaner daemon reset.

`DaemonKeepaliveService`:

- Starts in the foreground.
- Acquires a partial wake lock.
- Registers screen-off handling.
- Schedules process revival.
- Starts daemon launch after boot unless post-update reset is pending.
- Coordinates status overlay startup.

## Daemon Startup Manager

`DaemonStartupManager` is the main orchestrator.

Core daemons:

- `CAMERA_DAEMON`.
- `SENTRY_DAEMON`.
- `ACC_SENTRY_DAEMON`.

Optional daemons:

- `PEAR_PEER`.

Startup timing (measured from app launch / boot):

- Core daemon startup is delayed around `45 seconds` (system stabilization).
- Optional daemon startup is delayed around `60 seconds`.
- Health checks begin around `90 seconds`.
- Health checks repeat every `30 seconds` (`HEALTH_CHECK_INTERVAL_MS`).
- Within the core group, daemons are further staggered: Camera daemon first, Sentry daemon `+5 s`, ACC sentry daemon `+10 s`.

**Staggering is not mutual exclusion.** Each daemon also holds an exclusive `FileLock` on its
own PID-bearing lock file under `/data/local/tmp`, and that is what actually prevents a second
instance:

| Daemon | Lock file | Implementation |
|---|---|---|
| Camera | `camera_daemon.lock` | `DaemonSingletonLock` |
| Sentry | `sentry_daemon.lock` | `DaemonSingletonLock` |
| ACC sentry | `acc_sentry_daemon.lock` | `DaemonSingletonLock` |

All three share one implementation since BladeWatch-8d5u. The lock FILENAMES stay distinct and
must not be renamed — the clean-reinstall block in `CLAUDE.md` removes them by glob
(`camera_daemon.lock` and `*sentry*.lock`), so a rename silently breaks that cleanup and leaves a
`SIGKILL`ed daemon unable to restart. `AllDaemonsShareOneSingletonLockTest` pins both the shared
implementation and the three paths.

`SentryDaemon` had no lock until BladeWatch-f0y3. Its only guard was `isDaemonRunning()`, which
PINGs the control port — a liveness probe, not a lock. It answers true only once an instance has
already bound the port, so two daemons launched inside that window both probe, both find nobody
home, and both start. Observed on the head unit 2026-09-19: PIDs 9244 and 9351 one second apart,
both alive, every periodic task running twice. The port ping is retained as a cheap first check.

A lock naming a dead PID, junk, or our own PID is treated as reclaimable — a daemon killed with
`SIGKILL` (as the clean-reinstall procedure in `CLAUDE.md` does) must be able to start again.
That reclaim logic was learned on this hardware inside `CameraDaemon` and was extracted verbatim;
`AccSentryDaemon`'s old copy had none of it, so a lock naming a dead PID could only be cleared by
hand.

Releasing does **not** delete the lock file, which is a deliberate change from the two older
copies (they deleted at `CameraDaemon:1288` and `AccSentryDaemon:562`). Unlinking a path another
process may already hold a lock on is the classic double-winner race: the rival keeps its lock on
an orphaned inode while the next starter creates a fresh file and locks that, so both believe they
are the singleton. A leftover file is harmless — the next acquire finds no OS lock, takes it and
overwrites the PID. `CameraDaemon` still deletes its READY SENTINEL on release, which is a
different thing: readiness probes read its presence as "this daemon is up".

**One schedule per process (BladeWatch-xr14.3).** Every `MainActivity.onCreate` builds its own `DaemonStartupManager`, and `startOnBoot` builds another. Whichever one starts its schedule last takes the process's single slot (`SingleActive`), which cancels the previous holder's queued +45/+60/+90 s work and its health-check loop. Before this, every launch added a loop that ran until the process died: three launches 5 s apart left three loops in one process on 2026-12-07, which relaunched daemons faster than 30 s and started Pear twice.

The manager tracks daemons intentionally stopped by the user (`userStoppedDaemons`) so health checks do not immediately restart them. The user-stopped set is cleared on each fresh app launch / boot.

The health check is stale-aware for the camera daemon: instead of a plain process-exists check it runs the full launch flow, which verifies **both** process existence (`ps`) and port responsiveness (`nc -z`), so a hung daemon that `ps` shows but won't accept connections is killed and relaunched, while transient ADB blips do not trigger false relaunches.

Two limits keep that from becoming a restart loop (BladeWatch-xr14.1):

- **Startup grace.** Port 19876 opens only at the end of the camera daemon's startup, after surveillance and TFLite init. An unresponsive daemon younger than `CAMERA_STARTUP_GRACE_MS` (180 s, read from `ps -o ETIME`) is still starting and is left alone. Only an older one, or one whose age cannot be read, is killed. On 2026-12-07 the check had no grace: it killed every run before the port opened, about every 30 s for an hour, and on the reboot that ended it permission granting alone took 109 s.
- **Backoff.** Health-check relaunches that never produce a responsive daemon are free for the first three. After that the next one waits 1, 2, 4, then 8 minutes, capped at 15 (`healthRelaunchGapMs`). The count is process-wide and resets as soon as a check finds the daemon responsive. A start the owner asks for is never held back.

`DaemonKeepaliveService` is the boot entrypoint into the manager (`startOnBoot`), but it **skips** daemon startup when a post-update launch is in progress — in that case `MainActivity` is the sole orchestrator (it runs `UpdateLifecycle.hardResetDaemons` first, then `initializeOnAppLaunch`) to avoid racing two 45 s schedules and overlapping camera handles on the AVMCamera HAL.

## Shell Launch Layer

`AdbDaemonLauncher` coordinates:

- `AdbShellExecutor`.
- `DaemonLauncher`.
- `ServiceLauncher`.

It can start:

- Camera daemon.
- Sentry daemon.
- ACC sentry daemon.
- Android sidecar services.

The Pear peer is not among them: `PearLauncher` / `PearController` start it.

It also applies selected power, location, ACC whitelist, and Wi-Fi settings.

## Java Daemon Bootstrap

`DaemonBootstrap` is the `app_process` entrypoint used by Java daemons.

Responsibilities:

- Create an Android application context from low-level framework APIs.
- Use package `com.loabletech.bladewatch`.
- Grant or bypass permissions where possible.
- Wrap context permission checks so daemons can function from shell context.
- Dispatch into daemon entrypoints.

## Camera Daemon

`CameraDaemon` is the central daemon. Its startup sequence:

1. Singleton enforcement: a port-in-use probe (`anyPortInUse()`) plus a `FileLock` on `/data/local/tmp/camera_daemon.lock`. If either indicates a live instance, the new process exits ("Another CameraDaemon instance is already running").
2. Deletes any stale ready sentinel left by a previous crash.
3. Generates the shared IPC token via `IpcTokenManager.generate()` **before** starting servers (idempotent — reuses an existing well-formed token, see `ipc-auth-and-secrets.md`).
4. Starts the three local servers:
   - TCP command server on `127.0.0.1:19876`.
   - HTTP server on `127.0.0.1:8080` by default.
   - Surveillance IPC server on `127.0.0.1:19877`.
5. Initializes ACC monitor, GPU camera and surveillance pipeline, recording/streaming state, unified config, auth state, storage manager, asset extraction, native libraries, BYD data collector, trip analytics, telemetry collector, and notifications.
6. Confirms `TCP_PORT` is actually accepting connections (polls up to 5s), then writes the ready sentinel.

The daemon uses an Android Looper and defensive retry handling around BYD listener paths because some firmware listeners can fail or crash unexpectedly.

**GL watchdog.** `PanoramicCameraGpu` runs a watchdog that `System.exit(0)`s the daemon (the
wrapper restarts it 10 s later) when the GL thread misses its heartbeat for 3 s, or 10 s before
the first frame. Each `start()`/`stop()` bumps a generation number, and only the current start's
watchdog may exit (BladeWatch-honj). Before that, the ACC-off recovery in `CameraDaemon.main`,
which stops the pipeline it has just started whenever the car boots with ACC off, could land
before the camera's GL init post ran. `quitSafely()` still ran that post, which set `running` and
started a watchdog for a GL thread that was already gone. Ten seconds later the orphaned watchdog
killed the healthy daemon the next `start()` had built. That was 7 of the starts measured on
2026-09-24 with ACC off, every post-install start among them. With the fix, 10 consecutive starts
ran clean. The CRITICAL line now carries the GL thread's stack.

**ACC transitions get the 10 s timeout too (BladeWatch-xr14.6).** On 2026-12-07 at 06:56 `glClear`
blocked for 3.7 s as the car powered on, while the head unit's own camera and display apps took the
GPU. The 3 s watchdog exited the daemon, and the health check's restart loop that followed (fixed
in BladeWatch-xr14.1) took the head unit down. The 10 s timeout (`PanoramicCameraGpu.glTimeoutMs`)
now applies within 30 s of an ACC change the daemon applied (`noteAccChange`, called from
`CameraDaemon.onAccStateChanged`), and also while the hardware shows a transition the daemon has not
applied yet. That second case is the one from 2026-12-07: the stall came before the ACC ON reached
the daemon. The watchdog reads the power level (`accTransitionProbe`, decided by
`AccReconciler.transitionUnderway`) only when a heartbeat is past 3 s and would otherwise be
declared hung. In that case it logs one incident line ("GL thread blocked ... during an ACC
transition"), and the CRITICAL line says "(during ACC transition)" if even 10 s is exceeded. A
real hang in steady driving or parking is still caught at 3 s.

### A manual trip across restarts (BladeWatch-gklt)

A restart of `byd_cam_daemon` (the watchdog after a crash or a GL stall, an install, a head-unit
reboot) must not lose a manual trip that is still open. On a clean shutdown
`TripAnalyticsManager.shutdown` flushes the recorder and saves the trip instead of finishing it;
while it runs, the trip is also saved every 60 s, so a crash costs at most a minute of statistics.
`initComponents` then reads `/storage/emulated/0/BladeWatch/data/active_manual_trip.json`, starts
the recorder for the same trip (appending to the same `<startTime>.jsonl.gz`), re-opens the trip
in `TripDetector` without announcing a new start, re-arms the seven-day safety net with the time
left, and restores the reminder and EV/HEV state. A trip already past seven days ends at once.
ACC OFF pauses the recorder and ACC ON resumes it; the trip itself stays open. An automatically
detected trip is still ended at ACC OFF and at shutdown as before.

### SD-card unmounts: vold's SIGINT and the watchdog (BladeWatch-rdtj.65, rdtj.66)

At ACC OFF, BYD broadcasts `ACTION_SHUTDOWN`, and vold unmounts the SD card. Any process still
holding a file on it gets SIGINT; vold waits 5 s, retries the unmount, then escalates to SIGTERM
and SIGKILL. On 2026-09-27 that killed `byd_cam_daemon` while it served a clip to the companion,
and the watchdog script left it dead ("exited with code 130, NOT restarting"): no dashcam, sentry
or remote access.

Two fixes, the second a backstop for the first:

- **The daemon survives the signal.** `sd_signal.cpp` (in libsurveillance; ART here has no
  `sun.misc.Signal`) catches SIGINT and wakes `SdCardSignal`'s thread. It closes every clip being
  served (`OpenMediaFiles`, registered by `HttpResponse`'s video sends) and finishes a recording
  being written to removable storage (`GpuSurveillancePipeline.releaseRemovableStorage`). The daemon
  then holds nothing on the card and keeps running. Measured: a `kill -2` with a stalled stream
  holding a clip left the same PID, with 0 files open on the card.
- **The watchdog restarts on any death** (`DaemonLauncher.WATCHDOG_EXIT_LINES`). Every non-zero
  exit is retried with backoff, and the lock file is removed after a death by signal (never after
  exit 1, which is another live instance). Its 5-try limit counts a crash loop only: a run of 60 s
  or more resets it. Measured: back 4 s after a fatal signal.
- **A quick exit 0 is a failed start too** (BladeWatch-di3g.2). The daemon's GL watchdog and a
  failed encoder re-init end with `System.exit(0)`. The script used to treat every exit 0 as a
  requested restart and start the daemon again every 10 s for ever, each start re-opening the camera
  the car's own reverse view shares. Exit 0 is now a clean restart (10 s, counter reset) only after
  a run of 60 s or more; under that it counts toward the 5-try limit, waiting 10 s more each time.
  After the script gives up, the service host's health check relaunches with its own backoff
  (`HEALTH_RELAUNCH_MAX_GAP_MS`, 15 min).
- **The ACC sentry watchdog backs off but never gives up** (BladeWatch-di3g.3,
  `DaemonLauncher.ACC_SENTRY_RESPAWN_LINES`). Its script respawned `acc_sentry_daemon` after a
  fixed 2 s, so a daemon that could not start cost a VM start every few seconds for ever. The pause
  now doubles (2, 4, 8 ... capped at 300 s) while the daemon keeps dying within 60 s of starting,
  and is back to 2 s after any run of 60 s or more. It has no retry limit: without this daemon
  nothing notices ACC ON/OFF.

### SIGTERM closes the camera before the daemon exits (BladeWatch-xr14.5)

ART runs no shutdown hook when a signal ends the process, so a plain `kill` used to be as abrupt as
`kill -9`: `byd_cam_daemon` died with the shared BYD panoramic camera open, or half-way through
opening it. The launcher did exactly that on every relaunch, about 100 times during the restart
loop of 2026-12-07, the morning the car's reverse view was reported not working. Whether those
kills caused it is an **unverified premise** (the logs are gone); the change below is made on it.

- **The daemon catches SIGTERM** through the same native handler as SIGINT (`sd_signal.cpp`,
  `SdCardSignal.start(terminate = ...)`). It logs `SIGTERM: closing the camera and exiting`, runs
  the shutdown hook the GL watchdog's exit already uses (GPU pipeline, camera and encoder released,
  lock removed; its three `Shutdown hook:` lines are in `cam_daemon.log`), and then kills itself.
  A second thread does the same after `SIGTERM_EXIT_DEADLINE_MS` (2.5 s), so a hook that hangs
  cannot leave a daemon that neither works nor dies. The watchdog script sees exit code 137 and
  treats it like any death by signal. It is a self-kill, not `System.exit` or `Runtime.halt`,
  because on ART both run libc `exit()`, whose teardown aborts with "pthread_mutex_lock called on
  a destroyed mutex" while other threads still run (measured on the car 2026-12-08: camera
  pipeline released within 0.2 s of the signal, cleanup complete within 1.4 s).
- **The launcher asks before it kills** (`DaemonKillCommands.termWaitKill`): SIGTERM, up to
  `TERM_WAIT_SECONDS` (3 s) for the process to go, then the usual `kill -9`. Used by
  `DaemonLauncher.killStaleCameraDaemon` and by the cleanup at the start of a camera daemon launch.
  The owner-facing stop paths (`killDaemon`) still use `kill -9` directly.
- **Not covered:** the handler is installed after `initSurveillance`, because it lives in the
  library the pipeline loads. A SIGTERM earlier in startup still ends the process at once.
- vold's escalation after an SD-card unmount (SIGINT, then SIGTERM, then SIGKILL) now gets a
  2.5 s orderly exit at its SIGTERM instead of an instant death.

### ACC state: delivery and reconciliation (BladeWatch-4eop)

ACC reaches CameraDaemon as a `SET_CONFIG {accOff}` message from AccSentryDaemon on the
surveillance IPC (19877), which calls `CameraDaemon.onAccStateChanged`. On 2026-11-30 the ACC ON
after a charging stop never arrived: CameraDaemon believed the car was off for 90 minutes of
driving, and a manual trip's recorder stayed paused (its route ended where the car had parked).
The daemon logs from that window were lost, so the root cause is not known. Three things now make
a lost transition self-correcting:

- **Retry.** `AccSentryDaemon.notifyAccState` retries up to 5 times, 2 s apart, on one serial thread
  (`LatestWinsRetry`); a newer state stops an older one still retrying, so a late OFF can never
  land after the ON that followed it.
- **ON is always sent.** `exitSentryMode` notifies ACC ON even when its own `inSentryMode` says it
  was not in sentry mode (a restarted AccSentryDaemon is out of step with CameraDaemon).
- **Reconciliation.** Every 30 s CameraDaemon reads the BYD power level
  (`AccMonitor.readPowerLevel`, side-effect free, null on failure) and `AccReconciler` applies the
  hardware state through `onAccStateChanged` after **two consecutive** definite disagreements
  (level 0 = OFF, level 2 or more = ON). The ACC level (1) and failed reads count as unknown and
  reset the count: a wrong OFF while driving would arm surveillance. Log line: `ACC reconcile:`.
- **The screen loop asks the hardware too** (BladeWatch-di3g.1). In sentry mode AccSentryDaemon's
  keep-alive forces the backlight off every 10 s, and only the bodywork listener's one callback
  ended that. Each cycle now reads the power level first: at level 2 or more the backlight is left
  alone (`SentryPowerRules.mayForceBacklightOff`; a failed read keeps the old behaviour), and after
  two such cycles in a row the daemon leaves sentry mode itself (`AccReconciler`, log line
  `ACC reconcile (sentry):`). A missed ACC ON can therefore darken the screen for at most one cycle
  that was already under way, never for a drive.

### Sentry and the 12 V battery: recharge, then stand down (BladeWatch-di3g.5)

While the car is off, `acc_sentry_daemon` keeps the head unit awake (wake lock, peripheral power
hold, 10 s keep-alive) and watches the 12 V battery. At 12.1 V or less it pulses the MCU every 45 s
so the DC-DC converter recharges it, until 12.8 V. A low battery used to stop surveillance only:
everything that keeps the head unit awake stayed on, and the recharge loop had no end.

It now **stands down** for the rest of that sentry session when
`SentryPowerRules.shouldStandDown` says so:

| Trigger | Value |
|---|---|
| 12 V reading below `STAND_DOWN_VOLTS` | 11.5 V |
| Recharge loop running for `MAX_CHARGE_CYCLE_MS` without reaching 12.8 V | 30 min |
| BYD's own "LOW" battery level reported a second time (the first still tries one wake) | n/a |

A reading outside 9.0-16.0 V decides nothing. Both values are calibration constants confirmed by
the owner on 2026-12-08, not measured on the car.

Standing down (`standDownForBattery`, log line `SENTRY STAND-DOWN:`) disables surveillance, stops
the recharge loop and the keep-alive, releases the peripheral power hold and the wake lock, and
leaves the screen alone, so BYD's own power management can shut the head unit down. Sentry mode
itself stays entered and the bodywork listener stays registered: the next ACC ON runs
`exitSentryMode()` as usual, and the next ACC OFF starts a fresh session, awake again.

### System settings BladeWatch changes (BladeWatch-di3g.7)

BladeWatch changes head-unit-wide Android settings through the shell. It does not put them back
by itself: not when sentry is switched off, not in the post-install sweep, not on uninstall. The
owner can put them back from the in-car app before uninstalling (see "Restoring them" below).
They apply to BYD's own software too. This table is from code reading on 2026-12-08. The values on a stock head unit, and
whether BYD's firmware overrides any of them, have **not been measured**; the stock column stays
"not measured" until someone reads them on a car (commands below).

| Setting / command | Value written | Where | When | Why | Survives a reboot | Stock value |
|---|---|---|---|---|---|---|
| `settings put global stay_on_while_plugged_in` | `7` (stay awake on any power source) | `ServiceLauncher.applyPowerSettings`; `SentryDaemon.setupLocationPermissions` | every service host launch (`AdbDaemonLauncher.startLocationSidecarService`); every `sentry_daemon` location-monitor start | keep the head unit awake for sentry | yes | not measured |
| `settings put global wifi_sleep_policy` | `2` (Wi-Fi never sleeps) | same two places | same | keep remote access reachable | yes | not measured |
| `dumpsys deviceidle disable` | Doze off | `ServiceLauncher.applyPowerSettings` | every service host launch | keep daemons running while parked | no, until the next reboot (then re-applied at launch) | Doze on (Android default) |
| `dumpsys deviceidle whitelist +net.bladewatch.app` | battery-optimisation exemption | `ServiceLauncher.grantLocationPermissions`, `ServiceLauncher.injectAccWhitelist`; `SentryDaemon.setupLocationPermissions` | same as the first row | the service host is not dozed | yes | not listed |
| `appops set net.bladewatch.app RUN_IN_BACKGROUND / RUN_ANY_IN_BACKGROUND / WAKE_LOCK allow` | allow | same three places (`WAKE_LOCK` only in `injectAccWhitelist`) | same | background running | yes; removed with the app on uninstall | default |
| `settings put secure enabled_accessibility_services` | BladeWatch's `KeepAliveAccessibilityService` appended to the existing list | `ServiceLauncher.enableAccessibilityKeepAlive` | `DaemonStartupManager` startup | BYD's process killer leaves an active accessibility service alone | yes; the entry stays in the list after uninstall | not measured |
| `settings put secure accessibility_enabled` | `1` | same | same | same | yes | not measured |
| `svc wifi enable` | Wi-Fi switched on | `AccSentryDaemon.ensureWifiEnabled` | every 10 s while sentry mode is entered (stops on stand-down, BladeWatch-di3g.5) | keep remote access reachable while parked | Wi-Fi stays on | owner's choice |
| `appops set net.bladewatch.app MANAGE_EXTERNAL_STORAGE allow` | allow | `StorageSetup` | storage setup | write to shared storage | yes; removed with the app | default |

**Written in the code but never run.** `ServiceLauncher.ensureWifiEnabled` holds
`wifi_scan_throttle_enabled 0`, `wifi_on 1`, `byd_wifi_always_on 1`, `byd_wifi_keep_alive 1` and
`dumpsys deviceidle whitelist +com.android.wifi`. Its only caller is
`AdbDaemonLauncher.ensureWifiEnabled`, which nothing calls, so a car that shows these values got
them from somewhere else (an older BladeWatch build, or BYD).

To read the current values on a car (read-only):

```bash
adb -s $CAR_IP:5555 shell 'for k in stay_on_while_plugged_in wifi_sleep_policy wifi_scan_throttle_enabled wifi_on byd_wifi_always_on; do printf "%s=%s\n" $k "$(settings get global $k)"; done
  settings get system byd_wifi_keep_alive
  settings get secure enabled_accessibility_services
  dumpsys deviceidle | head -20'
```

**Restoring them (BladeWatch-di3g.8).** Owner decision of 2026-12-08: restore only when the owner
asks for it, never during normal use and never when sentry is switched off. `DaemonHardReset` is
not the place either: it runs by itself after every install and the daemons start again right
after it.

- **Capture, once.** Before the first write, `HeadUnitSettings.captureCommand()` records the
  current `stay_on_while_plugged_in`, `wifi_sleep_policy` and `accessibility_enabled` in
  `/data/local/tmp/bladewatch_stock_settings` (`key=value` lines, mode 644, no secret). It runs at
  the head of `ServiceLauncher.applyPowerSettings`, `enableAccessibilityKeepAlive` and
  `ensureWifiEnabled`, and in `SentryDaemon.setupLocationPermissions`, and does nothing when the
  file exists. A value equal to the one BladeWatch writes is recorded as `unknown`: on a car that
  already ran BladeWatch the original cannot be told apart, and it is never guessed.
- **Restore.** In-car app, Settings, Privacy, "Restore head unit settings" sends the category
  `headUnitSettings` to `SystemService/ResetPerformance` (`PerformanceApiHandler.resetCategories`,
  camera daemon, shell user). It puts back each key whose original is known (a number, or
  `settings delete` when the key was not set), removes only BladeWatch's entry from
  `enabled_accessibility_services`, re-enables Doze and drops BladeWatch's Doze exemption. Keys
  with an unknown original are left as they are and named in the answer. Commands run as argument
  lists, never through a shell, and only numeric values are written.
- **It lasts until the next start.** BladeWatch applies its settings again whenever the service
  host starts, so the button is for "before uninstalling". It is its own button and not one of
  the Reset categories, so "select all" there cannot switch off what keeps sentry running.
- **Never touched:** `wifi_on`, `svc wifi`, the Wi-Fi keys listed above and the `com.android.wifi`
  exemption. The head unit is reached over Wi-Fi ADB, and BladeWatch starts its own daemons
  through it.

### Ready sentinel and readiness probe

The daemon signals "startup complete" by writing its PID to a sentinel file:

```text
/data/local/tmp/camera_daemon.ready
```

It is written world-readable (`644`, via `setReadable(true, false)`) so the app UID can stat it. A stale sentinel left by a `kill -9`'d daemon is the reason readiness is **not** decided by the sentinel alone.

`DaemonReadinessChecker` (app-side, [DaemonReadinessChecker.kt](../app/src/main/java/com/loabletech/bladewatch/client/DaemonReadinessChecker.kt)) decides readiness with two checks:

- The sentinel exists and is non-empty, AND
- a short-lived TCP connect to `127.0.0.1:19876` (the command port) succeeds (`PROBE_TIMEOUT_MS = 1000`).

The TCP connect is the authoritative liveness signal — it is UID-independent and survives the head unit's `hidepid=2,gid=3009` `/proc` mount (the app UID cannot see the shell-owned daemon's `/proc` entry, so a `/proc/<pid>` check would always fail). A connect also catches the stale-sentinel case (a dead daemon refuses the connect).

`waitUntilReady(timeoutMs)` polls every 500 ms and logs progress every 5 s. It is used by `CameraDaemonClient.connect()` (60 s for cold-boot callers, 2 s for mid-session reconnects) and by `SecretConfigBridge` (30 s) before any IPC read/write.

### Recording mode manager

`RecordingModeManager` ([RecordingModeManager.kt](../app/src/main/java/com/loabletech/bladewatch/recording/RecordingModeManager.kt)) coordinates four mutually-exclusive modes (`NONE`, `CONTINUOUS`, `DRIVE_MODE`, `PROXIMITY_GUARD`) driven by ACC state and gear.

`ChargingDetector`'s fused charging state (`BladeWatch-nmao.1`) is an additional input: `CONTINUOUS` and `DRIVE_MODE` are suppressed while the fused detector reports charging, so a spurious non-P gear read at a wallbox cannot start a drive recording. `PROXIMITY_GUARD` is deliberately excluded — a car at a public charger is exactly when radar triggers matter most. The decision is a pure static, `RecordingModeManager.isSuppressedByCharging(Mode, boolean)`, consulted once at the top of `activateMode` so every activation path (constructor auto-activate, `setMode`, ACC-on, gear-change, and hardware resync) is gated the same way without duplicating the check. `RecordingModeManager` seeds the flag from `ChargingDetector.getInstance().isCharging()` at construction (a daemon that boots already plugged in starts suppressed) and subscribes/unsubscribes a `FusedStateListener` in its constructor/`shutdown()`; on the charging-started edge it deactivates the running mode immediately, and on charging-ended it retries activation through the same warmup path the constructor and resync use, so a still-open pipeline resumes recording with no teardown.

## TCP Command Server

`TcpCommandServer` listens on:

```text
127.0.0.1:19876
```

It accepts JSON commands for local control. Known command areas include:

- Start and stop recording.
- Status and ping.
- Output path.
- Shutdown.
- Start and stop streaming.
- Quality and bitrate.
- Recording mode.
- Storage.
- Auth invalidation.
- Secret get, put, delete, and section operations.
- Public (non-secret) config read/write, allow-listed to the `statusOverlay` and
  `developerOptions` sections (`config_get_section`, `config_put`).
- Daemon process liveness (`daemonStatus`) and the Pear peer's status (`pearStatus`, see "Pear Peer Process" below).
- Enable/disable an optional daemon (`daemon_set_enabled`), allow-listed to
  `PEAR_PEER`.

The last four exist because the Flutter UI ships as a separate APK with no ADB; each is
deliberately narrow rather than a general-purpose escape hatch. See
`ipc-auth-and-secrets.md` for the allow-lists and why the other daemons are excluded.

Liveness (`daemonStatus`, and `pearStatus`'s `running`) is an **argv[0]** match read
from procfs, not a `pgrep -f` over whole command lines — `-f` matched any process that
merely mentioned a daemon name.

Every connection is gated twice before any command runs: the connecting socket's owning UID must be trusted (`PeerCredentials.isTrusted`), and the first message must carry a valid IPC token (`IpcTokenManager.isValid`). See `ipc-auth-and-secrets.md`.

`CameraDaemonClient` is the app-side client for this interface. Before connecting it calls `DaemonReadinessChecker.waitUntilReady(...)` so it does not poll a not-yet-listening port, retries `connect()` up to 3× on `IOException` (connection refused / slow accept), and sends `IpcTokenManager.refreshToken()` (a fresh on-disk read, not the cache) as the first message so it never presents a token cached before the daemon's last (re)write.

## Surveillance IPC Server

`SurveillanceIpcServer` listens on:

```text
127.0.0.1:19877
```

It accepts local JSON commands used by the app, location sidecar, update flows, and surveillance controllers. Known command areas include:

- Start, stop, and status.
- Enable and disable surveillance.
- GPS update.
- Update install actions.

Like the TCP command server, each request is gated by both the caller-UID check (`PeerCredentials.isTrusted`) and a valid IPC token (`IpcTokenManager.isValid`).

The server uses a fixed thread pool (8 threads) for concurrent local requests.

## HTTP Server

`HttpServer` listens on:

```text
127.0.0.1:8080   the in-car UI and local apps     (listener trust LOCAL_APPS)
127.0.0.1:8444   TLS, the Pear pump's way in      (REMOTE)
0.0.0.0:8443     TLS, only while LAN access is on (REMOTE)
```

Plain HTTP never binds anything but loopback; LAN access is the TLS listener's job.

Responsibilities:

- Serve static local and shared assets.
- Serve recording videos and thumbnails.
- Enforce auth middleware.
- Handle REST APIs.
- Handle WebSocket upgrades for streaming.
- Expose auth endpoints.
- Extract web and support assets from the APK.

## Location Sidecar Service

`LocationSidecarService` is an Android foreground service. It:

- Reads Android location updates.
- Caches GPS state in app files as `gps_cache.json`.
- Sends GPS JSON to `127.0.0.1:19877`.
- Uses the `UPDATE_GPS` surveillance IPC command.
- Sends updates roughly every two seconds while active.

## Tor Tunnel Process (removed)

The Tor onion service was the remote-access tunnel until v1.4.0.0, which removed it along with
the `TOR_TUNNEL` daemon type, the `tunnelStatus` IPC command, the REMOTE loopback listener on
8081 and the build-time `libtor.so` download (BladeWatch-rdtj.12). Nothing on the car kills or
cleans up after it any more: a car upgraded from v1.3.x that still has a running `bladewatch_tor`
must have it stopped by hand, with `killall`, never `pkill -f` (toybox `pkill -f` matches the
pattern as a literal substring of every cmdline, including the ADB shell running the command, and
kills it mid-procedure). Its `/data/local/tmp/tor` directory holds the old onion key and can be
deleted.

## Pear Peer Process

`PearDaemon` is the Pear peer, BladeWatch's remote-access transport since v1.4.0.0, when it
replaced the Tor onion service (epic BladeWatch-rdtj). It is an `app_process` daemon like `sentry_daemon`, launched by
`PearLauncher` as shell UID with `--nice-name=pear_daemon`, and it hosts a bare-kit worklet
running pear-end — the stock flutter_pear worklet bundle, shipped as
`assets/pear/pear-end.bundle`. On boot it joins this car's Hyperswarm topic so a paired
companion can find the car from anywhere.

It also carries the companion's traffic. `PearStreamPump`, inside this process, turns each
stream a companion opens over its Pear connection (`PearMux` framing) into a TCP connection
to byd_cam_daemon's Pear TLS listener, 127.0.0.1:8444, and copies bytes both ways —
a real cross-process hop, so it retries while byd_cam_daemon is (re)starting and closes
pumped streams cleanly when it goes away. When a companion's Pear connection drops, its streams
stay open for 60 s so the companion can resume them on its next connection (BladeWatch-bbvx).
Protocol and limits: `docs/networking-and-tunnels.md` "Stream multiplexing".

It is **opt-in**: `DaemonType.PEAR_PEER` is the one optional daemon, off by default, and
starts on the optional tier (+60 s) only once enabled — pairing a companion is what enables
it. Enabled state lives in the `daemons` config section, so it can be toggled from the Flutter
UI over `daemon_set_enabled`. Crash recovery: a worklet that dies makes the process exit, and
the 30 s health check relaunches it.

**Status for the in-car UI (BladeWatch-rdtj.17).** Running and reachable are different
questions: a live peer on a head unit with no network cannot be found. pear_daemon keeps
`/data/local/tmp/pear_status.json` (mode 600; `PearStatus`) -- whether the topic is joined,
whether HyperDHT is online (pear-end's `dht.status`, polled every 30 s; flutter_pear 0.4.4+,
unknown on older bundles), how many paired devices are connected, and when one last connected.
Counts and times only, never the topic or a peer key. byd_cam_daemon's `pearStatus` IPC command
serves it with liveness and the owner's switch: `reachable` is true only when the process runs,
the file is under 90 s old, the topic is joined and the DHT is online; null when the bundle
cannot tell. Settings -> Services shows it under "Remote access (Pear)", and the dashboard's
Remote access tile reports it while Pear is switched on.

**Why a companion dropped (BladeWatch-rdtj.34).** From a pear-end that sends close stats
(flutter_pear 0.4.7+), `pear_status.json`'s `recentCloses` keeps the last 20, with their times,
unconditionally -- this is what a diagnostics screen should read, and it needs no debug flag.
`error` is null for a clean close, else a code such as `ETIMEDOUT`; a high `rtoCount` points at
UDX timeouts under load, a quiet connection closing on a timeout at a NAT mapping expiring. Only
those fields are copied: no topic, key or address.

PearDaemon.kt *also* logs the same line under the `PearDaemon` tag (`companion disconnected
(peers=N): error=... ageMs=... bytesIn=... bytesOut=... rtt=... rtoCount=... retransmits=...
ipv6=...`) -- but, like every daemon's own text logging in this project, only when its
`DaemonLogConfig.kt` flag (`PEAR_DAEMON`) is set `true`; it is `false` by default so R8 can strip
debug logging from release builds (see `DaemonLogConfig.kt`'s own class doc, "Compile-time
logging configuration for release builds"). Do not expect this line to appear on a normal debug
or release build without flipping that flag first -- verified 2026-09-29: a real 15-minute drop
test produced 6 real closes, all captured correctly in `recentCloses`, none in the text log,
exactly as this flag predicts.

Runtime paths:

```text
/data/local/tmp/pear               pear-end's storage (0700) — NEVER delete, see below
/data/local/tmp/pear/swarm-identity.seed   the car's Pear identity (0600, secret) — see below
/data/local/tmp/pear_daemon.log    stderr/stdout of the process (errors only, see DaemonLogConfig)
/data/local/tmp/pear_daemon.lock   singleton lock; safe to remove when the daemon is stopped
```

**The car keeps one Pear identity across restarts (BladeWatch-rdtj.24).** `PearDaemon` starts
pear-end with `--persistent-identity`, so pear-end derives its Hyperswarm key pair from
`swarm-identity.seed`, written once (0600, via a temp file and rename). Without it every
`pear_daemon` start drew a random key: a companion's swarm went on redialing the dead key and
never reached the car again, and each restart left a dead announcer on the DHT for 20 minutes
that every companion cold start dialed and timed out on (measured: 5 announcers after 5
restarts, 4 dead, ~9 s per failed dial). With it, a car-side restart mid-download was back on
Pear in 3.2 s and the download resumed byte-exact. The seed is a secret: whoever holds it is the
car's Pear peer. It cannot read companion traffic (the companions' TLS is pinned end to end),
but it can stand in the car's place on the DHT.

**The owner's relay, when set (BladeWatch-a7mu).** Before it joins the topic, and again on every
30 s sweep, `PearDaemon` reads `pear_relay` from the secret store (`PearRelay.desiredKey`) and, if
the setting changed, sends pear-end `relay.set` with the 12-digit relay key, or with null to stop.
No restart is involved: the in-car app writes the setting and the next sweep applies it. A car that
never had a relay sends nothing, so its worklet runs exactly as before. The log says only
`relay on (relay <first 8 hex of the relay's public key>...)` or `relay off`, never the key. How
the key becomes key pairs, and why the companion needs it too: `docs/networking-and-tunnels.md`,
"Owner-run relay".

The topic is `PearTopic`: SHA-256 over a domain tag and a random 32-byte seed kept in the
600 secret store (`pear.topicSeed`), created on first use. It is deliberately independent
of the auth device secret, so rotating that secret revokes sessions without also making
paired companions lose the car.

Six runtime requirements were found and verified on the head unit (BladeWatch-rdtj.2), and
the daemon crashes or silently fails without any one of them — each is documented at its
site in `PearDaemon`, `PearLauncher` and `app/build.gradle.kts`:

1. A stand-in `Application` bound into `ActivityThread.mInitialApplication` before the
   worklet starts. bare-kit's `bare_kit__on_thread_enter` dereferences
   `currentApplication()` unchecked on every native thread it creates; in an `app_process`
   daemon that is null and ART aborts the process.
2. The worklet and its IPC on a thread with a prepared **and pumped** Looper — IPC captures
   the calling thread's `ALooper` with no null check.
3. `-Djava.library.path` with the APK's native dir first, as CameraDaemon's launch does.
4. bare-kit's own `libc++_shared.so` and pear-end's addon libraries in the APK.
5. Storage under `/data/local/tmp`, not the app's `filesDir`, which shell cannot write.
6. `minSdk 29` — bare-kit's real floor (see the API-29 risk in the rdtj.2 close reason).

Measured on the head unit (2026-09-24): `attach.info` answered about 3 s after launch;
112 MB PSS, 0.0 % CPU at idle, alongside the camera daemon recording normally.

**`/data/local/tmp/pear` holds the car's permanent Pear identity** once a companion is
paired: killing the process is fine, deleting the directory strands every paired companion. Keep it 0700 as well — pear-end creates its
corestore inside it as 0777, so the parent's mode is the only thing keeping it private.

## Conditional Polling

`ConditionalPoller<T>` (BladeWatch-t1lg.2) polls a value only while at least one subscriber
wants it: zero subscribers means no scheduled task exists at all (not a task that returns
early — a no-op task still wakes the CPU). The first `subscribe()` starts the schedule and
samples immediately so the first subscriber does not wait a full interval; the last `close()`
cancels it. Modelled on Overdrive's `ConditionalPoller` (`docs/evaluations/overdrive-automations.md`)
— the one piece of that project's automation subsystem that pays for itself with none of the
rest, which is why it is here and no automation engine is.

First (and, deliberately, only — a sweep of every fixed-rate poller in the daemon is a
separate issue once this has run on a car for a while) converted caller:
`ChargingEventNotifier`'s SOC-during-charging poll (10s interval — the shortest-interval
fixed-rate/fixed-delay task in the daemon whose consumer is clearly identifiable and outside
the camera/recording/vehicle-telemetry hot path; `PerformanceMonitor`, `BydDataCollector`,
`TelemetryDataCollector`, `SocHistoryDatabase`, and the `StorageManager`/`ExternalStorageCleaner`
watchdogs were all considered and rejected — see BladeWatch-t1lg.2's close reason for why each
one). `startSocPoller()`/`stopSocPoller()` now subscribe/close a `ConditionalPoller<BydVehicleData>`
instead of hand-rolling a `ScheduledFuture`, still driven by the same charging-session lifecycle
(`onFusedEdge`) as before.

## Detection Rate Scaling

`PipelineRateController` (BladeWatch-t1lg.3) is the transition owner that changes how hard the
detection pipeline works, mid-session, without dropping the encoder or tearing down the EGL
context. `RecordingModeManager` already decides *whether* to record based on ACC/gear; this
decides how much *surveillance/detection* work happens once something is running — recording
quality itself (resolution, codec, bitrate, the encoder) is never touched.

**Policy** (`targetFps`, a pure function — no camera, no EGL, no Android):

1. A live viewer attached, or motion in the last 5 minutes → full configured rate, always. A
   viewer or recent motion overrides everything else.
2. ACC on (driving) → the driving rate (default 5 fps).
3. ACC off, parked, quiet → the idle rate (default 2 fps).
4. The result never exceeds the user's configured recording fps — a "power saving" mode that
   raises the frame rate would be absurd.

Both rates are configurable via `UnifiedConfigManager`'s `camera` section
(`detectionDrivingFps`, `detectionIdleFps`), read the same way
`GpuSurveillancePipeline.loadTargetFps()` reads `camera.targetFps`.

**Wiring** — three inputs, no new listeners:

- **ACC**: `RecordingModeManager.onAccStateChanged()` forwards the edge to
  `PipelineRateController.getInstance().setAccOn(...)` — the same ACC source
  `RecordingModeManager` already listens to, not a second listener.
- **Motion**: `SurveillanceEngineGpu.processFrameV2()`'s `anyMotion` block calls
  `onMotionDetected()`, which applies the full rate synchronously (not on the next scheduled
  tick) and (re)starts a 5-minute one-shot timer that calls `clearRecentMotion()` if nothing
  further happens.
- **Live viewer**: `PipelineRateController` itself polls
  `GpuSurveillancePipeline.getWebSocketServer().hasActiveClients()` every 15s on its own
  injected scheduler (no standalone `WebSocketStreamServer` singleton exists to push from).

**The actuator, and why it can't touch the encoder**: `PipelineRateController` never reaches
the camera HAL or the encoder. It calls `PanoramicCameraGpu.setDetectionRate(fps)`, which
delegates to `AiLaneWorker.setDetectionRate(fps)` — a wall-clock throttle (`fps <= 0` disables
it) applied in `AiLaneWorker.submitFrame()`, *before* a frame is even accepted for
`SurveillanceEngineGpu.processFrame()`. This is deliberately not the same path as
`PanoramicCameraGpu.setTargetFps()`, which reaches `AvmCameraHelper.setCameraFps()` on the live
camera HAL and the encoder's `KEY_FRAME_RATE` — reusing it for automatic, frequent ACC-driven
scaling would mean an encoder reinit on every drive-to-park transition, which is exactly the
disruption this feature exists to avoid. Because throttling happens purely by dropping some
frames before they reach the motion pipeline (the same recycle-on-drop path `AiLaneWorker`
already uses when busy), the native pipeline's own state — confidence history, quadrant state,
tracker continuity — is never reset by a rate change.

**Not yet verified on a device**: the unit tests prove the decision logic and that the
transition owner calls only the rate setter, never a teardown/re-init/release method on its
target. They cannot prove the EGL/encoder survive a real ACC on→off transition on the actual
hardware — that requires a car. See BladeWatch-t1lg.3's status.

## Process Interaction Summary

```text
BootReceiver / MainActivity (woken by the Flutter APK)
  -> DaemonKeepaliveService
  -> DaemonStartupManager
  -> AdbDaemonLauncher
  -> app_process Java daemons (PearLauncher starts pear_daemon)

Flutter in-car UI (net.bladewatch.incarapp, same UID)
  -> TCP 19876 (privileged ops, via its own Kotlin MethodChannels)
  -> HTTP 8080 (all 109 ConnectRPC methods, JWT-authenticated)

Location sidecar / app helpers
  -> TCP 19877 surveillance IPC

Companion over Pear
  -> pear_daemon's stream pump -> TLS 8444

Companion on the car's network (LAN access on)
  -> TLS 8443

Camera daemon
  -> BYD local APIs, storage, notifications, trips
```

## Source References

- Android components declared in manifest: [AndroidManifest.xml:207](../app/src/main/AndroidManifest.xml#L207), [AndroidManifest.xml:255](../app/src/main/AndroidManifest.xml#L255), [AndroidManifest.xml:306](../app/src/main/AndroidManifest.xml#L306), [AndroidManifest.xml:312](../app/src/main/AndroidManifest.xml#L312), [AndroidManifest.xml:327](../app/src/main/AndroidManifest.xml#L327).
- Application, activity, receivers, and foreground services: [BladeWatchApplication.kt:18](../app/src/main/java/com/loabletech/bladewatch/BladeWatchApplication.kt#L18), [MainActivity.kt:46](../app/src/main/java/com/loabletech/bladewatch/ui/MainActivity.kt#L46), [BootReceiver.kt:24](../app/src/main/java/com/loabletech/bladewatch/receiver/BootReceiver.kt#L24), [ProcessRevivalReceiver.kt:29](../app/src/main/java/com/loabletech/bladewatch/receiver/ProcessRevivalReceiver.kt#L29), [LocationBootReceiver.kt:14](../app/src/main/java/com/loabletech/bladewatch/receiver/LocationBootReceiver.kt#L14), [DaemonKeepaliveService.kt:30](../app/src/main/java/com/loabletech/bladewatch/services/DaemonKeepaliveService.kt#L30), [LocationSidecarService.kt:32](../app/src/main/java/com/loabletech/bladewatch/services/LocationSidecarService.kt#L32).
- Daemon startup and shell launch: [DaemonStartupManager.kt:15](../app/src/main/java/com/loabletech/bladewatch/ui/daemon/DaemonStartupManager.kt#L15), [DaemonStartupManager.kt:73](../app/src/main/java/com/loabletech/bladewatch/ui/daemon/DaemonStartupManager.kt#L73), [DaemonStartupManager.kt:418](../app/src/main/java/com/loabletech/bladewatch/ui/daemon/DaemonStartupManager.kt#L418), [DaemonKeepaliveService.kt:72](../app/src/main/java/com/loabletech/bladewatch/services/DaemonKeepaliveService.kt#L72), [AdbDaemonLauncher.kt:17](../app/src/main/java/com/loabletech/bladewatch/launcher/AdbDaemonLauncher.kt#L17), [DaemonBootstrap.kt:22](../app/src/main/java/com/loabletech/bladewatch/daemon/DaemonBootstrap.kt#L22).
- Camera daemon ports and server setup: [CameraDaemon.kt:51](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt#L51), [CameraDaemon.kt:377](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt#L377), [CameraDaemon.kt:381](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt#L381), [TcpCommandServer.kt:22](../app/src/main/java/com/loabletech/bladewatch/server/TcpCommandServer.kt#L22), [SurveillanceIpcServer.kt:23](../app/src/main/java/com/loabletech/bladewatch/server/SurveillanceIpcServer.kt#L23), [HttpServer.kt:49](../app/src/main/java/com/loabletech/bladewatch/server/HttpServer.kt#L49).
- Daemon readiness sentinel and probe: [CameraDaemon.kt:242](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt#L242), [CameraDaemon.kt:633](../app/src/main/java/com/loabletech/bladewatch/daemon/CameraDaemon.kt#L633), [DaemonReadinessChecker.kt:33](../app/src/main/java/com/loabletech/bladewatch/client/DaemonReadinessChecker.kt#L33), [DaemonReadinessChecker.kt:59](../app/src/main/java/com/loabletech/bladewatch/client/DaemonReadinessChecker.kt#L59).
- TCP and surveillance IPC commands: [CameraDaemonClient.kt:61](../app/src/main/java/com/loabletech/bladewatch/client/CameraDaemonClient.kt#L61), [TcpCommandServer.kt:93](../app/src/main/java/com/loabletech/bladewatch/server/TcpCommandServer.kt#L93), [TcpCommandServer.kt:108](../app/src/main/java/com/loabletech/bladewatch/server/TcpCommandServer.kt#L108), [SurveillanceIpcServer.kt:75](../app/src/main/java/com/loabletech/bladewatch/server/SurveillanceIpcServer.kt#L75), [SurveillanceIpcServer.kt:107](../app/src/main/java/com/loabletech/bladewatch/server/SurveillanceIpcServer.kt#L107).
- Location sidecar IPC: [LocationSidecarService.kt:32](../app/src/main/java/com/loabletech/bladewatch/services/LocationSidecarService.kt#L32), [AccSentryDaemon.kt:2078](../app/src/main/java/com/loabletech/bladewatch/daemon/AccSentryDaemon.kt#L2078).
- Pear peer process: [PearLauncher.kt](../app/src/main/java/com/loabletech/bladewatch/launcher/PearLauncher.kt), [PearDaemon.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearDaemon.kt), [PearStreamPump.kt](../app/src/main/java/com/loabletech/bladewatch/daemon/PearStreamPump.kt).
