// ===== IMPORT LIBRARY =====
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

// ===== LAYAR SPLASH HOROR KHW MOVIE =====
class SplashScreen extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onCompleted;

  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 3000),
    this.onCompleted,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _progressAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.1, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeOutCubic,
      ),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeInOut,
      ),
    );

    _introController.forward();

    if (widget.onCompleted != null) {
      _timer = Timer(widget.duration, () {
        if (mounted) {
          widget.onCompleted!();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage('assets/images/splash_horror.jpg'),
      context,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060608),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideScreen =
                constraints.maxWidth > constraints.maxHeight * 0.78;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Latar belakang ambient untuk layar lebar (Browser / Tablet)
                if (isWideScreen) ...[
                  Image.asset(
                    'assets/images/splash_horror.jpg',
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: Color(0xFF060608)),
                  ),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.68),
                    ),
                  ),
                ],

                // Poster utama dengan efek zoom sinematik halus
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Center(
                    child: Image.asset(
                      'assets/images/splash_horror.jpg',
                      width: double.infinity,
                      height: double.infinity,
                      fit: isWideScreen ? BoxFit.contain : BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.background,
                        child: const Center(
                          child: Icon(
                            Icons.movie_filter_rounded,
                            size: 64,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Vignette halus di atas & bawah agar menyatu dengan layar
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.45),
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.65),
                        ],
                        stops: const [0.0, 0.16, 0.82, 1.0],
                      ),
                    ),
                  ),
                ),

                // Badge merek kecil di atas & progress bar tipis di bawah
                SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.52),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.primaryLight
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Text(
                            'KHW MOVIE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.2,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(48, 0, 48, 22),
                        child: AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: _progressAnimation.value,
                                minHeight: 3,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.12),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryLight,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
