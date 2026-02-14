import 'dart:ui';
import 'package:flutter/widgets.dart';

/// A toggle switch widget inspired by iOS 26 design.
///
/// Features a pill-shaped track with an animated thumb,
/// supports tap and horizontal drag gestures.
/// Fully scalable via the [height] parameter.
class IOS26Switch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double height;
  final Color activeColor;

  const IOS26Switch({
    super.key,
    required this.value,
    required this.onChanged,
    this.height = 28.0,
    this.activeColor = const Color(0xFF35C759),
  });

  @override
  State<IOS26Switch> createState() => _IOS26SwitchState();
}

class _IOS26SwitchState extends State<IOS26Switch>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;

  // --- RATIOS GOLDEN MASTER ---

  // 1. PADDING : 2.0px. Toujours parfait.
  static const double kPaddingRatio = 2.0 / 28.0;

  // 2. LARGEUR SWITCH : 70px sur 28px.
  // On passe de 67 à 70 pour gagner la "respiration" à gauche.
  // Ratio 2.5 pile.
  static const double kAspectRatio = 70.0 / 28.0;

  // 3. THUMB : 40px.
  // On l'ajuste d'un pixel (39 -> 40) pour qu'il remplisse bien
  // la nouvelle largeur sans être trop petit.
  static const double kThumbAspect = 40.0 / 28.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: widget.value ? 1.0 : 0.0,
    );
    _positionAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Cubic(0.2, 0.8, 0.2, 1.0),
    );
  }

  @override
  void didUpdateWidget(IOS26Switch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.value) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    widget.onChanged(!widget.value);
  }

  void _onDragStart(DragStartDetails details) => _animationController.stop();

  void _onDragUpdate(DragUpdateDetails details, double travelDistance) {
    final double delta = details.primaryDelta! / travelDistance;
    _animationController.value += delta;
  }

  void _onDragEnd(DragEndDetails details) {
    bool newValue = _animationController.value >= 0.5;
    if (details.primaryVelocity! > 0) newValue = true;
    if (details.primaryVelocity! < 0) newValue = false;

    if (newValue) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }

    if (newValue != widget.value) widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    final double height = widget.height;
    final double width = height * kAspectRatio;

    final double padding = height * kPaddingRatio;

    final double thumbHeight = height - (padding * 2);
    final double thumbWidth = height * kThumbAspect;

    final double minTravel = padding;
    final double maxTravel = width - thumbWidth - padding;
    final double travelDistance = maxTravel - minTravel;

    final double shadowBlur = height * 0.07;
    final double shadowOffset = height * 0.035;

    return GestureDetector(
      onTap: _onTap,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: (d) => _onDragUpdate(d, travelDistance),
      onHorizontalDragEnd: _onDragEnd,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          final Color? trackColor = Color.lerp(
            const Color(0xFFE5E5EA),
            widget.activeColor,
            _positionAnimation.value,
          );

          final double currentLeft = lerpDouble(
            minTravel,
            maxTravel,
            _positionAnimation.value,
          )!;

          return Container(
            width: width,
            height: height,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: trackColor,
            ),
            child: Stack(
              children: [
                Positioned(
                  left: currentLeft,
                  top: padding,
                  child: Container(
                    width: thumbWidth,
                    height: thumbHeight,
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: const Color(0xFFFFFFFF),
                      shadows: [
                        BoxShadow(
                          color: const Color(0xFF000000).withValues(alpha: 0.12),
                          blurRadius: shadowBlur,
                          offset: Offset(0, shadowOffset),
                        ),
                        BoxShadow(
                          color: const Color(0xFF000000).withValues(alpha: 0.04),
                          blurRadius: 0.5,
                          offset: Offset.zero,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
