import 'package:material_ui/material_ui.dart';

/// Full-width Curved-Notch Navigation Bar (Deep Forest `#163B26`) with a
/// symmetrical Bézier cradle and elevated circular active icon bubble.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.onLogIssuePressed,
  });

  /// 0 = Home, 1 = Timeline, 2 = Profile.
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  /// Kept optional for backwards compatibility.
  final VoidCallback? onLogIssuePressed;

  static const Color _barColor = Color(0xFF163B26);

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _posAnim;
  double _currentPos = 0;

  static const _items = [
    (
      icon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
      label: 'Home',
    ),
    (
      icon: Icons.schedule_rounded,
      inactiveIcon: Icons.schedule_outlined,
      label: 'Timeline',
    ),
    (
      icon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
      label: 'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentPos = widget.currentIndex.toDouble();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _posAnim = AlwaysStoppedAnimation(_currentPos);
  }

  @override
  void didUpdateWidget(covariant AppBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animateTo(widget.currentIndex.toDouble());
    }
  }

  void _animateTo(double target) {
    final start = _posAnim.value;
    _posAnim = Tween<double>(begin: start, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller
      ..reset()
      ..forward();
    _currentPos = target;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double barHeight = 62;
    const double bubbleSize = 48;
    const double barTopOffset = 18;
    const double totalHeight = barHeight + barTopOffset;
    const double innerInset = 12;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: SizedBox(
        height: totalHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final slotWidth = (width - innerInset * 2) / _items.length;

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final pos = _posAnim.value;
                final centerX = innerInset + slotWidth * (pos + 0.5);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Curved notched bar
                    Positioned(
                      left: 0,
                      right: 0,
                      top: barTopOffset,
                      height: barHeight,
                      child: CustomPaint(
                        painter: _CurvedNavPainter(
                          centerX: centerX,
                          color: AppBottomNav._barColor,
                        ),
                      ),
                    ),
                    // Floating active circular bubble centered in the U-cradle
                    Positioned(
                      left: centerX - (bubbleSize / 2),
                      top: 0,
                      child: Container(
                        width: bubbleSize,
                        height: bubbleSize,
                        decoration: BoxDecoration(
                          color: AppBottomNav._barColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppBottomNav._barColor
                                  .withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _items[widget.currentIndex].icon,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                    // Tap targets & inactive icons
                    Positioned(
                      left: innerInset,
                      right: innerInset,
                      top: barTopOffset,
                      height: barHeight,
                      child: Row(
                        children: [
                          for (var i = 0; i < _items.length; i++)
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => widget.onTabSelected(i),
                                child: Semantics(
                                  label: _items[i].label,
                                  selected: i == widget.currentIndex,
                                  child: Center(
                                    child: AnimatedOpacity(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      opacity: i == widget.currentIndex
                                          ? 0.0
                                          : 0.85,
                                      child: Icon(
                                        _items[i].inactiveIcon,
                                        color: Colors.white,
                                        size: 27,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Material 3 primary-container style FAB (like Gmail / Google Drive):
/// soft botanical sage surface, zero border, deep forest icon + label, and
/// gentle elevation so it harmonizes with the dark forest curved nav bar.
class LogIssueFab extends StatelessWidget {
  const LogIssueFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const Color _green = Color(0xFF163B26);
  static const Color _surface = Color(0xFFD7EBDC);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: _surface,
        elevation: 5,
        shadowColor: _green.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(99),
          child: const SizedBox(
            height: 54,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: _green, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Log Issue',
                    style: TextStyle(
                      color: _green,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurvedNavPainter extends CustomPainter {
  const _CurvedNavPainter({required this.centerX, required this.color});

  final double centerX;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const double cornerRadius = 22;
    const double notchHalfWidth = 44;
    const double notchDepth = 38;

    final notchStart = (centerX - notchHalfWidth).clamp(
      cornerRadius,
      size.width - cornerRadius,
    );
    final notchEnd = (centerX + notchHalfWidth).clamp(
      cornerRadius,
      size.width - cornerRadius,
    );

    final path = Path()
      ..moveTo(0, cornerRadius)
      ..quadraticBezierTo(0, 0, cornerRadius, 0)
      ..lineTo(notchStart, 0)
      // Wide, clean U-shaped Bézier cradle around the floating bubble
      ..cubicTo(
        notchStart + notchHalfWidth * 0.45,
        0,
        centerX - notchHalfWidth * 0.55,
        notchDepth,
        centerX,
        notchDepth,
      )
      ..cubicTo(
        centerX + notchHalfWidth * 0.55,
        notchDepth,
        notchEnd - notchHalfWidth * 0.45,
        0,
        notchEnd,
        0,
      )
      ..lineTo(size.width - cornerRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, cornerRadius)
      ..lineTo(size.width, size.height - cornerRadius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - cornerRadius,
        size.height,
      )
      ..lineTo(cornerRadius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - cornerRadius)
      ..close();

    canvas.drawShadow(path, color.withValues(alpha: 0.22), 10, false);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvedNavPainter oldDelegate) =>
      oldDelegate.centerX != centerX || oldDelegate.color != color;
}
