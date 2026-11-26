import 'package:flutter/foundation.dart';

/// Controls the overlay owned by an `AdaptiveOverlayBuilder`.
///
/// Instances are created by the builder and passed to its `child` and
/// `overlay` callbacks. Do not create or dispose a controller yourself.
///
/// The controller notifies its listeners whenever [isOpen] changes, so it
/// can be used to drive visual state on the anchor:
///
/// ```dart
/// AnimatedRotation(
///   turns: controller.isOpen ? 0.5 : 0,
///   duration: const Duration(milliseconds: 200),
///   child: const Icon(Icons.expand_more),
/// )
/// ```
class OverlayController extends ChangeNotifier {
  /// Creates a controller that is not attached to an overlay yet.
  ///
  /// The builder binds the controller to its overlay when it is created.
  OverlayController();

  bool _isOpen = false;
  VoidCallback? _openCallback;
  VoidCallback? _closeCallback;

  /// Whether the overlay is currently open.
  ///
  /// This becomes true as soon as the overlay entry is inserted, and false
  /// when the closing animation has finished.
  bool get isOpen => _isOpen;

  /// Opens the overlay.
  ///
  /// Does nothing when the overlay is already open.
  void open() => _openCallback?.call();

  /// Closes the overlay.
  ///
  /// Does nothing when the overlay is already closed.
  void close() => _closeCallback?.call();

  /// Closes the overlay if it is open, opens it otherwise.
  void toggle() => isOpen ? close() : open();

  /// Binds this controller to the callbacks of an overlay.
  ///
  /// Called by the builder; you normally should not call this yourself.
  @internal
  void bind(VoidCallback open, VoidCallback close) {
    _openCallback = open;
    _closeCallback = close;
  }

  /// Updates [isOpen] and notifies listeners when the value changes.
  ///
  /// Called by the builder; you normally should not call this yourself.
  @internal
  void setOpen(bool value) {
    if (_isOpen == value) return;
    _isOpen = value;
    notifyListeners();
  }

  /// Detaches this controller from its overlay callbacks.
  ///
  /// Called by the builder; you normally should not call this yourself.
  @internal
  void unbind() {
    _openCallback = null;
    _closeCallback = null;
  }
}
