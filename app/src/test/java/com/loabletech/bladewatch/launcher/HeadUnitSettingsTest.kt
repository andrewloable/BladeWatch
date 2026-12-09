package net.bladewatch.app.launcher

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** BladeWatch-di3g.8: capture the head unit's original settings once, restore only what is known. */
class HeadUnitSettingsTest {

    private val svc = "net.bladewatch.app/net.bladewatch.app.services.KeepAliveAccessibilityService"
    private val pkg = "net.bladewatch.app"

    private fun restore(saved: Map<String, String>, list: String = "") =
        HeadUnitSettings.restoreCommands(saved, list, svc, pkg).map { it.joinToString(" ") }

    @Test
    fun valueToSave_ownValueIsUnknown() = assertEquals("unknown", HeadUnitSettings.valueToSave("7", "7"))

    @Test
    fun valueToSave_otherValueIsKept() {
        assertEquals("0", HeadUnitSettings.valueToSave("0\n", "7"))
        assertEquals("null", HeadUnitSettings.valueToSave("null", "7"))
    }

    @Test
    fun capture_doesNothingWhenTheFileExists() {
        val cmd = HeadUnitSettings.captureCommand()
        val guard = cmd.indexOf("[ -f /data/local/tmp/bladewatch_stock_settings ]")
        assertTrue(guard >= 0 && guard < cmd.indexOf("settings get"))
        assertFalse(cmd.contains("settings put"))
        assertFalse(cmd.contains("wifi_on"))
    }

    @Test
    fun parseSaved_readsKeyValueLines() = assertEquals(
        mapOf("stay_on_while_plugged_in" to "0", "wifi_sleep_policy" to "unknown"),
        HeadUnitSettings.parseSaved("stay_on_while_plugged_in=0\nwifi_sleep_policy=unknown\n\ngarbage\n")
    )

    /** Regression: before this task nothing was ever put back. */
    @Test
    fun restore_putsBackASavedNumber() =
        assertTrue(restore(mapOf("stay_on_while_plugged_in" to "0")).contains("settings put global stay_on_while_plugged_in 0"))

    @Test
    fun restore_deletesAKeyThatWasNotSet() =
        assertTrue(restore(mapOf("wifi_sleep_policy" to "null")).contains("settings delete global wifi_sleep_policy"))

    @Test
    fun restore_leavesUnknownAlone() {
        val saved = mapOf("stay_on_while_plugged_in" to "unknown")
        assertTrue(restore(saved).none { it.contains("stay_on_while_plugged_in") || it.contains("wifi_sleep_policy") })
        assertEquals(
            listOf("stay_on_while_plugged_in", "wifi_sleep_policy", "accessibility_enabled"),
            HeadUnitSettings.unknownKeys(saved)
        )
    }

    @Test
    fun restore_rejectsNonNumericValues() {
        val saved = mapOf("stay_on_while_plugged_in" to "0; reboot")
        assertTrue(restore(saved).none { it.contains("reboot") || it.contains("stay_on_while_plugged_in") })
        assertTrue(HeadUnitSettings.unknownKeys(saved).contains("stay_on_while_plugged_in"))
    }

    @Test
    fun restore_alwaysReenablesDozeAndDropsTheWhitelist() {
        val cmds = restore(emptyMap())
        assertTrue(cmds.contains("dumpsys deviceidle enable"))
        assertTrue(cmds.contains("dumpsys deviceidle whitelist -net.bladewatch.app"))
        assertTrue(cmds.none { it.contains("wifi_on") || it.contains("svc wifi") })
    }

    @Test
    fun withoutService_removesOnlyOurEntry() {
        assertEquals("a:b", HeadUnitSettings.withoutService("a:$svc:b", svc))
        assertNull(HeadUnitSettings.withoutService(svc, svc))
        assertEquals("a", HeadUnitSettings.withoutService("a", svc))
        assertNull(HeadUnitSettings.withoutService("null", svc))
    }

    @Test
    fun restore_editsTheAccessibilityListOnlyWhenWeAreInIt() {
        assertTrue(restore(emptyMap(), "a/.B:$svc").contains("settings put secure enabled_accessibility_services a/.B"))
        assertTrue(restore(emptyMap(), svc).contains("settings delete secure enabled_accessibility_services"))
        assertTrue(restore(emptyMap(), "a/.B").none { it.contains("enabled_accessibility_services") })
        // Other apps' entries are kept; a list we cannot read safely is not rewritten at all.
        assertTrue(restore(emptyMap(), "a b;x:$svc").none { it.contains("enabled_accessibility_services") })
    }
}
