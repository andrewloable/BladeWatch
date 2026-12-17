# OBD2 through a Wi-Fi dongle

Research and spike: what a Wi-Fi ELM327-type dongle in the car's OBD2 port could add
to BladeWatch, and what it cannot do.

**Date:** 2026-12-17 · **Branch:** `feature/v1.4.1.6` · **Status:** spike, not wired
into any daemon. Nothing here has been measured on the owner's car yet.

## Why look at OBD at all

[byd-can.md](byd-can.md) shows the head unit cannot reach raw CAN: everything goes
through BYD's decoded `bydauto.*` signals. The OBD2 port sits on the bus side of that
boundary, so a dongle is the only way to get signals BYD's SDK does not expose.

## What OBD2 can do on a BYD

| Capability | Evidence | Already in BladeWatch through the SDK? |
|---|---|---|
| **BMS enhanced reads** (`22 xxxx` on `7E7`→`7EF`): SoC, pack V/A, min/max cell temperature, average pack temperature, min/max cell mV, charge count, lifetime kWh charged/discharged | OVMS `vehicle_byd_atto3`, WiCAN Atto 3 profile, community BYD-PID-list. Measured on **Atto 3 / Dolphin** only | SoC yes; cell-level data, current, lifetime kWh **no** |
| **Legislated emissions OBD on the petrol engine** (Mode 01 live data, 03/07/0A DTCs): coolant, rpm, fuel level, module voltage, maybe `015B` hybrid pack life | Legal requirement for an ICE; the owner's car is a DM-i. Seal U DM-i telematics profiles list rpm, coolant, SoC, SoH. **Not measured** | No engine data, no DTCs |
| **12V battery voltage** (`ATRV`) | The dongle reads its own pin 16. It sends no CAN traffic, so it works while the car sleeps | `voltage12v` exists, but only while the HAL is awake |
| **Passive broadcast frames** (`ATMA`): power state `0x055`, speed `0x151`, handbrake `0x218`, gear `0x242`, doors/trunk `0x294`, charge state/power/time-left `0x323`, range/odometer `0x3D9` | OVMS Atto 3 decoder | Mostly yes. Not probed: the SDK already has them |
| **Control** (lock, climate, charging, accessories) | OVMS Atto 3 lists Lock/Unlock, climate and charge control all as **No** | Yes, through the SDK (windows, climate, lights, trunk, charge cap) |

### Control: do not

On OBD, actuation would mean UDS `2F` (I/O control) or `31` (routines), behind `27`
security access and BYD's gateway. Nobody has published a working path, a mistake can
set fault codes or move hardware, and BladeWatch already controls what the SDK exposes.
**OBD stays read-only.** `ObdProbe.requireReadOnly` enforces that on every command
(`ObdProbeTest` pins it).

### Firmware can close the port

Owners report that EU and Australian firmware (UN R155 cybersecurity rules) restricted
third-party OBD live data on the Atto 3 Evo, Seal and Sealion 7, and that some later
OTAs reopened it. Whether the Philippine DM-i firmware answers is unknown. That is the
first thing the probe measures. BYD manuals also warn against leaving a device in the
port during an OTA.

## What it would add

Each of these needs the probe to come back positive first:

1. **Sentry 12V cutoff** ([future-features.md](future-features.md) row 1). `ATRV` reads
   the 12V while the car sleeps, without waking the bus.
2. **Fault alerts.** Notify the owner when a new stored or pending DTC appears.
3. **Battery health.** Track cell spread (max−min mV) and temperatures over time, and
   estimate SoH from lifetime kWh and charge count (the removed SoH stub,
   `BladeWatch-p7vi`).
4. **PHEV engine data** on the dashboard and in trips: coolant temperature, rpm, fuel %.

## Connecting the dongle

- **Factory Wi-Fi ELM327:** an open access point (often no password) with the dongle at
  `192.168.0.10:35000`. Anyone in range can connect, and cheap clones pass any command
  to the bus. **Do not leave one in that mode in the car.** Put it in station mode on
  the head unit's hotspot (if the dongle supports it), or use a password-protected one.
- **Head unit as client of the dongle's AP:** the head unit drops its other Wi-Fi
  network. Android may also keep routing a no-internet Wi-Fi's traffic over cellular;
  whether a shell-UID `app_process` socket reaches `192.168.0.10` is **unknown**, and
  the on-car run below answers it.
- **12V drain:** dongles draw power constantly from pin 16. Choose one with auto-sleep,
  or unplug it when the car is parked for long.

## Running the spike

[ObdProbe.kt](../app/src/main/java/com/loabletech/bladewatch/obd/ObdProbe.kt) sends a
fixed list of read-only commands and prints a report. For each reply it shows the ECU
header, the decoded value and the raw bytes. It uses only `java.net` and Kotlin, so it
runs in two places.

**1. From a laptop joined to the dongle's Wi-Fi.** This answers what the car exposes
without touching the head unit:

```bash
./gradlew :app:compileDebugKotlin
java -cp "app/build/tmp/kotlin-classes/debug:<path to kotlin-stdlib-2.0.21.jar>" \
  net.bladewatch.app.obd.ObdProbe 192.168.0.10 35000
```

**2. On the head unit, with the head unit on the dongle's network.** This also answers
the routing question. No APK reinstall is needed: dex the class with the stdlib and run
it through `app_process`:

```bash
"$ANDROID_HOME"/build-tools/<version>/d8 --release --min-api 29 --output obdprobe.jar \
  app/build/tmp/kotlin-classes/debug/net/bladewatch/app/obd/ObdProbe*.class <kotlin-stdlib-2.0.21.jar>
adb -s $CAR_IP:5555 push obdprobe.jar /data/local/tmp/obdprobe.jar
adb -s $CAR_IP:5555 shell 'CLASSPATH=/data/local/tmp/obdprobe.jar app_process /system/bin net.bladewatch.app.obd.ObdProbe 192.168.0.10 35000'
adb -s $CAR_IP:5555 shell rm -f /data/local/tmp/obdprobe.jar
```

Remove the VIN, if one appears, before pasting a report anywhere. The probe never
requests it (`0902`), but some dongles print it in their banner.

### Reading the report

- `0100 7E8 supports [...]`: the engine ECU answers. Several headers (`7E8`, `7E9`, ...)
  mean several emissions ECUs.
- `0100 no ECU answered`: wrong protocol, ignition off, or the port is closed by firmware.
  Run it again with the car on (READY).
- `22xxxx NO DATA` with Mode 01 working: the DM-i BMS is not on `7E7`, or BYD gates it.
  The next step is a read-only DID scan over `7E0`–`7E7`.
- `negative response NRC 31`: the ECU is there, but that DID does not exist on it.
  `NRC 33` means security access is required.

## After the spike

| Probe result | Next |
|---|---|
| Nothing answers, car on | Firmware-gated. Stop; keep only `ATRV` (12V) if a dongle is fitted anyway |
| Mode 01 only | Engine data + DTC alerts + 12V; no BMS |
| BMS DIDs answer | All four features above. Build an `ObdDaemon` polling on the `PearDaemon` pattern (opt-in, off by default) |

## Sources

OVMS BYD Atto 3 module (docs and `vehicle_byd_atto3.cpp`); meatpiHQ/wican-fw
`vehicle_profiles/byd/atto3.json`; loryanstrant/BYD-PID-list; ABRP feature-request
threads on BYD OBD restrictions (Atto 3 Evo / UN R155, Seal, Sealion 7); Car Scanner
Wi-Fi ELM327 setup notes (default `192.168.0.10:35000`).
