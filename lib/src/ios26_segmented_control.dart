import 'package:flutter/widgets.dart';

/// A segmented control widget inspired by iOS 26 design.
///
/// Displays a horizontal row of [tabs] with an animated thumb indicator.
/// Fully customizable colors for thumb, text, and background.
class IOS26SegmentedControl extends StatefulWidget {
  final List<String> tabs;
  final int initialIndex;
  final ValueChanged<int> onValueChanged;

  // --- PARAMÈTRES DE COULEUR ---
  final Color thumbColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final Color backgroundColor;

  const IOS26SegmentedControl({
    super.key,
    required this.tabs,
    required this.onValueChanged,
    this.initialIndex = 0,
    // Valeurs par défaut "Dark Forest"
    this.thumbColor = const Color(0xFFFFD60A),      // Jaune
    this.activeTextColor = const Color(0xFF1B4D3E), // Vert foncé (pour contraste sur jaune)
    this.inactiveTextColor = const Color(0xFFFFFFFF),          // Blanc
    this.backgroundColor = const Color(0x40000000), // Noir 25%
  });

  @override
  State<IOS26SegmentedControl> createState() => _IOS26SegmentedControlState();
}

class _IOS26SegmentedControlState extends State<IOS26SegmentedControl> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    const double height = 40.0; // Un peu plus fin pour être élégant
    const double padding = 3.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalWidth = constraints.maxWidth;
        final double segmentWidth = (totalWidth - (padding * 2)) / widget.tabs.length;

        return Container(
          height: height,
          decoration: ShapeDecoration(
            color: widget.backgroundColor,
            shape: const StadiumBorder(),
          ),
          child: Stack(
            children: [
              // 1. LE THUMB (Curseur)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: const Cubic(0.2, 0.8, 0.2, 1.0),
                left: padding + (_currentIndex * segmentWidth),
                top: padding,
                bottom: padding,
                width: segmentWidth,
                child: Container(
                  decoration: ShapeDecoration(
                    color: widget.thumbColor,
                    shape: const StadiumBorder(),
                    shadows: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. LES TEXTES
              Row(
                children: List.generate(widget.tabs.length, (index) {
                  final bool isSelected = index == _currentIndex;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() => _currentIndex = index);
                        widget.onValueChanged(index);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? widget.activeTextColor
                                : widget.inactiveTextColor.withValues(alpha: 0.7),
                          ),
                          child: Text(widget.tabs[index]),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
