package net.bladewatch.app.obd

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class ObdProbeTest {

    @Test
    fun `nothing that writes, clears or actuates can be sent`() {
        for (bad in listOf("04", "2E0101FF", "2F010103", "3101FF00", "1003", "1101", "2701", "14FFFFFF", "ATMA", "ATPP0CSV")) {
            try { ObdProbe.requireReadOnly(bad); fail("allowed $bad") } catch (_: IllegalArgumentException) {}
        }
        listOf("0100", "03", "22000B", "ATSH7E7", "ATRV").forEach(ObdProbe::requireReadOnly)
    }

    @Test
    fun `multi-frame ISO-TP reply is reassembled per ECU`() {
        val raw = "7EF 10 0A 62 00 0B 2C 01 AA\r7EF 21 BB CC DD 00 00 00 00\r7E8 03 7F 22 31\r\r"
        val r = ObdProbe.responses(raw)
        assertEquals(listOf(0x62, 0x00, 0x0B, 0x2C, 0x01, 0xAA, 0xBB, 0xCC, 0xDD, 0x00), r["7EF"])
        assertEquals(listOf(0x7F, 0x22, 0x31), r["7E8"])
        assertTrue(ObdProbe.responses("SEARCHING...\rNO DATA\r").isEmpty())
    }

    @Test
    fun `bitmap and DTC decoding`() {
        assertEquals(
            "01 03 04 05 06 07 0C 0D 0E 0F 10 11 13 15 1C 1F 20".split(" "),
            ObdProbe.supported(listOf(0x41, 0x00, 0xBE, 0x1F, 0xA8, 0x13)),
        )
        assertEquals(listOf("P0133", "U0123"), ObdProbe.dtcs(listOf(0x43, 0x02, 0x01, 0x33, 0xC1, 0x23)))
    }

    @Test
    fun `probe against a fake dongle decodes and stays read-only`() {
        val sent = mutableListOf<String>()
        val car = mapOf(
            "ATZ" to "ELM327 v1.5",
            "ATRV" to "12.6V",
            "0100" to "7E8 06 41 00 BE 1F A8 13",
            "0105" to "7E8 03 41 05 7D",
            "03" to "7E8 06 43 02 01 33 C1 23",
            "220008" to "7EF 05 62 00 08 9C 01",
            "221FFC" to "7EF 05 62 1F FC 70 17",
            "220009" to "7EF 03 7F 22 31",
        )
        val report = ObdProbe.probe { cmd -> sent += cmd; car[cmd] ?: if (cmd.startsWith("AT")) "OK" else "NO DATA" }
            .joinToString("\n")

        assertTrue(report, "12V (ATRV): 12.6V" in report)
        assertTrue(report, "0105 7E8 coolant °C=85" in report)
        assertTrue(report, "03 7E8 DTCs [P0133, U0123]" in report)
        assertTrue(report, "220008 7EF pack V=412" in report)
        assertTrue(report, "221FFC 7EF SoC % (precise)=60.00" in report)
        assertTrue(report, "220009 7EF negative response NRC 31" in report)
        assertTrue(report, "010C NO DATA" in report)
        sent.forEach(ObdProbe::requireReadOnly)
    }
}
