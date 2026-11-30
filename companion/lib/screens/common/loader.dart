import 'dart:async';

import 'package:bladewatch_theme/dimens_tokens.dart';
import 'package:bladewatch_theme/hud_theme.dart';
import 'package:bladewatch_theme/hud_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../car/car_page.dart';

/// One fetch from the car and its three states. Most companion screens are "load something,
/// show it, act on it"; this is the loading and failure half of each, written once.
class Loader<T> extends ChangeNotifier {
  Loader(this._fetch);

  final Future<T> Function() _fetch;

  T? value;
  Object? error;
  bool loading = false;
  bool _disposed = false;

  /// A refresh keeps showing the last value while it runs; only a failure with nothing to show
  /// becomes an error screen.
  Future<void> load() async {
    loading = true;
    _notify();
    try {
      value = await _fetch();
      error = null;
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Shows a [Loader]: a spinner until the first value, a retry on failure, [builder] after.
/// Pull to refresh reloads.
class LoaderView<T> extends StatelessWidget {
  const LoaderView({super.key, required this.loader, required this.builder});

  final Loader<T> loader;
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: loader,
        builder: (context, _) {
          final value = loader.value;
          if (value == null) {
            if (loader.error != null && !loader.loading) return LoadError(onRetry: loader.load);
            return const HudLoading();
          }
          return RefreshIndicator(onRefresh: loader.load, child: builder(context, value));
        },
      );
}

/// Owns a set of [Loader]s for a screen's lifetime: loads them on first build, polls the ones
/// asked to, and disposes them.
mixin LoadersState<W extends StatefulWidget> on State<W> {
  final _loaders = <Loader<Object?>>[];
  final _timers = <Timer>[];

  Loader<T> loader<T>(Future<T> Function() fetch, {Duration? poll}) {
    final l = Loader<T>(fetch);
    _loaders.add(l);
    unawaited(l.load());
    if (poll != null) _timers.add(Timer.periodic(poll, (_) => unawaited(l.load())));
    return l;
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    for (final l in _loaders) {
      l.dispose();
    }
    super.dispose();
  }
}

/// How wide a page's content grows in a wide window: past this, lines and rows get too long to
/// read (a 1600-wide window put a row's action a metre from its text). Not a BwDimens token --
/// the car's screen never needed one.
const contentMaxWidth = 960.0;

/// Caps [child] at [contentMaxWidth], centred (BladeWatch-rdtj.56).
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: contentMaxWidth), child: child),
      );
}

/// A page's standard padding and width cap, scrolling. Works on a phone and in a wide window.
/// Spacing is the design language's tokens (docs/ui-ux-design-language.md, BladeWatch-rdtj.56).
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          BwDimens.pagePaddingHorizontal,
          BwDimens.pagePaddingTop,
          BwDimens.pagePaddingHorizontal,
          BwDimens.pagePaddingBottom,
        ),
        children: [
          ContentWidth(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
        ],
      );
}

/// A titled card section: the HUD theme's own card (4 dp, bordered), its title an upper-case accent section label.
class Section extends StatelessWidget {
  const Section({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final hud = BwHud.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: BwDimens.cardGapVertical),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // The action drops under the title when both do not fit on one line (a large text
          // size, a long translation) instead of overflowing (BladeWatch-rdtj.55).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(title.toUpperCase(), style: hudText(12, hud.accent, lineHeight: 16, weight: FontWeight.w700, em: 0.1)),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ]),
      ),
    );
  }
}

/// A label and its value on one line; stacked (label over value) at a large text size, where Space Mono's width
/// would otherwise break a word across lines.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.leading});

  final String label;
  final String value;

  /// Shown before the label (a status dot: it must be real state, HUD rule 5).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final hud = BwHud.of(context);
    final text = Text(label, style: hudText(12, hud.textSecondary, lineHeight: 16, weight: hud.labelWeight, em: 0.05));
    final labelText = leading == null
        ? text
        : Row(mainAxisSize: MainAxisSize.min, children: [leading!, const SizedBox(width: 8), Flexible(child: text)]);
    final valueStyle = hudText(14, hud.textPrimary, lineHeight: 20, weight: FontWeight.w700);
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: stacked
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [labelText, Text(value, style: valueStyle)])
          : Row(children: [
              Expanded(child: labelText),
              const SizedBox(width: 12),
              Flexible(child: Text(value, textAlign: TextAlign.end, style: valueStyle)),
            ]),
    );
  }
}

/// Shows [text] in a snackbar, replacing any still on screen: snackbars queue, so a refusal
/// right after a success would otherwise wait out the first one's four seconds.
void say(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Runs an action against the car and reports the outcome in a snackbar.
Future<bool> act(BuildContext context, Future<void> Function() action, {String? done, String? failed}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (done != null) say(messenger, done);
    return true;
  } catch (_) {
    if (failed != null) say(messenger, failed);
    return false;
  }
}
