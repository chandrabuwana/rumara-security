import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmergencyHoldButton extends StatefulWidget {
  const EmergencyHoldButton({
    super.key,
    required this.onTriggered,
    this.size = 66,
    this.holdDuration = const Duration(seconds: 2),
  });

  final VoidCallback? onTriggered;
  final double size;
  final Duration holdDuration;

  @override
  State<EmergencyHoldButton> createState() => _EmergencyHoldButtonState();
}

class _EmergencyHoldButtonState extends State<EmergencyHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.holdDuration)
        ..addStatusListener(_onStatus);
  OverlayEntry? _overlay;
  DateTime? _downAt;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _removeOverlay();
    HapticFeedback.heavyImpact();
    _controller.reset();
    widget.onTriggered?.call();
  }

  void _start() {
    if (widget.onTriggered == null) return;
    _downAt = DateTime.now();
    HapticFeedback.mediumImpact();
    _overlay = OverlayEntry(
      builder: (_) => EmergencyHoldOverlay(progress: _controller),
    );
    Overlay.of(context, rootOverlay: true).insert(_overlay!);
    _controller.forward(from: 0);
  }

  void _cancel() {
    if (_controller.isCompleted || _overlay == null) return;
    final shortTap = _downAt != null &&
        DateTime.now().difference(_downAt!) < const Duration(milliseconds: 350);
    _controller.stop();
    _controller.reset();
    _removeOverlay();
    if (shortTap && mounted) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tahan tombol 2 detik untuk tanda darurat.'),
          ),
        );
    }
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tombol darurat, tahan 2 detik',
      child: Listener(
        onPointerDown: (_) => _start(),
        onPointerUp: (_) => _cancel(),
        onPointerCancel: (_) => _cancel(),
        child: Container(
          width: widget.size.r,
          height: widget.size.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment(-0.35, -1),
              end: Alignment(0.35, 1),
              colors: [Color(0xFFF2555A), Color(0xFFB4232A)],
            ),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99B4232A),
                blurRadius: 22,
                offset: Offset(0, 10),
                spreadRadius: -6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.warning_amber_rounded,
            color: Colors.white,
            size: 30.sp,
          ),
        ),
      ),
    );
  }
}

class EmergencyHoldOverlay extends StatelessWidget {
  const EmergencyHoldOverlay({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xB8071630),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Center(
            child: AnimatedBuilder(
              animation: progress,
              builder: (context, _) {
                final remaining = (2 * (1 - progress.value)).clamp(0.0, 2.0);
                final label =
                    '${remaining.toStringAsFixed(1).replaceAll('.', ',')} d';
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'TERUS TAHAN',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    6.verticalSpace,
                    Text(
                      'Menyiapkan tanda darurat…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    30.verticalSpace,
                    SizedBox(
                      width: 200.r,
                      height: 200.r,
                      child: CustomPaint(
                        painter: _RingPainter(progress.value),
                        child: Center(
                          child: Container(
                            width: 176.r,
                            height: 176.r,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment(-0.35, -1),
                                end: Alignment(0.35, 1),
                                colors: [Color(0xFFF2555A), Color(0xFFB4232A)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xB3E5484D),
                                  blurRadius: 40,
                                  offset: Offset(0, 20),
                                  spreadRadius: -10,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.white,
                                  size: 52.sp,
                                ),
                                4.verticalSpace,
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 30.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    28.verticalSpace,
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 290.w),
                      child: Text(
                        'Setelah ini, lengkapi jenis kejadian lalu kirim ke petugas jaga dan pengelola.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14.5.sp,
                          height: 1.5,
                        ),
                      ),
                    ),
                    22.verticalSpace,
                    Container(
                      height: 40.h,
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Lepas jari untuk membatalkan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius - 6);
    final base = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    final fill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.value != value;
}
