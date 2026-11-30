package net.bladewatch.app.trips

import net.bladewatch.app.trips.TripCostRecompute.SocSample
import org.json.JSONArray
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** BladeWatch-hdis: the one-time correction of trips stored before vs7j and 9uie. */
class TripCostRecomputeTest {

    private val EPS = 1e-6

    private fun sample(sec: Long, soc: Double, charging: Boolean = false) = SocSample(sec * 1000, soc, charging)

    /**
     * Trip 1474's shape: one EV segment, driven 50 -> 45 %, charged 45 -> 80 %, a little regen,
     * driven 81 -> 77 %. The old rule stored max(0, start - end) = 0 for it. Pack 20 kWh.
     */
    private fun chargedEvTrip() = TripRecord().apply {
        startTime = 1000; endTime = 60_000; distanceKm = 10.0
        socStart = 50.0; socEnd = 77.0; kwhStart = 10.0; kwhEnd = 15.4
        evKm = 10.0; evKwh = 0.0; electricityRate = 13.0; currency = "PHP"
        energySegmentsJson = """[{"mode":"EV","startMs":1000,"endMs":60000,"km":10,"kwh":0}]"""
    }

    private val chargedSamples = listOf(
        sample(1, 50.0), sample(10, 45.0),                         // drove 5 %
        sample(20, 45.0, true), sample(30, 80.0, true),             // charger +35 %
        sample(40, 80.0), sample(45, 81.0),                         // regen +1 %
        sample(55, 77.0),                                           // drove 4 %
    )

    @Test
    fun `a segment the old rule floored at 0 is rebuilt from the SoC history`() {
        val t = chargedEvTrip()
        assertTrue(TripCostRecompute.apply(t, chargedSamples))

        // drawn 5 + 4 - 1 regen = 8 % of 20 kWh
        val seg = JSONArray(t.energySegmentsJson).getJSONObject(0)
        assertEquals(1.6, seg.getDouble("kwh"), EPS)
        assertEquals(1.6, t.evKwh, EPS)
        assertEquals("the 35 % charged is credited to the start", 17.0, t.kwhStart, EPS)
        assertEquals(1.6 * 13.0, t.electricCost, EPS)
        assertEquals(t.electricCost, t.tripCost, EPS)
        assertEquals(0.16, t.energyPerKm, EPS)
    }

    /** Trip 1569's hybrid rule: bill the grid energy, not what EV stretches drew. */
    @Test
    fun `a hybrid trip is re-billed for grid energy`() {
        val t = TripRecord().apply {
            startTime = 1000; endTime = 60_000; distanceKm = 420.0
            socStart = 76.0; socEnd = 27.0; kwhStart = 13.91; kwhEnd = 4.94
            evKm = 306.0; evKwh = 20.31; hevKm = 114.5; hevLitres = 8.3
            electricityRate = 13.0; fuelPricePerL = 63.0; currency = "PHP"
            electricCost = 20.31 * 13.0; fuelCost = 8.3 * 63.0; tripCost = electricCost + fuelCost
            energySegmentsJson = "[]"
        }
        assertTrue(TripCostRecompute.apply(t, emptyList()))
        assertEquals((13.91 - 4.94) * 13.0, t.electricCost, EPS)
        assertEquals(8.3 * 63.0, t.fuelCost, EPS)
        assertEquals(t.electricCost + t.fuelCost, t.tripCost, EPS)
        assertEquals("efficiency keeps the EV draw", 20.31 / 306.0, t.energyPerKm, EPS)
    }

    @Test
    fun `a trip the fixes do not affect is left alone`() {
        val t = TripRecord().apply {
            startTime = 1000; endTime = 60_000; distanceKm = 10.0
            socStart = 50.0; socEnd = 45.0; kwhStart = 10.0; kwhEnd = 9.0
            evKm = 10.0; evKwh = 1.0; energyPerKm = 0.1
            electricityRate = 13.0; currency = "PHP"; electricCost = 13.0; tripCost = 13.0
            energySegmentsJson = """[{"mode":"EV","startMs":1000,"endMs":60000,"km":10,"kwh":1}]"""
        }
        val samples = listOf(sample(1, 50.0), sample(30, 47.0), sample(59, 45.0))
        assertFalse(TripCostRecompute.apply(t, samples))
        assertEquals(10.0, t.kwhStart, EPS)
    }

    @Test
    fun `samples outside the trip are ignored`() {
        val t = chargedEvTrip()
        // The same charge, but an hour after the trip ended: nothing to credit.
        val late = chargedSamples.map { it.copy(tMs = it.tMs + 3_600_000) }
        TripCostRecompute.apply(t, late)
        assertEquals(10.0, t.kwhStart, EPS)
        assertEquals(0.0, t.evKwh, EPS)
    }

    @Test
    fun `without SoC history the charge step is skipped and nothing is invented`() {
        val t = chargedEvTrip()
        TripCostRecompute.apply(t, emptyList())
        assertEquals(10.0, t.kwhStart, EPS)
        assertEquals("a pack that ended fuller bills 0, as before", 0.0, t.electricCost, EPS)
    }
}
