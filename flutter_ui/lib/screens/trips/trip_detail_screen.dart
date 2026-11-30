import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../widgets/osm_tile_layer.dart';

import '../../gen/l10n/app_localizations.dart';
import '../../theme/hud_theme.dart';
import '../../widgets/hud_widgets.dart';
import 'trip_detail_controller.dart';
import 'trip_route.dart';
import 'trips_models.dart';
import 'package:bladewatch_ui/util/currency.dart';

/// Ground truth: `TripDetailController.kt` (457 LOC), including its route map
/// — see [_RouteCard]. The map was deferred when this screen was first ported
/// (flutter_map was BladeWatch-yz1e.6's dependency to introduce) and retrofitted
/// in BladeWatch-fj8c once that had landed, reusing the same tile source the
/// Location screen uses rather than a second one.
class TripDetailScreen extends StatefulWidget {
  final TripDetailController controller;
  final int tripId;
  final TripsConfig? config;
  final VoidCallback onClose;

  /// The trip was deleted on the car (BladeWatch-85ua).
  final VoidCallback onDeleted;

  const TripDetailScreen({
    super.key,
    required this.controller,
    required this.tripId,
    required this.config,
    required this.onClose,
    required this.onDeleted,
  });

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    widget.controller.load(widget.tripId);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('tripDetail.deleteDialog'),
        content: Text(l10n.trips_delete_confirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.action_cancel)),
          FilledButton(
            key: const ValueKey('tripDetail.deleteConfirm'),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.action_delete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    if (await widget.controller.delete(widget.tripId)) {
      widget.onDeleted();
    } else {
      messenger.showSnackBar(SnackBar(content: Text(l10n.trips_delete_failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = widget.controller;

    return Column(
      children: [
        ColoredBox(
          color: theme.colorScheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                TextButton.icon(
                  key: const ValueKey('tripDetail.back'),
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.chevron_left),
                  label: Text(l10n.cd_back),
                ),
                const Spacer(),
                if (c.detail != null)
                  IconButton(
                    key: const ValueKey('tripDetail.delete'),
                    tooltip: l10n.trips_delete_tooltip,
                    icon: const Icon(Icons.delete_outline),
                    color: theme.colorScheme.error,
                    onPressed: _delete,
                  ),
              ],
            ),
          ),
        ),
        Expanded(child: _body(context, l10n, theme, c)),
      ],
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n, ThemeData theme, TripDetailController c) {
    if (c.loading) {
      return HudLoading(key: const ValueKey('tripDetail.loading'), label: l10n.trips_detail_loading);
    }
    if (c.hasError || c.detail == null) {
      return HudErrorState(key: const ValueKey('tripDetail.error'), message: l10n.trips_detail_unavailable);
    }

    final trip = c.detail!;
    final distUnit = widget.config?.distanceUnit ?? 'km';
    final effUnit = widget.config?.efficiencyUnit ?? '';
    final fuelEffUnit = widget.config?.fuelEfficiencyUnit ?? '';

    return ListView(
      key: const ValueKey('tripDetail.loaded'),
      // The page gutter (24 dp), so the detail lines up with the title bars of the other pages.
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      children: [
        Text(
          trip.formattedDateTitle,
          style: hudText(
            20,
            BwHud.of(context).accent,
            lineHeight: 28,
            weight: FontWeight.w700,
            em: 0.05,
            shadows: hudGlow(BwHud.of(context).glowCyan),
          ),
        ),
        Text(trip.formattedTimeRange, style: hudText(12, BwHud.of(context).textSecondary, lineHeight: 16)),
        const SizedBox(height: 12),
        _RouteCard(telemetry: c.telemetry),
        const SizedBox(height: 12),
        _SummaryCard(trip: trip, distanceUnit: distUnit),
        // The EV and HEV driving of this trip, each with only its own figures (BladeWatch-reml.4):
        // EV driving shows kWh and the electricity it cost, HEV driving shows litres and the fuel it
        // cost, and HEV driving shows no kWh at all.
        if (trip.hasEvLeg) ...[
          const SizedBox(height: 12),
          _ModeCard(key: const ValueKey('tripDetail.evCard'), trip: trip, distanceUnit: distUnit, efficiencyUnit: effUnit, hev: false),
        ],
        if (trip.hasHevLeg) ...[
          const SizedBox(height: 12),
          _ModeCard(key: const ValueKey('tripDetail.hevCard'), trip: trip, distanceUnit: distUnit, efficiencyUnit: fuelEffUnit, hev: true),
        ],
        const SizedBox(height: 12),
        _ScoresCard(trip: trip),
      ],
    );
  }
}

/// The trip's route drawn on a map. Ground truth: `TripDetailController.kt`'s
/// `renderRoute()` (line 221) and the map card it builds (line 180) — same
/// MAPNIK tiles, same accent-coloured polyline, same accent start dot and
/// error-coloured end dot, same "fewer than 2 GPS points shows the message and
/// no map" threshold, same padded fit to the route's bounding box.
///
/// Native's map is also pannable inside its ScrollView (it calls
/// `requestDisallowInterceptTouchEvent` on touch); `flutter_map` handles that
/// gesture arena itself, so no equivalent is needed here.
class _RouteCard extends StatelessWidget {
  final List<TelemetryPoint> telemetry;
  const _RouteCard({required this.telemetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final points = tripRoutePoints(telemetry);

    return Card(
      key: const ValueKey('tripDetail.routeCard'),
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 260,
        // Native hides the MapView entirely below 2 points rather than showing
        // an empty world map, and says so in words.
        child: !tripRouteFits(points)
            ? Center(
                key: const ValueKey('tripDetail.route.empty'),
                child: Text(l10n.trip_no_route_data, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              )
            : _RouteMap(points: points),
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  final List<LatLng> points;
  const _RouteMap({required this.points});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final night = theme.brightness == Brightness.dark;

    return FlutterMap(
      key: const ValueKey('tripDetail.route.map'),
      options: MapOptions(
        // Fitting the CAMERA to the route's bounds is what makes the trip
        // visible at all; native does the same with zoomToBoundingBox, and the
        // padding is its increaseByScale(1.4f) equivalent.
        initialCameraFit: CameraFit.bounds(bounds: tripRouteBounds(points), padding: const EdgeInsets.all(28)),
      ),
      children: [
        bwTileLayerFor(night: night),
        PolylineLayer(
          polylines: [Polyline(points: points, strokeWidth: 4, color: BwHud.of(context).accent)],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: points.first,
              width: 18,
              height: 18,
              child: _RouteDot(color: BwHud.of(context).accent),
            ),
            Marker(
              point: points.last,
              width: 18,
              height: 18,
              child: _RouteDot(color: BwHud.of(context).magenta),
            ),
          ],
        ),
        // SimpleAttributionWidget prepends its own "©", so the source text must NOT
        // repeat it — on device this rendered as "© © OpenStreetMap contributors"
        // (BladeWatch-imh6.2).
        const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
      ],
    );
  }
}

/// Native draws these as a filled circle with a white ring
/// (`TripDetailController.dotMarker`), which is what keeps an accent-coloured
/// dot visible against an accent-coloured polyline.
class _RouteDot extends StatelessWidget {
  final Color color;
  const _RouteDot({required this.color});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  final TripDetailData trip;
  final String distanceUnit;
  const _SummaryCard({required this.trip, required this.distanceUnit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final distStr = formatDistance(trip.distanceKm, distanceUnit);
    final avgSpd = formatSpeed(trip.avgSpeedKmh, distanceUnit);
    final maxSpd = formatSpeed(trip.maxSpeedKmh, distanceUnit);
    // With HEV driving the energy cell is the EV segments' kWh; a trip with no electric driving has none
    // to show, and HEV driving never reports kWh (BladeWatch-reml.4).
    final energyStr = trip.energyUsedKwh > 0 ? '${trip.energyUsedKwh.toStringAsFixed(1)} kWh' : '--';
    final costStr = trip.tripCost > 0 && trip.currency.isNotEmpty
        ? Currency.format(trip.tripCost, trip.currency)
        : '--';
    final socStr = '${trip.socStart.toStringAsFixed(0)} → ${trip.socEnd.toStringAsFixed(0)}%';
    final tempStr = trip.extTempC != 0.0 ? '${trip.extTempC.toStringAsFixed(0)}°C' : '--';
    final elevStr = trip.elevationGainM > 0 ? '+${trip.elevationGainM.toStringAsFixed(0)}m' : '--';

    final cells = [
      (l10n.trips_detail_distance, distStr),
      (l10n.trips_detail_duration, trip.formattedDuration),
      (l10n.trips_detail_energy, energyStr),
      (l10n.trips_detail_avg_speed, avgSpd),
      (l10n.trips_detail_max_speed, maxSpd),
      (l10n.trips_detail_soc, socStr),
      (l10n.trips_detail_cost, costStr),
      (l10n.trips_detail_ext_temp, tempStr),
      (l10n.trips_detail_elev_gain, elevStr),
      // PHEV fuel leg. Appended only when the trip actually recorded the fuel counter, so a
      // BEV shows exactly the nine cells it always has rather than three permanent zeroes.
      //
      // The cost cell above stays the TOTAL. These two are its halves and sum to it; without
      // them the driver can see what a trip cost but not which tank the money came out of,
      // which on a car that runs both is the whole question.
      //
      // Not for a trip with the EV/HEV split: its fuel and electricity are shown per mode below, and an
      // EV trip must not show a fuel row at all.
      if (trip.hasFuelData && !trip.hasEnergySplit) ...[
        (l10n.trips_detail_fuel_used, '${trip.litresUsed.toStringAsFixed(1)} L'),
        (l10n.trips_detail_fuel_cost, Currency.format(trip.fuelCost, trip.currency)),
        (l10n.trips_detail_electric_cost, Currency.format(trip.electricCost, trip.currency)),
      ],
    ];

    return Card(
      key: const ValueKey('tripDetail.summaryCard'),
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trips_detail_summary_title, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              children: [
                for (final (label, value) in cells)
                  SizedBox(
                    width: 120,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(value, style: theme.textTheme.titleMedium),
                          Text(label, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One mode's share of a trip: the EV card (distance, kWh, kWh per 100, electricity cost) or the HEV
/// card (distance, litres, litres per 100, fuel cost). The HEV card has no kWh anywhere.
class _ModeCard extends StatelessWidget {
  final TripDetailData trip;
  final String distanceUnit;

  /// This card's own unit choice: the electric one on the EV card, the fuel one on the HEV card.
  final String efficiencyUnit;
  final bool hev;
  const _ModeCard({super.key, required this.trip, required this.distanceUnit, required this.efficiencyUnit, required this.hev});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final miles = distanceUnit == 'mi';
    final economy = efficiencyUnit == 'economy';
    String rate(double? v, String unitLabel) => v == null ? '--' : '${v.toStringAsFixed(1)} $unitLabel';
    String money(double v) => trip.tripCost > 0 || v > 0 ? Currency.format(v, trip.currency) : '--';

    final cells = hev
        ? [
            (l10n.trips_detail_distance, formatDistance(trip.hevKm, distanceUnit)),
            (l10n.trips_detail_fuel_used, '${trip.hevLitres.toStringAsFixed(1)} L'),
            (
              economy ? economyLabel('L', distanceUnit) : (miles ? l10n.trips_detail_l_per_100mi : l10n.trips_detail_l_per_100km),
              rate(efficiency(trip.hevLitres, trip.hevKm, distanceUnit, efficiencyUnit), economy ? economyLabel('L', distanceUnit) : 'L'),
            ),
            (l10n.trips_detail_fuel_cost, money(trip.fuelCost)),
          ]
        : [
            (l10n.trips_detail_distance, formatDistance(trip.evKm, distanceUnit)),
            (l10n.trips_detail_energy, '${trip.evKwh.toStringAsFixed(1)} kWh'),
            (
              economy ? economyLabel('kWh', distanceUnit) : (miles ? l10n.trips_detail_kwh_per_100mi : l10n.trips_detail_kwh_per_100km),
              rate(efficiency(trip.evKwh, trip.evKm, distanceUnit, efficiencyUnit), economy ? economyLabel('kWh', distanceUnit) : 'kWh'),
            ),
            (l10n.trips_detail_electric_cost, money(trip.electricCost)),
          ];

    return Card(
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hev ? l10n.trips_detail_hev_title : l10n.trips_detail_ev_title, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              children: [
                for (final (label, value) in cells)
                  SizedBox(
                    width: 120,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(value, style: theme.textTheme.titleMedium),
                          Text(label, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoresCard extends StatelessWidget {
  final TripDetailData trip;
  const _ScoresCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    Color colorFor(int score) {
      if (score >= 70) return BwHud.of(context).accent;
      if (score >= 40) return BwHud.of(context).warning;
      return BwHud.of(context).magenta;
    }

    final bars = [
      (l10n.trips_dna_anticipation, trip.anticipationScore),
      (l10n.trips_dna_smoothness, trip.smoothnessScore),
      (l10n.trips_dna_speed_discipline, trip.speedDisciplineScore),
      (l10n.trips_dna_efficiency, trip.efficiencyScore),
      (l10n.trips_dna_consistency, trip.consistencyScore),
    ];

    return Card(
      key: const ValueKey('tripDetail.scoresCard'),
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trips_detail_scores_title, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            for (final (label, score) in bars)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(width: 130, child: Text(label, style: theme.textTheme.bodyMedium)),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: score.clamp(0, 100) / 100,
                          minHeight: 8,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          color: colorFor(score),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('$score', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
