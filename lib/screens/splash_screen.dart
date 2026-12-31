import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/bell.dart';

/// Rings the bell once, then calls [onDone]. It starts out looking the same as
/// the phone's own launch screen, so one runs into the other.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _bellSize = 288 * 0.85;

  late final _ring =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..addStatusListener((status) {
        if (status.isCompleted) widget.onDone();
      });
  late final _glow = CurvedAnimation(
    parent: _ring,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );
  late final _title = CurvedAnimation(
    parent: _ring,
    curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ring.isAnimating || _ring.isCompleted) return;
    // Hold still for people who have turned animations off.
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ring.value = 1;
      });
    } else {
      _ring.forward();
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _glow.dispose();
    _ring.dispose();
    super.dispose();
  }

  /// Three swings, dying away.
  double get _angle {
    final t = _ring.value;
    return 0.35 * sin(t * 6 * pi) * pow(1 - t, 1.5);
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: indigo,
      child: AnimatedBuilder(
        animation: _ring,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.9,
                    colors: [
                      gold.withValues(alpha: 0.28 * _glow.value),
                      gold.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Transform.rotate(
              angle: _angle,
              // It hangs from the ring at the top.
              alignment: const Alignment(0, -0.5),
              child: const Bell(size: _bellSize, color: gold),
            ),
            Transform.translate(
              offset: Offset(0, 128 + 16 * (1 - _title.value)),
              child: Opacity(
                opacity: _title.value,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Last Orders',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Find your next local',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
