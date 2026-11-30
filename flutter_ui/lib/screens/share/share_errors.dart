import '../../gen/l10n/app_localizations.dart';

/// The owner-facing text for a ShareService error code (proto/bladewatch/v1/share.proto).
String shareErrorText(AppLocalizations l10n, String code) => switch (code) {
      'invalid_code' => l10n.share_err_invalid_code,
      'insecure_url' => l10n.share_err_insecure_url,
      'bad_url' => l10n.share_err_bad_url,
      'unreachable' => l10n.share_err_unreachable,
      'unauthorized' => l10n.share_err_unauthorized,
      'not_paired' => l10n.share_err_not_paired,
      'no_manual_trip' => l10n.share_err_no_trip,
      _ => l10n.share_err_server,
    };
