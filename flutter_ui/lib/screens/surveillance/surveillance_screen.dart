import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../gen/l10n/app_localizations.dart';
import '../../theme/hud_theme.dart';
import '../../widgets/storage_limit.dart';
import 'surveillance_controller.dart';
import 'surveillance_models.dart';
import '../../widgets/bw_choice_chip.dart';
import '../../widgets/hud_widgets.dart';
import '../settings/settings_recording_models.dart' show StorageLimitImpact, StorageLimitImpactStatus;

/// Ground truth: `SurveillanceSettingsController.kt` — General/Detection/
/// Recording/Storage/Advanced tabs. Tab selection is pure UI state (kept in
/// this widget, not the controller), matching `SettingsRecordingScreen`'s
/// identical split.
///
/// Mounted from BOTH of this screen's native entry points (standalone
/// `BwRoutes.surveillance` and the Settings sub-rail's Surveillance row) —
/// each site constructs its own controller instance, matching how native's
/// two fragments each construct their own `SurveillanceSettingsController`.
class SurveillanceSettingsScreen extends StatefulWidget {
  final SurveillanceSettingsController controller;

  /// Draws the page's own title bar: for the standalone route (`BwRoutes.surveillance`). Inside the
  /// Settings hub the hub's pane title is the header, so it stays off.
  final bool showTitleBar;

  const SurveillanceSettingsScreen({super.key, required this.controller, this.showTitleBar = false});

  @override
  State<SurveillanceSettingsScreen> createState() => _SurveillanceSettingsScreenState();
}

class _SurveillanceSettingsScreenState extends State<SurveillanceSettingsScreen> {
  SurveillanceSettingsTab _tab = SurveillanceSettingsTab.general;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    widget.controller.load();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = widget.controller;

    // BladeWatch-htel: tab bar BELOW the content, matching native
    // (SurveillanceSettingsController.buildView adds it last) and the
    // Trips screen's existing bottom tab row.
    return Column(
      children: [
        if (widget.showTitleBar)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: HudTitleBar(title: l10n.settings_section_surveillance.toUpperCase()),
          ),
        Expanded(
          child: c.loading
              ? const HudLoading()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: switch (_tab) {
                    SurveillanceSettingsTab.general => _generalTab(l10n, theme, c),
                    SurveillanceSettingsTab.detection => _detectionTab(l10n, theme, c),
                    SurveillanceSettingsTab.recording => _recordingTab(l10n, theme, c),
                    SurveillanceSettingsTab.storage => _storageTab(l10n, theme, c),
                    SurveillanceSettingsTab.advanced => _advancedTab(l10n, theme, c),
                  },
                ),
        ),
        // Ruled off the content, like the Trips tab bar.
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainer,
            border: Border(top: BorderSide(color: BwHud.of(context).cardDivider)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
            children: [
              for (final tab in SurveillanceSettingsTab.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: BwChoiceChip(
                      key: ValueKey('surveillance.tab.${tab.name}'),
                      label: Text(_tabLabel(l10n, tab)),
                      selected: _tab == tab,
                      onSelected: (_) => setState(() => _tab = tab),
                    ),
                  ),
                ),
            ],
          ),
          ),
        ),
      ],
    );
  }

  String _tabLabel(AppLocalizations l10n, SurveillanceSettingsTab tab) => switch (tab) {
        SurveillanceSettingsTab.general => l10n.surveillance_tab_general,
        SurveillanceSettingsTab.detection => l10n.surveillance_tab_detection,
        SurveillanceSettingsTab.recording => l10n.surveillance_tab_recording,
        SurveillanceSettingsTab.storage => l10n.surveillance_tab_storage,
        SurveillanceSettingsTab.advanced => l10n.surveillance_tab_advanced,
      };

  // ─────────────────────────── GENERAL ─────────────────────────────────

  List<Widget> _generalTab(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) {
    final status = c.status;
    return [
      HudSectionLabel(l10n.surveillance_general_title),
      const SizedBox(height: 12),
      SwitchListTile(
        key: const ValueKey('surveillance.enable'),
        title: Text(l10n.surveillance_general_enable),
        value: c.editEnabled,
        onChanged: (v) => c.toggleSurveillance(v),
      ),
      // BladeWatch-gyg1.2: a persistent, non-blocking note -- not a dialog to dismiss --
      // shown whenever sentry is armed. The contention note is the opposite: it must
      // stay ABSENT except while genuinely true, or it becomes ignorable noise.
      if (c.editEnabled)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(l10n.surveillance_general_battery_warning, style: theme.textTheme.bodySmall),
        ),
      if (status?.cameraYielded == true)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(l10n.surveillance_general_camera_contention_warning, style: theme.textTheme.bodySmall),
        ),
      ListTile(
        title: Text(l10n.surveillance_general_status),
        trailing: Text(status?.isRunning == true ? l10n.surveillance_general_status_running : l10n.surveillance_general_status_idle),
      ),
      ListTile(title: Text(l10n.surveillance_general_events_today), trailing: Text('${status?.eventsToday ?? 0}')),
    ];
  }

  // ─────────────────────────── DETECTION ───────────────────────────────

  List<Widget> _detectionTab(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) => [
        ..._safeLocationsSection(l10n, theme, c),
        const SizedBox(height: 16),
        HudSectionLabel(l10n.surveillance_detection_title),
        const SizedBox(height: 12),
        Text(l10n.surveillance_detection_preset_label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final preset in kEnvironmentPresets)
              BwChoiceChip(
                key: ValueKey('surveillance.preset.$preset'),
                label: Text(_presetLabel(l10n, preset)),
                selected: c.editPreset == preset,
                onSelected: (_) => c.selectPreset(preset),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.surveillance_detection_sensitivity_label(c.editSensitivity), style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final level in [1, 2, 3, 4, 5])
              BwChoiceChip(
                key: ValueKey('surveillance.sensitivity.$level'),
                label: Text('$level'),
                selected: c.editSensitivity == level,
                onSelected: (_) => c.selectSensitivity(level),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.surveillance_detection_objects_label, style: theme.textTheme.labelMedium),
        SwitchListTile(
          key: const ValueKey('surveillance.detect.person'),
          title: Text(l10n.surveillance_detection_object_person),
          value: c.editDetectPerson,
          onChanged: c.setDetectPerson,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.detect.car'),
          title: Text(l10n.surveillance_detection_object_car),
          value: c.editDetectCar,
          onChanged: c.setDetectCar,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.detect.bike'),
          title: Text(l10n.surveillance_detection_object_bike),
          value: c.editDetectBike,
          onChanged: c.setDetectBike,
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 16),
        _applyButton(l10n, c, SurveillanceSettingsTab.detection),
      ];

  String _presetLabel(AppLocalizations l10n, String preset) => switch (preset) {
        'OUTDOOR' => l10n.surveillance_preset_outdoor,
        'GARAGE' => l10n.surveillance_preset_garage,
        'STREET' => l10n.surveillance_preset_street,
        _ => l10n.surveillance_preset_custom,
      };

  List<Widget> _safeLocationsSection(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) {
    final hud = BwHud.of(context);
    final hasGpsFix = c.currentLat != 0 || c.currentLng != 0;
    final showMap = hasGpsFix || c.safeZones.isNotEmpty;
    return [
      HudSectionLabel(l10n.surveillance_safe_locations_title),
      Text(l10n.surveillance_safe_locations_subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 8),
      SwitchListTile(
        key: const ValueKey('surveillance.safeLocations.enable'),
        title: Text(l10n.surveillance_safe_locations_enable),
        value: c.safeLocFeatureEnabled,
        onChanged: (v) => c.toggleSafeLocations(v),
      ),
      if (showMap) ...[
        SizedBox(
          key: const ValueKey('surveillance.safeLocations.map'),
          height: 200,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(hasGpsFix ? c.currentLat : (c.safeZones.firstOrNull?.lat ?? 0), hasGpsFix ? c.currentLng : (c.safeZones.firstOrNull?.lng ?? 0)),
              initialZoom: 15,
            ),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'net.bladewatch.incarapp'),
              MarkerLayer(markers: [
                for (final zone in c.safeZones)
                  Marker(point: LatLng(zone.lat, zone.lng), child: Icon(Icons.shield, color: hud.accent)),
                if (hasGpsFix) Marker(point: LatLng(c.currentLat, c.currentLng), child: Icon(Icons.my_location, color: hud.magenta)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
      if (c.safeZones.isNotEmpty)
        for (final zone in c.safeZones)
          ListTile(
            key: ValueKey('surveillance.safeLocations.zone.${zone.id}'),
            title: Text(l10n.surveillance_safe_locations_zone_label(zone.name, zone.radiusM)),
            trailing: IconButton(
              key: ValueKey('surveillance.safeLocations.zone.delete.${zone.id}'),
              tooltip: l10n.cd_delete,
              icon: const Icon(Icons.close),
              onPressed: () => c.deleteSafeZone(zone.id),
            ),
          )
      else
        Text(l10n.surveillance_safe_locations_empty, style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      if (hasGpsFix)
        OutlinedButton(
          key: const ValueKey('surveillance.safeLocations.addCurrent'),
          onPressed: c.addSafeZoneAtCurrentLocation,
          child: Text(l10n.surveillance_safe_locations_add_current),
        )
      else
        Text(l10n.surveillance_safe_locations_no_gps, style: theme.textTheme.bodySmall),
    ];
  }

  // ─────────────────────────── RECORDING ────────────────────────────────

  List<Widget> _recordingTab(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) => [
        HudSectionLabel(l10n.surveillance_recording_title),
        const SizedBox(height: 12),
        Text(l10n.surveillance_recording_pre_label(c.editPreRecord), style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final seconds in kPreRecordOptionsSeconds)
              BwChoiceChip(
                key: ValueKey('surveillance.preRecord.$seconds'),
                label: Text(l10n.surveillance_seconds_value(seconds)),
                selected: c.editPreRecord == seconds,
                onSelected: (_) => c.selectPreRecord(seconds),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.surveillance_recording_post_label(c.editPostRecord), style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final seconds in kPostRecordOptionsSeconds)
              BwChoiceChip(
                key: ValueKey('surveillance.postRecord.$seconds'),
                label: Text(l10n.surveillance_seconds_value(seconds)),
                selected: c.editPostRecord == seconds,
                onSelected: (_) => c.selectPostRecord(seconds),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _applyButton(l10n, c, SurveillanceSettingsTab.recording),
      ];

  // ─────────────────────────── STORAGE ─────────────────────────────────

  List<Widget> _storageTab(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) {
    final storage = c.storageSettings;
    final sdAvailable = storage?.sdCardAvailable ?? false;
    return [
      HudSectionLabel(l10n.surveillance_storage_title),
      const SizedBox(height: 12),
      Text(l10n.surveillance_storage_location_label, style: theme.textTheme.labelMedium),
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        children: [
          BwChoiceChip(
            key: const ValueKey('surveillance.storage.internal'),
            label: Text(l10n.surveillance_storage_internal),
            selected: c.editStorageType == 'INTERNAL',
            onSelected: (_) => c.selectStorageType('INTERNAL'),
          ),
          BwChoiceChip(
            key: const ValueKey('surveillance.storage.sdCard'),
            label: Text(sdAvailable ? l10n.surveillance_storage_sd_card : l10n.surveillance_storage_sd_card_na),
            selected: c.editStorageType == 'SD_CARD',
            onSelected: sdAvailable ? (_) => c.selectStorageType('SD_CARD') : null,
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(l10n.surveillance_storage_limit_label, style: theme.textTheme.labelMedium),
      // See the Recording tab's matching comment (BladeWatch-htel).
      Text(formatStorageMb(c.editStorageLimitMb), style: theme.textTheme.bodyMedium),
      Slider(
        key: const ValueKey('surveillance.storage.limitSlider'),
        min: c.storageLimitMinMb.toDouble(),
        max: c.storageLimitMaxMb.toDouble(),
        divisions: storageSliderDivisions(c.storageLimitMinMb, c.storageLimitMaxMb),
        value: c.editStorageLimitMb.toDouble().clamp(c.storageLimitMinMb.toDouble(), c.storageLimitMaxMb.toDouble()),
        onChanged: (v) => c.setStorageLimitMb(v.round()),
      ),
      const SizedBox(height: 8),
      if (storage != null) ...[
        // See the Recording tab's matching rows (BladeWatch-3118).
        ListTile(
          title: Text(l10n.surveillance_storage_usage_label),
          trailing: Text(l10n.surveillance_storage_usage(
              '${(storage.surveillanceSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB', '${storage.limitMb} MB')),
        ),
        ListTile(
          title: Text(l10n.surveillance_storage_files_label),
          trailing: Text(l10n.surveillance_storage_files(storage.surveillanceCount)),
        ),
        if (storage.path.isNotEmpty)
          ListTile(
            title: Text(l10n.surveillance_storage_path_label),
            trailing: bwPathValue(storage.path),
          ),
      ],
      const SizedBox(height: 16),
      _applyButton(l10n, c, SurveillanceSettingsTab.storage),
      if (sdAvailable) ...[
        const SizedBox(height: 16),
        _FormatDriveCard(l10n: l10n, theme: theme, controller: c),
      ],
      const SizedBox(height: 16),
      _SyncCatalogCard(l10n: l10n, theme: theme, controller: c),
    ];
  }

  // ─────────────────────────── ADVANCED ─────────────────────────────────

  List<Widget> _advancedTab(AppLocalizations l10n, ThemeData theme, SurveillanceSettingsController c) => [
        HudSectionLabel(l10n.surveillance_advanced_camera_title),
        SwitchListTile(
          key: const ValueKey('surveillance.camera.front'),
          title: Text(l10n.surveillance_advanced_camera_front),
          value: c.editCameraFront,
          onChanged: c.setCameraFront,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.camera.right'),
          title: Text(l10n.surveillance_advanced_camera_right),
          value: c.editCameraRight,
          onChanged: c.setCameraRight,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.camera.rear'),
          title: Text(l10n.surveillance_advanced_camera_rear),
          value: c.editCameraRear,
          onChanged: c.setCameraRear,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.camera.left'),
          title: Text(l10n.surveillance_advanced_camera_left),
          value: c.editCameraLeft,
          onChanged: c.setCameraLeft,
        ),
        const SizedBox(height: 16),
        HudSectionLabel(l10n.surveillance_advanced_ai_title),
        SwitchListTile(
          key: const ValueKey('surveillance.ai.enabled'),
          title: Text(l10n.surveillance_advanced_ai_detection),
          value: c.editAiEnabled,
          onChanged: c.setAiEnabled,
        ),
        SwitchListTile(
          key: const ValueKey('surveillance.night.enabled'),
          title: Text(l10n.surveillance_advanced_night_mode),
          value: c.editNightMode,
          onChanged: c.setNightMode,
        ),
        const SizedBox(height: 8),
        Text(l10n.surveillance_advanced_deterrent_label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final action in kDeterrentActions)
              BwChoiceChip(
                key: ValueKey('surveillance.deterrent.$action'),
                label: Text(_deterrentLabel(l10n, action)),
                selected: c.editDeterrent == action,
                onSelected: (_) => c.selectDeterrent(action),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _applyButton(l10n, c, SurveillanceSettingsTab.advanced),
      ];

  String _deterrentLabel(AppLocalizations l10n, String action) => switch (action) {
        'horn' => l10n.surveillance_deterrent_horn,
        'flash' => l10n.surveillance_deterrent_flash,
        _ => l10n.surveillance_deterrent_silent,
      };

  Widget _applyButton(AppLocalizations l10n, SurveillanceSettingsController c, SurveillanceSettingsTab tab) => FilledButton(
        key: ValueKey('surveillance.apply.${tab.name}'),
        onPressed: () async {
          if (tab == SurveillanceSettingsTab.storage) {
            await _applyStorage(l10n, c);
            return;
          }
          final result = await c.applyChanges(tab);
          if (!mounted) return;
          if (!result.ok) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? l10n.surveillance_apply_failed)));
          }
        },
        child: Text(l10n.surveillance_apply_button),
      );

  /// BladeWatch-gyg1.6: the Surveillance Storage tab's own version of
  /// SettingsRecordingScreen._applyStorage/_confirmStorageLimitChange (BladeWatch-gyg1.4).
  /// Preview the real impact first; only apply once the owner has seen and confirmed it (or
  /// there is nothing to confirm). Cancelling must leave SetStorageSettings uncalled.
  Future<void> _applyStorage(AppLocalizations l10n, SurveillanceSettingsController c) async {
    final impact = await c.previewStorageLimitImpact();
    // See SettingsRecordingScreen._applyStorage: leaving the screen while the preview RPC is
    // in flight would otherwise reach showDialog with a defunct State.context.
    if (!mounted) return;
    if (impact != null) {
      final confirmed = await _confirmStorageLimitChange(l10n, impact);
      if (confirmed != true) return;
      if (!mounted) return;
    }
    final result = await c.applyChanges(SurveillanceSettingsTab.storage);
    if (!mounted) return;
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? l10n.surveillance_apply_failed)));
    }
  }

  Future<bool?> _confirmStorageLimitChange(AppLocalizations l10n, StorageLimitImpact impact) {
    final known = impact.status == StorageLimitImpactStatus.known;
    return showHudDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('surveillance.storageConfirm.dialog'),
        title: Text(known ? l10n.settings_recording_storage_confirm_title : l10n.settings_recording_storage_confirm_unknown_title),
        content: Text(known
            ? l10n.settings_recording_storage_confirm_message(
                impact.fileCount, formatStorageMb((impact.totalBytes / (1024 * 1024)).round()))
            : l10n.settings_recording_storage_confirm_unknown_message),
        actions: [
          TextButton(
              key: const ValueKey('surveillance.storageConfirm.cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.action_cancel)),
          FilledButton(
              key: const ValueKey('surveillance.storageConfirm.confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.dialog_delete)),
        ],
      ),
    );
  }
}

class _FormatDriveCard extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;
  final SurveillanceSettingsController controller;

  const _FormatDriveCard({required this.l10n, required this.theme, required this.controller});

  @override
  Widget build(BuildContext context) {
    final state = controller.formatState;
    return Card(
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(side: BorderSide(color: theme.colorScheme.error), borderRadius: BorderRadius.circular(BwHud.radiusSmall)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.surveillance_format_title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l10n.surveillance_format_warning, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            switch (state.state) {
              FormatDriveState.idle => OutlinedButton(
                  key: const ValueKey('surveillance.format.start'),
                  onPressed: controller.startFormat,
                  child: Text(l10n.surveillance_format_button),
                ),
              FormatDriveState.confirming => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      key: const ValueKey('surveillance.format.confirm'),
                      style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
                      onPressed: controller.confirmFormat,
                      child: Text(l10n.surveillance_format_confirm),
                    ),
                    TextButton(
                        key: const ValueKey('surveillance.format.cancel'), onPressed: controller.cancelFormat, child: Text(l10n.action_cancel)),
                  ],
                ),
              FormatDriveState.running => Text(l10n.surveillance_format_running),
              FormatDriveState.succeeded || FormatDriveState.failed => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.message ?? '', key: const ValueKey('surveillance.format.result')),
                    TextButton(
                        key: const ValueKey('surveillance.format.dismiss'),
                        onPressed: controller.dismissFormatResult,
                        child: Text(l10n.surveillance_dismiss)),
                  ],
                ),
            },
          ],
        ),
      ),
    );
  }
}

class _SyncCatalogCard extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;
  final SurveillanceSettingsController controller;

  const _SyncCatalogCard({required this.l10n, required this.theme, required this.controller});

  @override
  Widget build(BuildContext context) {
    final state = controller.syncState;
    return Card(
      color: theme.colorScheme.surfaceContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.surveillance_sync_title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l10n.surveillance_sync_description, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            switch (state.state) {
              SyncDriveState.idle => OutlinedButton(
                  key: const ValueKey('surveillance.sync.start'), onPressed: controller.startSync, child: Text(l10n.surveillance_sync_button)),
              SyncDriveState.running => Text(l10n.surveillance_sync_running),
              SyncDriveState.succeeded || SyncDriveState.failed => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.message ?? '', key: const ValueKey('surveillance.sync.result')),
                    TextButton(
                        key: const ValueKey('surveillance.sync.dismiss'),
                        onPressed: controller.dismissSyncResult,
                        child: Text(l10n.surveillance_dismiss)),
                  ],
                ),
            },
          ],
        ),
      ),
    );
  }
}
