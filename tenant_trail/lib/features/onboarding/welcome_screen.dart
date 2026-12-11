import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/tenant_trail_branding.dart';
import '../auth/auth_screen.dart';
import 'fluid_edge.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  int currentPage = 0;
  int? _incomingPage;
  Timer? _autoSlideTimer;

  late final Ticker _ticker;
  final FluidEdge _fluidEdge = FluidEdge();
  Duration _lastTickElapsed = Duration.zero;
  int _edgeFrameVersion = 0;

  bool _isDragging = false;
  bool _isTransitioning = false;
  double _dragDistance = 0;
  double _dragOriginY = 0.5;

  static const int _pageCount = 3;
  static const Duration _slideDuration = Duration(seconds: 7);
  static const double _footerReservedHeight = 116;

  static const List<Offset> _pageBackgroundScales = [
    Offset(-1, -1),
    Offset(1, 1),
    Offset(1, -1),
  ];

  static const List<Widget> _pages = [
    _PlaceholderPage(),
    _PlaceholderPage(),
    _WelcomePage(),
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _startAutoSlide();
  }

  void _ensureTickerRunning() {
    if (!_ticker.isActive) {
      _lastTickElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _stopTicker() {
    if (_ticker.isActive) {
      _ticker.stop();
    }
    _lastTickElapsed = Duration.zero;
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTickElapsed == Duration.zero
        ? 1 / 60
        : (elapsed - _lastTickElapsed).inMicroseconds / 1e6;
    _lastTickElapsed = elapsed;

    _fluidEdge.tick(dt);
    _edgeFrameVersion++;

    if (_fluidEdge.isFullyCovered && _incomingPage != null) {
      final landedPage = _incomingPage!;
      _stopTicker();
      setState(() {
        currentPage = landedPage;
        _incomingPage = null;
        _isTransitioning = false;
        _isDragging = false;
      });
      if (currentPage == _pageCount - 1) {
        _autoSlideTimer?.cancel();
      } else {
        _startAutoSlide();
      }
      return;
    }

    if (_fluidEdge.isFullyDismissed) {
      _stopTicker();
      setState(() {
        _incomingPage = null;
        _isTransitioning = false;
        _isDragging = false;
      });
      _startAutoSlide();
      return;
    }

    setState(() {});
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();

    if (currentPage >= _pageCount - 1) {
      return;
    }

    _autoSlideTimer = Timer(_slideDuration, () {
      if (!mounted || _isDragging || _isTransitioning) {
        return;
      }

      if (currentPage < _pageCount - 1) {
        _transitionTo(currentPage + 1, fromRight: true, originY: 0.5);
      }
    });
  }

  void _transitionTo(
    int page, {
    required bool fromRight,
    required double originY,
  }) {
    if (_isTransitioning ||
        _isDragging ||
        _incomingPage != null ||
        page < 0 ||
        page >= _pageCount ||
        page == currentPage) {
      return;
    }

    _autoSlideTimer?.cancel();
    _fluidEdge.startAutoSweep(
      newSide: fromRight ? FluidEdgeSide.right : FluidEdgeSide.left,
      newOriginY: originY,
    );
    setState(() {
      _incomingPage = page;
      _isTransitioning = true;
      _edgeFrameVersion++;
    });
    _ensureTickerRunning();
  }

  void _onHorizontalDragStart(DragStartDetails details, double height) {
    if (_isTransitioning || currentPage == _pageCount - 1) return;
    _autoSlideTimer?.cancel();
    _isDragging = true;
    _dragDistance = 0;
    _dragOriginY = (height <= 0 ? 0.5 : details.localPosition.dy / height)
        .clamp(0.08, 0.92);
  }

  void _onHorizontalDragUpdate(
    DragUpdateDetails details,
    double width,
    double height,
  ) {
    if (!_isDragging || _isTransitioning || currentPage == _pageCount - 1) {
      return;
    }
    if (width <= 0) return;

    _dragDistance += details.delta.dx;
    final touchY = (height <= 0 ? 0.5 : details.localPosition.dy / height)
        .clamp(0.08, 0.92);

    if (_dragDistance < 0 && currentPage < _pageCount - 1) {
      final target = currentPage + 1;
      if (_incomingPage != target || _fluidEdge.side != FluidEdgeSide.right) {
        _fluidEdge.reset(
          newSide: FluidEdgeSide.right,
          newOriginY: _dragOriginY,
        );
        _fluidEdge.isDragging = true;
        setState(() {
          _incomingPage = target;
        });
      }
      _fluidEdge.originY = _fluidEdge.originY * 0.72 + touchY * 0.28;
      _fluidEdge.dragAdvance = (-_dragDistance / width).clamp(0.0, 1.0);
      _fluidEdge.injectDragImpulse(-details.delta.dx / width);
      _ensureTickerRunning();
    } else if (_dragDistance > 0 && currentPage > 0) {
      final target = currentPage - 1;
      if (_incomingPage != target || _fluidEdge.side != FluidEdgeSide.left) {
        _fluidEdge.reset(
          newSide: FluidEdgeSide.left,
          newOriginY: _dragOriginY,
        );
        _fluidEdge.isDragging = true;
        setState(() {
          _incomingPage = target;
        });
      }
      _fluidEdge.originY = _fluidEdge.originY * 0.72 + touchY * 0.28;
      _fluidEdge.dragAdvance = (_dragDistance / width).clamp(0.0, 1.0);
      _fluidEdge.injectDragImpulse(details.delta.dx / width);
      _ensureTickerRunning();
    } else if (_incomingPage != null) {
      _fluidEdge.dragAdvance = 0.0;
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details, double width) {
    if (!_isDragging || _isTransitioning) return;
    _isDragging = false;

    if (_incomingPage == null) {
      _stopTicker();
      _startAutoSlide();
      return;
    }

    final velocityPx = details.primaryVelocity ?? 0;
    final goingRightToLeft = _fluidEdge.side == FluidEdgeSide.right;
    final flickVelocityNormalized = width > 0
        ? (goingRightToLeft ? -velocityPx / width : velocityPx / width)
        : 0.0;
    final shouldComplete =
        _fluidEdge.dragAdvance >= 0.24 || flickVelocityNormalized > 0.7;

    setState(() {
      _isTransitioning = true;
    });
    _fluidEdge.releaseDrag(
      shouldComplete: shouldComplete,
      normalizedFlickVelocity: flickVelocityNormalized,
    );
    _ensureTickerRunning();
  }

  void _onHorizontalDragCancel() {
    if (!_isDragging || _isTransitioning) return;
    _isDragging = false;

    if (_incomingPage == null) {
      _stopTicker();
      _startAutoSlide();
      return;
    }

    setState(() {
      _isTransitioning = true;
    });
    _fluidEdge.releaseDrag(shouldComplete: false);
    _ensureTickerRunning();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  Widget _buildPageLayer(int pageIndex) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        Positioned.fill(
          child: Opacity(
            opacity: 0.9,
            child: Transform.scale(
              scaleX: _pageBackgroundScales[pageIndex].dx,
              scaleY: _pageBackgroundScales[pageIndex].dy,
              child: Image.asset(
                'assets/images/onboarding_background.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              Expanded(child: _pages[pageIndex]),
              const SizedBox(height: _footerReservedHeight),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool swipeDisabled = currentPage == _pageCount - 1;
    final incoming = _incomingPage;
    final activeDotIndex =
        incoming != null && _fluidEdge.averageAdvance >= 0.5
            ? incoming
            : currentPage;

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final screenHeight = constraints.maxHeight;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: swipeDisabled
                ? null
                : (details) => _onHorizontalDragStart(details, screenHeight),
            onHorizontalDragUpdate: swipeDisabled
                ? null
                : (details) => _onHorizontalDragUpdate(
                    details,
                    screenWidth,
                    screenHeight,
                  ),
            onHorizontalDragEnd: swipeDisabled
                ? null
                : (details) => _onHorizontalDragEnd(details, screenWidth),
            onHorizontalDragCancel:
                swipeDisabled ? null : _onHorizontalDragCancel,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildPageLayer(currentPage),
                if (incoming != null)
                  ClipPath(
                    clipper: FluidEdgeClipper(
                      _fluidEdge,
                      repaintVersion: _edgeFrameVersion,
                    ),
                    child: _buildPageLayer(incoming),
                  ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 12, 32, 40),
                      child: SizedBox(
                        height: 64,
                        child: currentPage < _pageCount - 1
                            ? Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    _pageCount,
                                    (index) => Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: activeDotIndex == index
                                            ? const Color(0xFF236138)
                                            : Colors.white.withValues(
                                                alpha: 0.4,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : const _GetStartedButton(),
                      ),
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

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.image_outlined, size: 64, color: Color(0xFF236138)),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: const TenantTrailBranding(),
      ),
    );
  }
}

class _GetStartedButton extends StatefulWidget {
  const _GetStartedButton();

  @override
  State<_GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<_GetStartedButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        width: double.infinity,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _isPressed ? const Color(0xFFFDF9F5) : const Color(0xFF3D7A4F),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isPressed
              ? [
                  BoxShadow(
                    color: const Color(0xFF3D7A4F).withValues(alpha: 0.2),
                    offset: const Offset(0, 12),
                    blurRadius: 24,
                  ),
                ]
              : [],
        ),
        child: Text(
          'Get Started',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            height: 1.5,
            color: _isPressed ? const Color(0xFF615E56) : Colors.white,
          ),
        ),
      ),
    );
  }
}
