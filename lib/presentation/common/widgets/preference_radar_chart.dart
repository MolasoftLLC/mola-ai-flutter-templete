import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../common/localization/localization_extensions.dart';
import '../../../domain/eintities/preferences/taste_preference_profile.dart';

class PreferenceRadarChart extends StatelessWidget {
  const PreferenceRadarChart({super.key, required this.profile});
  final TastePreferenceProfile profile;

  @override
  Widget build(BuildContext context) {
    final axes = <_PreferenceAxisData>[
      _PreferenceAxisData(
        title: context.l10n.axisFruity,
        leftLabel: context.l10n.axisCalm,
        rightLabel: context.l10n.axisFruity,
        value: profile.fruity,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisSweetness,
        leftLabel: context.l10n.axisDry,
        rightLabel: context.l10n.axisSweet,
        value: profile.sweetness,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisAcidity,
        leftLabel: context.l10n.axisLowAcid,
        rightLabel: context.l10n.axisHighAcid,
        value: profile.acidity,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisUmami,
        leftLabel: context.l10n.axisLight,
        rightLabel: context.l10n.axisRich,
        value: profile.umami,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisFinish,
        leftLabel: context.l10n.axisMellow,
        rightLabel: context.l10n.axisSharp,
        value: profile.kire,
      ),
      _PreferenceAxisData(
        title: context.l10n.axisSpiciness,
        leftLabel: context.l10n.axisGentle,
        rightLabel: context.l10n.axisKick,
        value: profile.spiciness,
      ),
    ];
    return _PreferenceRadarChart(axes: axes);
  }
}

class _PreferenceRadarChart extends StatefulWidget {
  const _PreferenceRadarChart({required this.axes});

  final List<_PreferenceAxisData> axes;

  @override
  State<_PreferenceRadarChart> createState() => _PreferenceRadarChartState();
}

class _PreferenceRadarChartState extends State<_PreferenceRadarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  final UniqueKey _visibilityKey = UniqueKey();
  bool _hasAnimated = false;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 280.0);
        final chartRadius = size / 2 * 0.72;
        final labelRadius = chartRadius + 30;
        final labelWidth = 68.0;

        return VisibilityDetector(
          key: _visibilityKey,
          onVisibilityChanged: (info) {
            _isVisible = info.visibleFraction > 0.35;
            if (!_hasAnimated && _isVisible) {
              _hasAnimated = true;
              _controller.forward();
            }
          },
          child: SizedBox(
            width: size,
            height: size + 40,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(size, size),
                      painter: _PreferenceRadarPainter(
                        axes: widget.axes,
                        chartRadius: chartRadius,
                        progress: _animation.value,
                      ),
                    ),
                    for (var i = 0; i < widget.axes.length; i++)
                      _buildAxisLabel(
                        widget.axes[i].title,
                        size,
                        labelRadius,
                        labelWidth,
                        i,
                        widget.axes.length,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void didUpdateWidget(covariant _PreferenceRadarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEqualsAxis(oldWidget.axes, widget.axes)) {
      _hasAnimated = false;
      _controller.reset();
      if (_isVisible) {
        _hasAnimated = true;
        _controller.forward();
      }
    }
  }

  bool _listEqualsAxis(
    List<_PreferenceAxisData> a,
    List<_PreferenceAxisData> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final left = a[i];
      final right = b[i];
      if (left.title != right.title ||
          (left.value - right.value).abs() > 0.0001) {
        return false;
      }
    }
    return true;
  }

  Widget _buildAxisLabel(
    String title,
    double size,
    double radius,
    double labelWidth,
    int index,
    int total,
  ) {
    final angle = -math.pi / 2 + (2 * math.pi * index) / total;
    final dx = math.cos(angle) * radius;
    final dy = math.sin(angle) * radius;

    final proposedLeft = size / 2 + dx - labelWidth / 2;
    final proposedTop = size / 2 + dy - 12;
    final safeLeft = (proposedLeft.clamp(0.0, size - labelWidth)) as double;
    final safeTop = (proposedTop.clamp(0.0, size - 30)) as double;

    return Positioned(
      left: safeLeft,
      top: safeTop,
      width: labelWidth,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PreferenceRadarPainter extends CustomPainter {
  _PreferenceRadarPainter({
    required this.axes,
    required this.chartRadius,
    required this.progress,
  });

  final List<_PreferenceAxisData> axes;
  final double chartRadius;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final angleStep = (2 * math.pi) / axes.length;
    const levelCount = 4;

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final fillPaint = Paint()
      ..color = const Color(0xFFFFD54F).withOpacity(0.32)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var level = 1; level <= levelCount; level++) {
      final factor = level / levelCount;
      final path = Path();
      for (var i = 0; i < axes.length; i++) {
        final angle = -math.pi / 2 + angleStep * i;
        final dx = center.dx + math.cos(angle) * chartRadius * factor;
        final dy = center.dy + math.sin(angle) * chartRadius * factor;
        if (i == 0) {
          path.moveTo(dx, dy);
        } else {
          path.lineTo(dx, dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < axes.length; i++) {
      final angle = -math.pi / 2 + angleStep * i;
      final dx = center.dx + math.cos(angle) * chartRadius;
      final dy = center.dy + math.sin(angle) * chartRadius;
      canvas.drawLine(center, Offset(dx, dy), axisPaint);
    }

    final animationValue = progress.clamp(0.0, 1.0).toDouble();

    final radarPath = Path();
    for (var i = 0; i < axes.length; i++) {
      final angle = -math.pi / 2 + angleStep * i;
      final baseValue = axes[i].value.clamp(0.0, 1.0);
      final value = baseValue * animationValue;
      final dx = center.dx + math.cos(angle) * chartRadius * value;
      final dy = center.dy + math.sin(angle) * chartRadius * value;
      if (i == 0) {
        radarPath.moveTo(dx, dy);
      } else {
        radarPath.lineTo(dx, dy);
      }
    }
    radarPath.close();

    canvas.drawPath(radarPath, fillPaint);
    canvas.drawPath(radarPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _PreferenceRadarPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      chartRadius != oldDelegate.chartRadius ||
      axes != oldDelegate.axes;
}

class _PreferenceAxisData {
  final String title;
  final String leftLabel;
  final String rightLabel;
  final double value;

  const _PreferenceAxisData({
    required this.title,
    required this.leftLabel,
    required this.rightLabel,
    required this.value,
  });
}
