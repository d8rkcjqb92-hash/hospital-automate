import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Knows whether a dialog or bottom sheet is open over the current page.
/// They open inside the shell, below its floating button, so the shell hides
/// the button meanwhile: it would otherwise cover their Save button.
class ModalTracker extends NavigatorObserver {
  final ValueNotifier<bool> _isOpen = ValueNotifier(false);
  final Set<Route<dynamic>> _modals = {};

  ValueListenable<bool> get isOpen => _isOpen;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) _remove(oldRoute);
    if (newRoute != null) _add(newRoute);
  }

  void _add(Route<dynamic> route) {
    if (route is PopupRoute && _modals.add(route)) _publish();
  }

  void _remove(Route<dynamic> route) {
    if (_modals.remove(route)) _publish();
  }

  /// After the frame: changing page can close a sheet while widgets build.
  void _publish() => WidgetsBinding.instance
    ..addPostFrameCallback((_) => _isOpen.value = _modals.isNotEmpty)
    ..scheduleFrame();
}
