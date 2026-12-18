import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.child, super.key});

  final Widget child;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _backgroundFade;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _splashBlurOut;
  late final Animation<double> _childFadeIn;
  bool _isComplete = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    _backgroundFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.18, curve: Curves.easeInOut),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 0.42, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.88, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _splashBlurOut = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.76, 0.96, curve: Curves.easeInOutCubic),
    );
    _childFadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.82, 1, curve: Curves.easeOutCubic),
    );
    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _isComplete = true);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _childFadeIn,
          builder: (context, child) {
            return Offstage(
              offstage: !_isComplete && _childFadeIn.value == 0,
              child: Opacity(opacity: _childFadeIn.value, child: child),
            );
          },
          child: widget.child,
        ),
        if (!_isComplete)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final backgroundColor = Color.lerp(
                  const Color(0xFF160009),
                  const Color(0xFF4B001C),
                  _backgroundFade.value,
                );
                final blurSigma = _splashBlurOut.value * 24;
                final splashOpacity = (1 - _splashBlurOut.value).clamp(
                  0.0,
                  1.0,
                );

                return Opacity(
                  opacity: splashOpacity,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: blurSigma,
                      sigmaY: blurSigma,
                    ),
                    child: ColoredBox(
                      color: backgroundColor!,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final logoSize = math
                            .min(
                              constraints.maxWidth * 0.94,
                              constraints.maxHeight * 0.48,
                            )
                            .toDouble();

                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FadeTransition(
                                opacity: _logoFade,
                                child: ScaleTransition(
                                  scale: _logoScale,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ImageFiltered(
                                        imageFilter: ui.ImageFilter.blur(
                                          sigmaX: 28,
                                          sigmaY: 28,
                                        ),
                                        child: Image.asset(
                                          'assets/images/logo_bhabin_radar.png',
                                          width: logoSize * 1.04,
                                          height: logoSize * 1.04,
                                          fit: BoxFit.contain,
                                          color: const Color(
                                            0xFF9E1B47,
                                          ).withValues(alpha: 0.55),
                                          colorBlendMode: BlendMode.srcIn,
                                        ),
                                      ),
                                      Image.asset(
                                        'assets/images/logo_bhabin_radar.png',
                                        key: const ValueKey('splash-logo'),
                                        width: logoSize,
                                        height: logoSize,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              FadeTransition(
                                opacity: _logoFade,
                                child: const Text(
                                  'BHABIN RADAR',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    color: Color(0xFFFFF8F3),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
