import 'dart:async';

import 'package:flutter/foundation.dart';

/// Drives a [CcGlassNavigationBar]: whether it shows every item or only the
/// selected one, and whether it is on screen at all.
///
/// The bar starts collapsed, so the first frame carries one item instead of a
/// full bar. Once the screens behind it are ready, [reveal] opens it for
/// [revealHold] and closes it again; [expand] opens it for good, which is what
/// a tap on the selected item does.
///
/// ```dart
/// final bar = CcGlassNavigationController();
/// // ... once the first screen is loaded:
/// bar.reveal();
/// ```
class CcGlassNavigationController extends ChangeNotifier {
  CcGlassNavigationController({this.revealHold = const Duration(seconds: 3)});

  /// How long [reveal] keeps the bar open before closing it again.
  final Duration revealHold;

  bool _hasExpanded = false;
  bool _hasPinned = false;
  bool _hasHidden = false;
  bool _hasHeldHidden = false;
  Timer? _holdTimer;

  /// True while every item is shown; false while only the selected one is.
  bool get hasExpanded => _hasExpanded;

  /// True once the user opened the bar themselves, which turns the automatic
  /// close off for the rest of the session.
  bool get hasPinned => _hasPinned;

  /// True while the bar is off screen: swiped away by the user, or held there
  /// by [holdHidden].
  bool get hasHidden => _hasHidden;

  /// True between [holdHidden] and [releaseHidden].
  bool get hasHeldHidden => _hasHeldHidden;

  /// Opens the bar for [revealHold], then closes it — unless the user has
  /// opened it themselves ([hasPinned]), in which case it stays open.
  void reveal() {
    if (_hasPinned) return;
    _holdTimer?.cancel();
    _set(hasExpanded: true);
    _holdTimer = Timer(revealHold, () {
      if (!_hasPinned) _set(hasExpanded: false);
    });
  }

  /// Opens the bar. [hasPinned] keeps it open: the automatic close of [reveal]
  /// no longer applies.
  void expand({bool hasPinned = true}) {
    _holdTimer?.cancel();
    if (hasPinned) _hasPinned = true;
    _set(hasExpanded: true, hasHidden: false);
  }

  /// Closes the bar back to the selected item alone.
  void collapse() {
    _holdTimer?.cancel();
    _set(hasExpanded: false);
  }

  /// Opens the bar if it is closed, closes it if it is open.
  void toggle() => _hasExpanded ? collapse() : expand();

  /// Takes the bar off screen (a swipe down).
  void hide() {
    _holdTimer?.cancel();
    _set(hasHidden: true);
  }

  /// Brings the bar back (a swipe up, or a scroll towards the top).
  void show() => _set(hasHidden: false);

  /// Takes the bar off screen and keeps it there: a swipe up or a scroll
  /// towards the top ([show]) cannot bring it back until [releaseHidden].
  /// For a task that needs the whole screen, such as a voice dictation.
  void holdHidden() {
    _holdTimer?.cancel();
    _hasHeldHidden = true;
    _set(hasHidden: true);
  }

  /// Ends [holdHidden] and brings the bar back.
  void releaseHidden() {
    _hasHeldHidden = false;
    _set(hasHidden: false);
  }

  void _set({bool? hasExpanded, bool? hasHidden}) {
    final nextExpanded = hasExpanded ?? _hasExpanded;
    final nextHidden = _hasHeldHidden ? true : (hasHidden ?? _hasHidden);
    if (nextExpanded == _hasExpanded && nextHidden == _hasHidden) return;
    _hasExpanded = nextExpanded;
    _hasHidden = nextHidden;
    notifyListeners();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }
}
