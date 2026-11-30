import 'package:material_ui/material_ui.dart';

import '../../gen/l10n/app_localizations.dart';
import '../share/share_errors.dart';
import 'settings_share_controller.dart';

/// Settings > Trip Sharing (BladeWatch-1ux8.8): pair with the owner's share server, or unpair.
class SettingsShareScreen extends StatefulWidget {
  final SettingsShareController controller;

  const SettingsShareScreen({super.key, required this.controller});

  @override
  State<SettingsShareScreen> createState() => _SettingsShareScreenState();
}

class _SettingsShareScreenState extends State<SettingsShareScreen> {
  final _url = TextEditingController();
  final _code = TextEditingController();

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
    _url.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    if (await widget.controller.pair(_url.text, _code.text)) _code.clear();
  }

  Future<void> _unpair(String url) async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.share_unpair_confirm(url)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.action_cancel)),
          FilledButton(
            key: const ValueKey('share.unpair.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.share_unpair),
          ),
        ],
      ),
    );
    if (yes == true) await widget.controller.unpair();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = widget.controller;
    if (c.loading) return const Center(child: CircularProgressIndicator());
    final s = c.status;
    final error = c.error;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.surfaceContainer,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.share_intro, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                if (s.paired) ...[
                  Text(l10n.share_paired_to(s.serverUrl), key: const ValueKey('share.paired'), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: const ValueKey('share.unpair'),
                    onPressed: c.busy ? null : () => _unpair(s.serverUrl),
                    child: Text(l10n.share_unpair),
                  ),
                ] else ...[
                  TextField(
                    key: const ValueKey('share.url'),
                    controller: _url,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(labelText: l10n.share_server_url, hintText: 'https://share.example.com'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('share.code'),
                    controller: _code,
                    autocorrect: false,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(labelText: l10n.share_code, hintText: 'ABCD-2345'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const ValueKey('share.pair'),
                    onPressed: c.busy ? null : _pair,
                    child: Text(l10n.share_pair),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(shareErrorText(l10n, error), key: const ValueKey('share.error'), style: TextStyle(color: theme.colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
