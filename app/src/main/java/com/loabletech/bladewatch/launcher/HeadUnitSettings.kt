package net.bladewatch.app.launcher

/**
 * BladeWatch-di3g.8: the head-unit-wide Android settings BladeWatch changes, and how to put them
 * back. The originals are captured once, before the first write, into [SAVED_FILE]; the owner
 * restores them from the in-car app (Settings, Privacy) before uninstalling. BladeWatch applies
 * its own values again the next time it starts.
 *
 * Builds strings only: no Android classes, so the JVM tests call it directly.
 */
object HeadUnitSettings {

    const val SAVED_FILE = "/data/local/tmp/bladewatch_stock_settings"
    const val UNKNOWN = "unknown"
    const val ACCESSIBILITY_LIST_KEY = "enabled_accessibility_services"
    const val PACKAGE_NAME = "net.bladewatch.app"
    const val KEEP_ALIVE_SERVICE = "$PACKAGE_NAME/$PACKAGE_NAME.services.KeepAliveAccessibilityService"

    /** Namespace, key, and the value BladeWatch writes. Wi-Fi on/off is deliberately not here. */
    internal val KEYS = listOf(
        Triple("global", "stay_on_while_plugged_in", "7"),
        Triple("global", "wifi_sleep_policy", "2"),
        Triple("secure", "accessibility_enabled", "1"),
    )

    private val NUMBER = Regex("^-?[0-9]+$")

    // A component list as Android writes it; anything else is left alone, never passed on.
    private val COMPONENT_LIST = Regex("^[A-Za-z0-9._/:$]+$")

    /**
     * What to record for a key that reads [current]. A value equal to what BladeWatch writes
     * cannot be told apart from an earlier BladeWatch install, so it is recorded as unknown and
     * never guessed. `null` is what `settings get` prints for a key that is not set.
     */
    fun valueToSave(current: String, bladeWatchValue: String): String =
        current.trim().let { if (it == bladeWatchValue) UNKNOWN else it }

    /** One shell command: does nothing when [SAVED_FILE] exists, otherwise writes `key=value` lines. */
    fun captureCommand(): String {
        val lines = KEYS.joinToString("; ") { (namespace, key, ours) ->
            "v=\$(settings get $namespace $key); [ \"\$v\" = $ours ] && v=$UNKNOWN; echo \"$key=\$v\""
        }
        return "[ -f $SAVED_FILE ] || { { $lines; } > $SAVED_FILE; chmod 644 $SAVED_FILE; }"
    }

    /** The `key=value` lines of [SAVED_FILE]; blank and malformed lines are ignored. */
    fun parseSaved(text: String): Map<String, String> =
        text.lines().mapNotNull { line ->
            val at = line.indexOf('=')
            if (at <= 0) null else line.substring(0, at).trim() to line.substring(at + 1).trim()
        }.toMap()

    /** The keys whose original is not known, so [restoreCommands] leaves them as they are. */
    fun unknownKeys(saved: Map<String, String>): List<String> =
        KEYS.map { it.second }.filter { key -> !restorable(saved[key]) }

    private fun restorable(value: String?): Boolean = value == "null" || (value != null && NUMBER.matches(value))

    /**
     * [list] (the value of `enabled_accessibility_services`) without [serviceName]; null when
     * nothing is left, which means the key is to be deleted.
     */
    fun withoutService(list: String, serviceName: String): String? =
        list.trim().split(':').filter { it.isNotEmpty() && it != "null" && it != serviceName }
            .joinToString(":").ifEmpty { null }

    /**
     * The commands that undo BladeWatch's settings, each as an argument list (run without a
     * shell, so nothing read from a file or from the device is ever interpreted).
     * [accessibilityList] is the current value of `enabled_accessibility_services`.
     */
    fun restoreCommands(
        saved: Map<String, String>,
        accessibilityList: String,
        serviceName: String,
        packageName: String,
    ): List<List<String>> {
        val commands = mutableListOf<List<String>>()
        for ((namespace, key, _) in KEYS) {
            val value = saved[key]
            if (!restorable(value)) continue // unknown original: left alone, never guessed
            commands += if (value == "null") listOf("settings", "delete", namespace, key)
            else listOf("settings", "put", namespace, key, value!!)
        }
        val current = accessibilityList.trim()
        if (current.split(':').contains(serviceName)) {
            val rest = withoutService(current, serviceName)
            if (rest == null) commands += listOf("settings", "delete", "secure", ACCESSIBILITY_LIST_KEY)
            else if (COMPONENT_LIST.matches(rest)) commands += listOf("settings", "put", "secure", ACCESSIBILITY_LIST_KEY, rest)
        }
        commands += listOf("dumpsys", "deviceidle", "enable")
        commands += listOf("dumpsys", "deviceidle", "whitelist", "-$packageName")
        return commands
    }
}
