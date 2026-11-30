import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'gen/l10n/app_localizations.dart';

/// The app's localization delegates. Use this, never the generated list on [AppLocalizations]
/// (BladeWatch-ldhl).
///
/// Material and Cupertino moved out of the Flutter SDK in 3.47, and Flutter 3.50.1's gen-l10n still
/// lists the SDK's deprecated delegates. Those provide the SDK's own MaterialLocalizations, which
/// material_ui's MaterialApp does not look up, so every locale but English lost Material's own
/// strings ("locale ja is not supported by all of its localization delegates").
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];
