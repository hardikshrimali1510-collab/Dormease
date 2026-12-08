import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/dormease_logo_widget.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _hasNavigated = false;

  // Animations
  late Animation<double> _bgFadeAnimation;
  late Animation<double> _topSpinnerFadeAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _shimmerSweepAnimation;
  late Animation<double> _subtitle1FadeAnimation;
  late Animation<double> _subtitle2FadeAnimation;
  late Animation<double> _finalFadeOutAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );

    // 0.0s – 1.0s: Background fade-in
    _bgFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 1.0 / 6.0, curve: Curves.easeOut),
    );

    // 0.0s – 1.0s: Top processing indicator fade-in
    _topSpinnerFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 1.0 / 6.0, curve: Curves.easeIn),
    );

    // 1.0s – 2.0s: Logo fade & scale-up (0.85 -> 1.0)
    _logoFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(1.0 / 6.0, 2.0 / 6.0, curve: Curves.easeOut),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(1.0 / 6.0, 2.0 / 6.0, curve: Curves.easeInOut),
      ),
    );

    // 2.0s – 3.5s: Glow/Highlight sweep position (-1.0 -> 2.0)
    _shimmerSweepAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(2.0 / 6.0, 3.5 / 6.0, curve: Curves.easeInOut),
      ),
    );

    // 3.5s – 5.0s: "Preparing your space..." fade-in
    _subtitle1FadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(3.5 / 6.0, 4.2 / 6.0, curve: Curves.easeIn),
    );

    // 5.0s – 5.7s: Transition "Preparing your space..." to "Almost ready..."
    _subtitle2FadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(5.3 / 6.0, 5.7 / 6.0, curve: Curves.easeIn),
    );

    // 5.7s – 6.0s: Smooth final screen fade-out (1.0 -> 0.0)
    _finalFadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(5.7 / 6.0, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Completion callback at exactly 6.0s
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToLogin();
      }
    });

    _controller.forward();
  }

  void _navigateToLogin() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value; // 0.0 to 1.0
        final isGlowActive = progress >= (2.0 / 6.0) && progress <= (3.5 / 6.0);
        final isPhase2Text = progress >= (5.0 / 6.0);

        return Opacity(
          opacity: _finalFadeOutAnimation.value.clamp(0.0, 1.0),
          child: Scaffold(
            backgroundColor: Color.lerp(
              Colors.white,
              AppTheme.surfaceColor,
              _bgFadeAnimation.value,
            ),
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 1. Centered DormEase Logo & App Name with Fade, Scale, & Glow Sweep
                      Opacity(
                        opacity: _logoFadeAnimation.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: _logoScaleAnimation.value,
                          child: isGlowActive
                              ? ShaderMask(
                                  shaderCallback: (bounds) {
                                    final sweepPos = _shimmerSweepAnimation.value;
                                    return LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: const [
                                        Colors.white,
                                        Color(0xFF93C5FD), // Light bright highlight
                                        Colors.white,
                                      ],
                                      stops: [
                                        (sweepPos - 0.25).clamp(0.0, 1.0),
                                        sweepPos.clamp(0.0, 1.0),
                                        (sweepPos + 0.25).clamp(0.0, 1.0),
                                      ],
                                    ).createShader(bounds);
                                  },
                                  blendMode: BlendMode.srcATop,
                                  child: const DormEaseLogoWidget(),
                                )
                              : const DormEaseLogoWidget(),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 2. Circular Loading Indicator BELOW Logo & App Name
                      Opacity(
                        opacity: _topSpinnerFadeAnimation.value.clamp(0.0, 1.0),
                        child: SizedBox(
                          height: 36,
                          width: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryBlue,
                            ),
                            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 3. Subtitle Text under logo
                      SizedBox(
                        height: 30,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // "Preparing your space..." (3.5s - 5.0s)
                            if (!isPhase2Text)
                              Opacity(
                                opacity: _subtitle1FadeAnimation.value.clamp(0.0, 1.0),
                                child: const Text(
                                  'Preparing your space...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.slateText,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),

                            // "Almost ready..." (5.0s - 5.7s)
                            if (isPhase2Text)
                              Opacity(
                                opacity: _subtitle2FadeAnimation.value.clamp(0.0, 1.0),
                                child: const Text(
                                  'Almost ready...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryBlue,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
