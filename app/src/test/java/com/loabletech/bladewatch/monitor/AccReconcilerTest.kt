package net.bladewatch.app.monitor

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** BladeWatch-4eop: correcting a missed ACC transition, never on one reading. */
class AccReconcilerTest {

    @Test
    fun `the missed ACC ON of 2026-11-30 is applied on the second reading, not the first`() {
        val r = AccReconciler()
        assertNull("one reading is never enough", r.check(believedOn = false, hardwareLevel = 2))
        assertEquals(true, r.check(believedOn = false, hardwareLevel = 2))
    }

    @Test
    fun `a missed ACC OFF is applied the same way`() {
        val r = AccReconciler()
        assertNull(r.check(believedOn = true, hardwareLevel = 0))
        assertEquals(false, r.check(believedOn = true, hardwareLevel = 0))
    }

    @Test
    fun `agreement, a failed read and the in-between ACC level reset the count`() {
        val r = AccReconciler()
        assertNull(r.check(false, 2))
        assertNull("failed read", r.check(false, null))
        assertNull("counting starts again", r.check(false, 2))
        assertNull("ACC level 1 is not a definite ON or OFF", r.check(false, 1))
        assertNull(r.check(false, 2))
        assertNull("agreement", r.check(true, 2))
        assertNull(r.check(false, 3))
        assertEquals("level 3 (OK) is on", true, r.check(false, 3))
    }

    @Test
    fun `after acting it needs two fresh disagreements again`() {
        val r = AccReconciler()
        r.check(false, 2); r.check(false, 2)
        assertNull(r.check(false, 2))
    }
}
