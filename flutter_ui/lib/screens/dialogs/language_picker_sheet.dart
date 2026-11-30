import 'package:material_ui/material_ui.dart';

import '../../gen/l10n/app_localizations.dart';
import '../../shell/locale_controller.dart';
import '../../theme/hud_theme.dart';
import '../../widgets/hud_widgets.dart';

/// Native-script display name for each supported tag — ground truth:
/// `LanguagePickerDialog.NATIVE_NAMES`. Deliberately not an ARB catalog: a
/// language's own name in its own script does not change depending on which
/// language the picker itself is currently displayed in (native makes the
/// exact same choice, hardcoding this map rather than localizing it).
const Map<String, String> kLocaleNativeNames = {
  'en': 'English',
  'zh-CN': '简体中文',
  'zh-TW': '繁體中文',
  'pt-BR': 'Português (Brasil)',
  'es': 'Español',
  'de': 'Deutsch',
  'fr': 'Français',
  'it': 'Italiano',
  'nb': 'Norsk bokmål',
  'nl': 'Nederlands',
  'ja': '日本語',
  'ko': '한국어',
  'th': 'ไทย',
  'vi': 'Tiếng Việt',
  'hi': 'हिन्दी',
  'tr': 'Türkçe',
  'ru': 'Русский',
};

/// Opens the language picker as a modal bottom sheet — ground truth:
/// `LanguagePickerDialog.show()`'s `BottomSheetDialog`. Both of the shell's
/// entry points (the toolbar/rail language button and Settings → Appearance's
/// language row) call this the same way native calls the same dialog from
/// multiple places.
Future<void> showLanguagePickerSheet(BuildContext context, LocaleController controller) {
  return showHudSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => LanguagePickerSheet(controller: controller),
  );
}


/// Apply a language and, if it could not be persisted, say so.
///
/// BladeWatch-vcur: the old store wrote to a directory the app UID cannot
/// create, so the choice silently reverted on the next launch. Applying and
/// then going quiet is exactly what hid that, so a failed write is surfaced.
Future<void> _selectAndReport(BuildContext context, LocaleController controller, String tag) async {
  // Resolve both the messenger and the message BEFORE awaiting: the sheet is
  // popped straight away, so its BuildContext must not be touched afterwards.
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = AppLocalizations.of(context)!.language_not_saved;
  Navigator.of(context).pop();
  await controller.select(tag);
  if (controller.lastPersistSucceeded || messenger == null) return;
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

class LanguagePickerSheet extends StatelessWidget {
  final LocaleController controller;

  const LanguagePickerSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hud = BwHud.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(width: 32, height: 4, decoration: BoxDecoration(color: hud.panelBorderStrong, borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.language_picker_title.toUpperCase(),
                          style: hudText(20, hud.accent, lineHeight: 28, weight: FontWeight.w700, em: 0.05, shadows: hudGlow(hud.glowCyan)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.language_picker_subtitle_fmt(kSupportedLocaleTags.length),
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('languagePicker.close'),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.cd_close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _Row(
                    isCurrent: controller.isAuto,
                    title: l10n.language_auto_title,
                    subtitle: l10n.language_auto_subtitle(kLocaleNativeNames[_systemNameKey(context)] ?? 'English'),
                    tag: null,
                    onTap: () => _selectAndReport(context, controller, kAutoLocaleTag),
                  ),
                  for (final tag in kSupportedLocaleTags)
                    _Row(
                      isCurrent: !controller.isAuto && controller.rawTag == tag,
                      title: kLocaleNativeNames[tag] ?? tag,
                      subtitle: null,
                      tag: tag,
                      onTap: () => _selectAndReport(context, controller, tag),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Best-effort supported tag for the platform's current locale, purely to
  /// label the Auto row's subtitle (e.g. "Follow system · English") — native
  /// resolves this the same way `LocaleManager.get()` does when no explicit
  /// pick has been made. Falls back to English on no match, same as native's
  /// own `DEFAULT_LANG`.
  String _systemNameKey(BuildContext context) {
    final platformLocale = View.of(context).platformDispatcher.locale;
    final withRegion = platformLocale.countryCode != null ? '${platformLocale.languageCode}-${platformLocale.countryCode}' : null;
    if (withRegion != null && kSupportedLocaleTags.contains(withRegion)) return withRegion;
    if (kSupportedLocaleTags.contains(platformLocale.languageCode)) return platformLocale.languageCode;
    return 'en';
  }
}

class _Row extends StatelessWidget {
  final bool isCurrent;
  final String title;
  final String? subtitle;
  final String? tag;
  final VoidCallback onTap;

  const _Row({required this.isCurrent, required this.title, required this.subtitle, required this.tag, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hud = BwHud.of(context);
    return ListTile(
      key: ValueKey('languagePicker.row.${tag ?? 'auto'}'),
      selected: isCurrent,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tag != null) ...[
            Text(tag!, style: hudText(10, hud.tileLabel, lineHeight: 15, weight: hud.labelWeight, em: 0.05)),
            const SizedBox(width: 12),
          ],
          Icon(Icons.check, color: isCurrent ? hud.accent : Colors.transparent, size: 20),
        ],
      ),
      onTap: onTap,
    );
  }
}
