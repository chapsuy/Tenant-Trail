import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/widgets/tenant_trail_branding.dart';
import '../auth/auth_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;
  Timer? _autoSlideTimer;

  static const int _pageCount = 3;
  static const Duration _slideDuration = Duration(seconds: 7);
  static const Duration _transitionDuration = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();

    if (currentPage >= _pageCount - 1) {
      return;
    }

    _autoSlideTimer = Timer(_slideDuration, () {
      if (!mounted || !_pageController.hasClients) {
        return;
      }

      if (currentPage < _pageCount - 1) {
        _pageController.nextPage(
          duration: _transitionDuration,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      currentPage = index;
    });

    if (index == _pageCount - 1) {
      _autoSlideTimer?.cancel();
    } else {
      _startAutoSlide();
    }
  }

  void _nextPage() {
    if (currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: _transitionDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA9D7BE),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: currentPage == _pageCount - 1
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                onPageChanged: _onPageChanged,
                children: const [
                  _PlaceholderPage(),
                  _PlaceholderPage(),
                  _WelcomePage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 12, 32, 40),
              child: SizedBox(
                height: 64,
                child: currentPage < _pageCount - 1
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Skip',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Color(0xFF404941),
                              ),
                            ),
                          ),
                          Row(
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
                                  color: currentPage == index
                                      ? const Color(0xFF236138)
                                      : Colors.white.withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _nextPage,
                            child: const Text(
                              'Next',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Color(0xFF404941),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const _GetStartedButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.image_outlined,
        size: 64,
        color: Color(0xFF236138),
      ),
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
          MaterialPageRoute(
            builder: (context) => const AuthScreen(),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        width: double.infinity,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _isPressed
              ? const Color(0xFFFDF9F5)
              : const Color(0xFF3D7A4F),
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
            color: _isPressed
                ? const Color(0xFF615E56)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}