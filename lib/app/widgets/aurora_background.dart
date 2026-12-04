import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// A slowly flowing fragment-shader background. Shows [fallback] while the
/// shader loads, if it cannot load, or when the user asked for reduced motion.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    required this.base,
    required this.colorA,
    required this.colorB,
    required this.strength,
    required this.fallback,
    super.key,
  });

  final Color base;
  final Color colorA;
  final Color colorB;
  final double strength;
  final Widget fallback;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(
      (elapsed) => _time.value = elapsed.inMicroseconds / 1e6,
    );
    _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('shaders/aurora.frag');
      if (!mounted) return;
      setState(() => _shader = program.fragmentShader());
    } on Object catch (error) {
      debugPrint('Aurora shader unavailable: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _ticker.muted = state != AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (animate && !_ticker.isActive) _ticker.start();
    if (!animate && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null || MediaQuery.disableAnimationsOf(context)) {
      return widget.fallback;
    }
    return RepaintBoundary(
      child: CustomPaint(
        painter: _AuroraPainter(
          shader: shader,
          time: _time,
          base: widget.base,
          colorA: widget.colorA,
          colorB: widget.colorB,
          strength: widget.strength,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.shader,
    required this.time,
    required this.base,
    required this.colorA,
    required this.colorB,
    required this.strength,
  }) : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueListenable<double> time;
  final Color base;
  final Color colorA;
  final Color colorB;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..getUniformVec2('uSize').set(size.width, size.height)
      ..getUniformFloat('uTime').set(time.value)
      ..getUniformVec3('uBase').set(base.r, base.g, base.b)
      ..getUniformVec3('uColorA').set(colorA.r, colorA.g, colorA.b)
      ..getUniformVec3('uColorB').set(colorB.r, colorB.g, colorB.b)
      ..getUniformFloat('uStrength').set(strength);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.base != base ||
      old.colorA != colorA ||
      old.colorB != colorB ||
      old.strength != strength;
}
