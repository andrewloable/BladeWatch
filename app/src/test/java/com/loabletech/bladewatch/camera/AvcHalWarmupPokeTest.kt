package net.bladewatch.app.camera

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-ot4d.3: the keep-alive started BYD's camera app (com.byd.avc) every 60 s in every
 * state, a moving car included. It is needed only while the car is off.
 */
class AvcHalWarmupPokeTest {

    @Test
    fun carOff_pokes() = assertTrue(AvcHalWarmup.shouldPoke(false))

    @Test
    fun carOn_doesNotPoke() = assertFalse(AvcHalWarmup.shouldPoke(true))
}
