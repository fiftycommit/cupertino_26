import 'dart:math' as math;
import 'package:flutter/cupertino.dart';

/// A slider widget inspired by iOS 26 design.
///
/// Features a thick track, a pill-shaped thumb with a soft shadow,
/// tap + drag interaction, and optional snap divisions.
class IOS26Slider extends StatefulWidget {
  const IOS26Slider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.enabled = true,
    this.divisions,
    this.activeColor = CupertinoColors.activeBlue,
    this.inactiveColor = CupertinoColors.systemGrey4,
    this.trackHeight = 11,
    this.thumbWidth = 56,
    this.thumbHeight = 32,
    this.hitHeight = 44,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;

  final bool enabled;
  final int? divisions;

  final Color activeColor;
  final Color inactiveColor;

  final double trackHeight;
  final double thumbWidth;
  final double thumbHeight;

  /// Zone tactile (Apple-like)
  final double hitHeight;

  @override
  State<IOS26Slider> createState() => _IOS26SliderState();
}

class _IOS26SliderState extends State<IOS26Slider> {
  bool _dragging = false;

  double get _t => ((widget.value - widget.min) / (widget.max - widget.min))
      .clamp(0.0, 1.0);

  double _snapIfNeeded(double v) {
    final d = widget.divisions;
    if (d == null || d <= 0) return v;
    final step = (widget.max - widget.min) / d;
    final n = ((v - widget.min) / step).round();
    return (widget.min + n * step).clamp(widget.min, widget.max);
  }

  void _emitFromLocalDx(double dx, double width) {
    if (!widget.enabled || widget.onChanged == null) return;

    final usable = math.max(1.0, width - widget.thumbWidth);
    final left = (dx - widget.thumbWidth / 2).clamp(0.0, usable);
    final t = left / usable;
    var v = widget.min + t * (widget.max - widget.min);
    v = _snapIfNeeded(v);
    widget.onChanged!(v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onChanged != null;

    // "Disabled" look proche iOS
    final active = enabled
        ? widget.activeColor
        : widget.activeColor.withValues(alpha: 0.35);
    final inactive = enabled
        ? widget.inactiveColor
        : widget.inactiveColor.withValues(alpha: 0.45);

    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final usable = math.max(1.0, w - widget.thumbWidth);
        final left = _t * usable;

        // Active track va jusqu'au centre du thumb (comme iOS)
        final activeW = (left + widget.thumbWidth / 2).clamp(0.0, w);

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapDown: enabled
              ? (d) => _emitFromLocalDx(d.localPosition.dx, w)
              : null,
          onHorizontalDragStart: enabled
              ? (_) => setState(() => _dragging = true)
              : null,
          onHorizontalDragUpdate: enabled
              ? (d) => _emitFromLocalDx(d.localPosition.dx, w)
              : null,
          onHorizontalDragEnd: enabled
              ? (_) => setState(() => _dragging = false)
              : null,
          onHorizontalDragCancel: enabled
              ? () => setState(() => _dragging = false)
              : null,
          child: SizedBox(
            height: widget.hitHeight,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Track
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: widget.trackHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(widget.trackHeight),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: inactive),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: activeW,
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: active),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Thumb "pilule"
                Positioned(
                  left: left,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 120),
                    scale: _dragging ? 1.03 : 1.0,
                    child: _ThumbPill(
                      width: widget.thumbWidth,
                      height: widget.thumbHeight,
                      enabled: enabled,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThumbPill extends StatelessWidget {
  const _ThumbPill({
    required this.width,
    required this.height,
    required this.enabled,
  });

  final double width;
  final double height;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bg = enabled
        ? CupertinoColors.white
        : CupertinoColors.white.withValues(alpha: 0.90);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: [
          // ombre douce iOS-like
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF000000).withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      // petit highlight subtil (pas glass)
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            height: height * 0.45,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFFFFFFF).withValues(alpha: 0.55),
                  const Color(0xFFFFFFFF).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
