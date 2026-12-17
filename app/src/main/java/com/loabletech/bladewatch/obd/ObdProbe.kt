package net.bladewatch.app.obd

import java.io.InputStream
import java.net.InetSocketAddress
import java.net.Socket

/**
 * SPIKE (docs/obd2.md): read-only probe of what a Wi-Fi ELM327 dongle can see on this car.
 * Prints a report and changes nothing on the car.
 *
 * Plain JVM code (java.net + Kotlin only), so it runs either on a laptop joined to the
 * dongle's Wi-Fi or on the head unit through app_process -- see docs/obd2.md.
 *
 *   ObdProbe [host=192.168.0.10] [port=35000]
 *
 * ponytail: one-shot report, no polling/daemon/IPC yet. Those come once the car shows
 * which ECUs answer (docs/obd2.md, "After the spike").
 */
object ObdProbe {

    /**
     * Every command the probe may send. Anything else is refused BEFORE it reaches the
     * bus: no 04 (clear DTCs), no 2E/2F/31 (write / actuate / routine), no 10/11/27/28
     * (session, reset, security access, comms control). Reading never needs those.
     */
    private val READ_ONLY = Regex(
        "AT(Z|E0|L0|S1|H1|SP6|RV|DPN|AT1|ST96|SH7[0-9A-F]{2}|FCSH7[0-9A-F]{2}|FCSD300000|FCSM1)" +
            "|01[0-9A-F]{2}|03|07|0A|22[0-9A-F]{4}"
    )

    fun requireReadOnly(cmd: String) =
        require(READ_ONLY.matches(cmd)) { "refused non-read-only OBD command: $cmd" }

    /** Standard Mode 01 PIDs worth asking a DM-i (the petrol engine ECU must answer these). */
    private val MODE01: Map<String, Pair<String, (List<Int>) -> String>> = linkedMapOf(
        "05" to ("coolant °C" to { p -> "${p[2] - 40}" }),
        "0C" to ("engine rpm" to { p -> "${(p[2] * 256 + p[3]) / 4}" }),
        "2F" to ("fuel %" to { p -> "${p[2] * 100 / 255}" }),
        "42" to ("module V" to { p -> "%.2f".format((p[2] * 256 + p[3]) / 1000.0) }),
        "46" to ("ambient °C" to { p -> "${p[2] - 40}" }),
        "5B" to ("hybrid pack life %" to { p -> "${p[2] * 100 / 255}" }),
    )

    /**
     * BYD BMS DIDs read with 22 xxxx on 7E7 -> 7EF. Decodings are from OVMS
     * (vehicle_byd_atto3) and the community BYD-PID-list, measured on Atto 3 / Dolphin,
     * NOT on a DM-i: raw bytes are always printed next to the decoded value.
     */
    private val BMS: Map<String, Pair<String, (List<Int>) -> String>> = linkedMapOf(
        "0005" to ("SoC %" to { d -> "${d[0]}" }),
        "1FFC" to ("SoC % (precise)" to { d -> "%.2f".format(le16(d) / 100.0) }),
        "0008" to ("pack V" to { d -> "${le16(d)}" }),
        "0009" to ("pack A" to { d -> "%.1f".format((le16(d) - 5000) / 10.0) }),
        "002B" to ("min cell mV?" to { d -> "${le16(d)}" }),
        "002D" to ("max cell mV?" to { d -> "${le16(d)}" }),
        "002F" to ("min cell °C" to { d -> "${d[0] - 40}" }),
        "0031" to ("max cell °C" to { d -> "${d[0] - 40}" }),
        "0032" to ("avg pack °C" to { d -> "${d[0] - 40}" }),
        "000B" to ("charge count" to { d -> "${le16(d)}" }),
        "0011" to ("lifetime charged kWh" to { d -> "${le16(d)}" }),
        "0012" to ("lifetime discharged kWh" to { d -> "${le16(d)}" }),
    )

    private fun le16(d: List<Int>) = d[0] or (d[1] shl 8)

    fun probe(io: (String) -> String): List<String> {
        fun send(cmd: String): String = requireReadOnly(cmd).let { io(cmd) }
        val out = mutableListOf<String>()

        out += "adapter: ${clean(send("ATZ"))}"
        listOf("ATE0", "ATL0", "ATS1", "ATH1", "ATSP6", "ATAT1", "ATST96").forEach(::send)
        // Read by the dongle itself from pin 16: no CAN traffic, works with the car asleep.
        out += "12V (ATRV): ${clean(send("ATRV"))}"

        // Broadcast (7DF): every emissions ECU that answers shows up with its own header.
        val sup = responses(send("0100"))
        out += if (sup.isEmpty()) "0100 no ECU answered: ${clean(send("ATDPN"))} (gateway closed?)"
        else sup.entries.joinToString("\n") { (ecu, p) -> "0100 $ecu supports ${supported(p)}" }
        for ((pid, dec) in MODE01) out += report("01$pid", send("01$pid"), dec)
        for (mode in listOf("03", "07", "0A")) {
            responses(send(mode)).forEach { (ecu, p) -> out += "$mode $ecu DTCs ${dtcs(p)}" }
        }

        // BYD BMS, enhanced reads (ISO-TP flow control as WiCAN/BYD-PID-list send it).
        listOf("ATSH7E7", "ATFCSH7E7", "ATFCSD300000", "ATFCSM1").forEach(::send)
        for ((did, dec) in BMS) out += report("22$did", send("22$did"), dec.first to { p -> dec.second(p.drop(3)) })
        return out
    }

    private fun report(cmd: String, raw: String, dec: Pair<String, (List<Int>) -> String>) =
        report(cmd, raw) { p -> "${dec.first}=${dec.second(p)}" }

    private fun report(cmd: String, raw: String, dec: (List<Int>) -> String): String {
        val r = responses(raw)
        if (r.isEmpty()) return "$cmd ${clean(raw)}"
        return r.entries.joinToString("\n") { (ecu, p) ->
            val v = when {
                p.firstOrNull() == 0x7F -> "negative response NRC %02X".format(p.getOrElse(2) { 0 })
                else -> runCatching { dec(p) }.getOrElse { "short reply" }
            }
            "$cmd $ecu $v  [${p.joinToString(" ") { "%02X".format(it) }}]"
        }
    }

    private fun clean(raw: String) = raw.split('\r', '\n').map { it.trim() }.filter { it.isNotEmpty() }.joinToString(" | ")

    private val HEX3 = Regex("[0-9A-F]{3}")
    private val HEX2 = Regex("[0-9A-F]{2}")

    /** ELM327 output (headers on, spaces on, 11-bit CAN) -> reassembled ISO-TP payload per ECU. */
    fun responses(raw: String): Map<String, List<Int>> {
        val frames = LinkedHashMap<String, MutableList<List<Int>>>()
        for (line in raw.split('\r', '\n')) {
            val t = line.trim().split(Regex("\\s+"))
            if (t.size < 2 || !HEX3.matches(t[0]) || t.drop(1).any { !HEX2.matches(it) }) continue
            frames.getOrPut(t[0]) { mutableListOf() } += t.drop(1).map { it.toInt(16) }
        }
        return frames.mapValues { (_, fs) -> isoTp(fs) }
    }

    private fun isoTp(frames: List<List<Int>>): List<Int> {
        val out = mutableListOf<Int>()
        var len = 0
        for (f in frames) when (f[0] shr 4) {
            0 -> return f.subList(1, minOf(f.size, 1 + (f[0] and 0xF)))
            1 -> { len = ((f[0] and 0xF) shl 8) or f.getOrElse(1) { 0 }; out += f.drop(2) }
            2 -> out += f.drop(1)
        }
        return out.take(len)
    }

    /** 41 00 A B C D -> the PIDs 01..20 that bitmap marks supported. */
    fun supported(p: List<Int>): List<String> =
        if (p.size < 6) emptyList()
        else (0 until 32).filter { i -> (p[2 + i / 8] shr (7 - i % 8)) and 1 == 1 }.map { "%02X".format(it + 1) }

    /** 43|47|4A <count> then two bytes per DTC (CAN framing). */
    fun dtcs(p: List<Int>): List<String> =
        p.drop(2).chunked(2).filter { it.size == 2 && (it[0] or it[1]) != 0 }.map { (a, b) ->
            "%c%d%X%02X".format("PCBU"[a shr 6], (a shr 4) and 3, a and 0xF, b)
        }

    @JvmStatic
    fun main(args: Array<String>) {
        val host = args.getOrElse(0) { "192.168.0.10" }
        val port = args.getOrNull(1)?.toInt() ?: 35000
        Socket().use { s ->
            s.connect(InetSocketAddress(host, port), 5000)
            s.soTimeout = 10_000
            val inp = s.getInputStream()
            val os = s.getOutputStream()
            probe { cmd -> os.write("$cmd\r".toByteArray()); os.flush(); untilPrompt(inp) }.forEach(::println)
        }
    }

    private fun untilPrompt(inp: InputStream): String {
        val sb = StringBuilder()
        while (true) {
            val c = inp.read()
            if (c < 0 || c == '>'.code) return sb.toString()
            sb.append(c.toChar())
        }
    }
}
