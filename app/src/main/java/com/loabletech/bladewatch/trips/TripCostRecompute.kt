package net.bladewatch.app.trips

import kotlin.math.abs
import org.json.JSONArray

/**
 * One-time correction of trips stored before the charging fix (BladeWatch-vs7j) and the hybrid
 * grid-energy rule (BladeWatch-9uie). See BladeWatch-hdis.
 *
 * Two errors are repaired:
 *  - A plug-in charge during a trip cancelled the kWh driven. Worse, an EV segment whose charge
 *    outweighed its drive stored 0, because the old segment rule floors start-minus-end at 0, so
 *    adding the charge back cannot recover it. Such a segment is rebuilt from the car's SoC
 *    history: the SoC drops inside it minus the rises the charger did NOT cause (regeneration).
 *  - A trip with HEV driving billed what EV stretches drew, engine-made energy included.
 *
 * Pure: the trip and the SoC samples are passed in, so it runs on the JVM. The caller
 * (`TripDatabase.recomputeCostsOnce`) makes it one-time with a schema flag.
 */
object TripCostRecompute {

    /** One SoC history row: when, the SoC in percent, and whether the car was charging. */
    data class SocSample(val tMs: Long, val socPct: Double, val charging: Boolean)

    /**
     * Correct [trip] in place from [samples] (the SoC history covering it, oldest first; empty when
     * there is none). Returns whether any stored figure changed, so an unchanged trip is never
     * rewritten.
     */
    @JvmStatic
    fun apply(trip: TripRecord, samples: List<SocSample>): Boolean {
        val before = figures(trip)
        // The trip's own pack size, from its own start reading, so the SoC points convert on the
        // same scale its kWh were recorded in.
        val packKwh = if (trip.socStart > 0 && trip.kwhStart > 0) trip.kwhStart / trip.socStart * 100 else 0.0

        if (trip.hasEnergySplit() && packKwh > 0) {
            val inTrip = samples.filter { it.tMs in trip.startTime..trip.endTime }
            val chargedPct = chargingRisePct(inTrip)
            if (chargedPct > 0) {
                rebuildChargedEvSegments(trip, inTrip, packKwh)
                TripAnalyticsManager.creditCharge(trip, chargedPct / 100 * packKwh)
            }
        }

        val leg = TripAnalyticsManager.electricLeg(trip, packKwh)
        trip.energyPerKm = if (leg.km > 0) leg.kwh / leg.km else 0.0
        trip.electricCost = 0.0
        trip.fuelCost = 0.0
        trip.tripCost = 0.0
        TripAnalyticsManager.computeCosts(
            trip, trip.electricityRate, trip.currency, trip.fuelPricePerL,
            TripAnalyticsManager.gridEnergyKwh(trip, leg.kwh),
        )
        return !same(before, figures(trip))
    }

    /** SoC points the charger added: every rise where either reading was charging. */
    private fun chargingRisePct(s: List<SocSample>): Double =
        s.zipWithNext().sumOf { (a, b) -> if (b.socPct > a.socPct && (a.charging || b.charging)) b.socPct - a.socPct else 0.0 }

    /**
     * Rebuild every EV segment that contains a charging rise, and evKwh from all EV segments.
     * A segment without one keeps its recorded figure, which the old rule got right.
     */
    private fun rebuildChargedEvSegments(trip: TripRecord, samples: List<SocSample>, packKwh: Double) {
        val segments = try { JSONArray(trip.energySegmentsJson ?: return) } catch (e: Exception) { return }
        var evKwh = 0.0
        for (i in 0 until segments.length()) {
            val seg = segments.getJSONObject(i)
            if (seg.optString("mode") != "EV") continue
            val inSeg = samples.filter { it.tMs in seg.optLong("startMs")..seg.optLong("endMs") }
            if (chargingRisePct(inSeg) > 0) {
                var drawnPct = 0.0
                for ((a, b) in inSeg.zipWithNext()) {
                    val d = b.socPct - a.socPct
                    if (d < 0) drawnPct -= d
                    else if (!a.charging && !b.charging) drawnPct -= d   // regeneration gives back
                }
                seg.put("kwh", (drawnPct / 100 * packKwh).coerceAtLeast(0.0))
            }
            evKwh += seg.optDouble("kwh", 0.0)
        }
        trip.energySegmentsJson = segments.toString()
        trip.evKwh = evKwh
    }

    private fun figures(t: TripRecord) = doubleArrayOf(
        t.kwhStart, t.evKwh, t.energyPerKm, t.electricCost, t.fuelCost, t.tripCost, t.litresUsed,
    )

    private fun same(a: DoubleArray, b: DoubleArray): Boolean = a.indices.all { abs(a[it] - b[it]) < 1e-9 }
}
