import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:material_ui/material_ui.dart';

import '../../shell/disposed_safe_notifier.dart';

/// Settings > Trip Sharing (BladeWatch-1ux8.8): pairing the car with the owner's share server.
/// The car makes the server calls itself; this sends the address and the code and shows the result.
/// [error] is a ShareService error code (see share_errors.dart), null when there is none.
class SettingsShareController extends ChangeNotifier with DisposedSafeNotifier {
  SettingsShareController({required this._service});

  final ShareServiceClient _service;

  bool _loading = true;
  bool get loading => _loading;

  ShareStatus _status = ShareStatus();
  ShareStatus get status => _status;

  bool _busy = false;
  bool get busy => _busy;

  String? _error;
  String? get error => _error;

  Future<void> load() async {
    try {
      _status = (await _service.getShareStatus(GetShareStatusRequest())).status;
    } catch (_) {
      _error = 'unreachable';
    }
    _loading = false;
    notifyListeners();
  }

  /// Pair with the server at [serverUrl] using the admin page's [code]. True on success.
  Future<bool> pair(String serverUrl, String code) async {
    if (_busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _service.pairShareServer(PairShareServerRequest(serverUrl: serverUrl.trim(), code: code.trim()));
      _status = r.status;
      if (!r.success) _error = r.error.isEmpty ? 'server_error' : r.error;
      return r.success;
    } catch (_) {
      _error = 'unreachable';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> unpair() async {
    if (_busy) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _status = (await _service.unpairShareServer(UnpairShareServerRequest())).status;
    } catch (_) {
      _error = 'unreachable';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
