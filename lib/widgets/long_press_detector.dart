import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../features/admin/admin_panel_screen.dart';

/// Long-press opens admin. Opaque hit target so video PlatformView cannot steal touches.
class LongPressZone extends StatefulWidget {
  const LongPressZone({
    super.key,
    required this.child,
    this.duration = AppConstants.longPressDuration,
  });

  final Widget child;
  final Duration duration;

  @override
  State<LongPressZone> createState() => _LongPressZoneState();
}

class _LongPressZoneState extends State<LongPressZone> {
  Timer? _timer;
  Offset? _down;

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    _down = null;
  }

  void _openAdmin() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
    );
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _down = e.localPosition;
        _timer?.cancel();
        _timer = Timer(widget.duration, _openAdmin);
      },
      onPointerMove: (e) {
        if (_down == null) return;
        if ((e.localPosition - _down!).distance > 40) {
          _cancel();
        }
      },
      onPointerUp: (_) => _cancel(),
      onPointerCancel: (_) => _cancel(),
      child: widget.child,
    );
  }
}
