import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/trips.pb.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../car/car_page.dart';
import '../../i18n.dart';
import '../../tv.dart';
import '../common/loader.dart';

// Live trip location sharing (BladeWatch-1ux8.9): pairing the car with the owner's share server, and
// sharing the open manual trip's link. The car does every server call itself; the companion only
// sends the address and the code over its session and hands the link to the system share sheet.

/// Hands [text] to the system share sheet. A variable so tests can replace it.
typedef Sharer = Future<void> Function(String text);

/// The share sheet used by [ManualTripShare]; replaced in tests.
Sharer tripSharer = (text) async {
  await SharePlus.instance.share(ShareParams(text: text));
};

/// The owner-facing text for a ShareService error code (proto/bladewatch/v1/share.proto).
String shareErrorText(Tr tr, String code) => tr(switch (code) {
      'invalid_code' => 'share.err_invalid_code',
      'insecure_url' => 'share.err_insecure_url',
      'bad_url' => 'share.err_bad_url',
      'unreachable' => 'share.err_unreachable',
      'unauthorized' => 'share.err_unauthorized',
      'not_paired' => 'share.err_not_paired',
      'no_manual_trip' => 'share.err_no_trip',
      _ => 'share.err_server',
    });

/// Settings > Trip Sharing: pair the car with the owner's share server, or unpair it.
class TripSharingForm extends StatefulWidget {
  const TripSharingForm({super.key});

  @override
  State<TripSharingForm> createState() => _TripSharingFormState();
}

class _TripSharingFormState extends State<TripSharingForm> {
  late final _client = ShareServiceClient(context.session.rpc);
  final _url = TextEditingController();
  final _code = TextEditingController();
  ShareStatus? _status;
  String? _error;
  bool _busy = false;

  bool _loadStarted = false;

  // Not initState: the client reads the session from an inherited widget, which Flutter forbids
  // before initState completes -- the load would always fail and show "unreachable".
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _load();
    }
  }

  @override
  void dispose() {
    _url.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final s = (await _client.getShareStatus(GetShareStatusRequest())).status;
      if (mounted) setState(() => _status = s);
    } catch (_) {
      if (mounted) setState(() => _error = 'unreachable');
    }
  }

  Future<void> _pair() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await _client.pairShareServer(PairShareServerRequest(serverUrl: _url.text.trim(), code: _code.text.trim()));
      if (!mounted) return;
      setState(() {
        _status = r.status;
        if (r.success) {
          _code.clear();
        } else {
          _error = r.error.isEmpty ? 'server_error' : r.error;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'unreachable');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unpair() async {
    final tr = context.tr;
    final url = _status?.serverUrl ?? '';
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(tr('share.unpair_confirm', {'url': url})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('common.cancel'))),
          FilledButton(
            key: const ValueKey('share.unpair.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('share.unpair')),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => _busy = true);
    try {
      final s = (await _client.unpairShareServer(UnpairShareServerRequest())).status;
      if (mounted) setState(() => _status = s);
    } catch (_) {
      if (mounted) setState(() => _error = 'unreachable');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final s = _status;
    final error = _error;
    if (s == null && error == null) return const Center(child: CircularProgressIndicator());
    return PageList(children: [
      Section(title: tr('share.section'), children: [
        Text(tr('share.intro')),
        const SizedBox(height: 16),
        if (s != null && s.paired) ...[
          Text(tr('share.paired_to', {'url': s.serverUrl}), key: const ValueKey('share.paired')),
          const SizedBox(height: 12),
          OutlinedButton(key: const ValueKey('share.unpair'), onPressed: _busy ? null : _unpair, child: Text(tr('share.unpair'))),
        ] else ...[
          TextField(
            key: const ValueKey('share.url'),
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(labelText: tr('share.server_url'), hintText: 'https://share.example.com'),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('share.code'),
            controller: _code,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: tr('share.code'), hintText: 'ABCD-2345'),
          ),
          const SizedBox(height: 12),
          FilledButton(key: const ValueKey('share.pair'), onPressed: _busy ? null : _pair, child: Text(tr('share.pair'))),
        ],
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(shareErrorText(tr, error), key: const ValueKey('share.error'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
      ]),
    ]);
  }
}

/// The dashboard's share controls for the open manual trip: Share location (the system share sheet
/// with the link; a QR on a TV, which has no share sheet), and while sharing Copy and Stop sharing.
/// [onChanged] re-reads the trip status after a start or stop.
class ManualTripShare extends StatefulWidget {
  const ManualTripShare({super.key, required this.status, required this.onChanged});

  final ActiveTripStatus status;
  final Future<void> Function() onChanged;

  @override
  State<ManualTripShare> createState() => _ManualTripShareState();
}

class _ManualTripShareState extends State<ManualTripShare> {
  late final _client = ShareServiceClient(context.session.rpc);
  bool _busy = false;

  Future<void> _share() async {
    final tr = context.tr;
    final messenger = ScaffoldMessenger.of(context);
    final tv = isTv(context);
    var url = widget.status.shareActive ? widget.status.shareUrl : '';
    if (url.isEmpty) {
      setState(() => _busy = true);
      try {
        final r = await _client.startShare(StartShareRequest());
        if (!r.success) {
          say(messenger, shareErrorText(tr, r.error));
          return;
        }
        url = r.url;
        await widget.onChanged();
      } catch (_) {
        say(messenger, shareErrorText(tr, 'unreachable'));
        return;
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }
    if (!mounted) return;
    if (tv) {
      await _showQr(url);
    } else {
      await tripSharer(url);
    }
  }

  Future<void> _showQr(String url) {
    final tr = context.tr;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('share.qrDialog'),
        title: Text(tr('share.dialog_title')),
        // A fixed width: AlertDialog measures its content's intrinsic width, which QrImageView
        // (a LayoutBuilder) cannot answer.
        content: SizedBox(
          width: 340,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(color: Colors.white, padding: const EdgeInsets.all(12), child: QrImageView(data: url, size: 220)),
            const SizedBox(height: 12),
            SelectableText(url, textAlign: TextAlign.center),
          ]),
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('common.close')))],
      ),
    );
  }

  Future<void> _copy() async {
    final tr = context.tr;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: widget.status.shareUrl));
    say(messenger, tr('share.copied'));
  }

  /// Sync now (BladeWatch-1ux8.17): the car uploads everything pending at once.
  Future<void> _sync() async {
    final tr = context.tr;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final r = await _client.syncShare(SyncShareRequest());
      await widget.onChanged();
      say(messenger, r.success ? tr('share.synced') : shareErrorText(tr, r.error));
    } catch (_) {
      say(messenger, shareErrorText(tr, 'unreachable'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    setState(() => _busy = true);
    try {
      await _client.stopShare(StopShareRequest());
      await widget.onChanged();
    } catch (_) {
      // The status poll shows whatever the car holds.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final sharing = widget.status.shareActive;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 8),
      FilledButton.icon(
        key: const ValueKey('dash.share'),
        onPressed: _busy ? null : _share,
        icon: Icon(sharing ? Icons.share_location : Icons.ios_share),
        label: Text(tr(sharing ? 'share.sharing_button' : 'share.share_button')),
      ),
      if (sharing) ...[
        const SizedBox(height: 6),
        Text(tr('share.privacy'), key: const ValueKey('dash.share.privacy')),
        const SizedBox(height: 6),
        OutlinedButton(key: const ValueKey('dash.share.sync'), onPressed: _busy ? null : _sync, child: Text(tr('share.sync'))),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: OutlinedButton(key: const ValueKey('dash.share.copy'), onPressed: _copy, child: Text(tr('share.copy')))),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(key: const ValueKey('dash.share.stop'), onPressed: _busy ? null : _stop, child: Text(tr('share.stop'))),
          ),
        ]),
      ],
    ]);
  }
}
