package net.bladewatch.app.overlay

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * BladeWatch-ot4d.4: the floating status pill is drawn over every app, so it must not be drawn
 * while the car's reverse-camera view is up.
 */
class StatusOverlayCarStateTest {

    @Test
    fun accOff_hidden() = assertTrue(StatusOverlayService.hiddenForCarState(false, "D"))

    @Test
    fun reverse_hidden() = assertTrue(StatusOverlayService.hiddenForCarState(true, "R"))

    @Test
    fun drive_shown() = assertFalse(StatusOverlayService.hiddenForCarState(true, "D"))

    @Test
    fun park_shown() = assertFalse(StatusOverlayService.hiddenForCarState(true, "P"))

    // BladeWatch-ot4d.7: a re-entry while a status call was in flight left two poll chains running.
    @Test
    fun sameGeneration_running_reschedules() = assertTrue(StatusOverlayService.mayReschedule(3, 3, true))

    @Test
    fun olderGeneration_doesNotReschedule() = assertFalse(StatusOverlayService.mayReschedule(2, 3, true))

    @Test
    fun notRunning_doesNotReschedule() = assertFalse(StatusOverlayService.mayReschedule(3, 3, false))
}
