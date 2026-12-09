package net.bladewatch.app.manifest

import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

/**
 * BladeWatch-di3g.6: the service host shipped dead code that would have set the head unit's screen
 * timeout to one second, disabled a BYD system app, and overwritten the driver's brightness. It is
 * deleted; this keeps the shell commands from coming back into the service host's sources.
 *
 * Reads the tree as data: `app/build.gradle.kts` declares `src/main/java` as a test input, so the
 * test re-runs when a source file changes.
 */
class NoHeadUnitBlackoutCommandsTest {

    private val banned = listOf(
        "screen_off_timeout",
        "pm disable-user",
        "settings put system screen_brightness",
    )

    @Test
    fun noScreenTimeoutOrPackageDisableCommands() {
        // Gradle runs unit tests from the module directory (app/).
        val sources = sequenceOf(File("src/main/java"), File("app/src/main/java")).first { it.isDirectory }
        val hits = sources.walkTopDown()
            .filter { it.isFile && (it.extension == "kt" || it.extension == "java") }
            .flatMap { f -> banned.filter { it in f.readText() }.map { "${f.path}: $it" }.asSequence() }
            .toList()
        assertTrue("these commands change the whole head unit and must not be in the service host:\n" +
            hits.joinToString("\n"), hits.isEmpty())
    }
}
