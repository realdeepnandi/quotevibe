import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/animated_logo_widget.dart';
import './widgets/gradient_background_widget.dart';
import './widgets/loading_indicator_widget.dart';
import './widgets/particle_effect_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _fadeController.forward();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize SharedPreferences
      await _initializeSharedPreferences();

      // Check API connectivity
      await _checkApiConnectivity();

      // Load cached quotes
      await _loadCachedQuotes();

      // Initialize theme settings
      await _initializeThemeSettings();

      // Minimum splash duration for better UX
      await Future.delayed(const Duration(milliseconds: 2500));

      setState(() {
        _isInitialized = true;
      });

      // Navigate to main screen after initialization
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToMainScreen();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to initialize app. Please try again.';
      });

      // Show retry option after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && _hasError) {
          _showRetryOption();
        }
      });
    }
  }

  Future<void> _initializeSharedPreferences() async {
    // Simulate SharedPreferences initialization
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _checkApiConnectivity() async {
    // Simulate API connectivity check
    await Future.delayed(const Duration(milliseconds: 500));
    // In real implementation, this would check API Ninjas connectivity
  }

  Future<void> _loadCachedQuotes() async {
    // Simulate loading cached quotes
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> _initializeThemeSettings() async {
    // Simulate theme settings initialization
    await Future.delayed(const Duration(milliseconds: 200));
  }

  void _navigateToMainScreen() {
    if (mounted) {
      // Add haptic feedback
      HapticFeedback.lightImpact();

      // Navigate with fade transition
      Navigator.of(context).pushReplacementNamed('/main-screen');
    }
  }

  void _showRetryOption() {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: AppTheme.lightTheme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Connection Error',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
            content: Text(
              _errorMessage,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _hasError = false;
                    _errorMessage = '';
                  });
                  _initializeApp();
                },
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: AppTheme.lightTheme.colorScheme.tertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackgroundWidget(
        child: Stack(
          children: [
            // Particle effects background
            const Positioned.fill(
              child: ParticleEffectWidget(),
            ),

            // Main content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Spacer to push content to center
                      const Spacer(flex: 2),

                      // App logo with animation
                      const AnimatedLogoWidget(),

                      SizedBox(height: 3.h),

                      // App name
                      Text(
                        'QuoteVibe',
                        style: AppTheme.lightTheme.textTheme.headlineLarge
                            ?.copyWith(
                          color: const Color(0xFF2D3748), // Soft dark gray
                          fontWeight: FontWeight.w300,
                          fontSize: 20.sp,
                          letterSpacing: 1.2,
                        ),
                      ),

                      SizedBox(height: 1.h),

                      // App tagline
                      Text(
                        'Daily Inspiration Awaits',
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF718096), // Soft gray
                          fontSize: 12.sp,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const Spacer(flex: 1),

                      // Loading indicator or error state
                      _hasError ? _buildErrorState() : _buildLoadingState(),

                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        const LoadingIndicatorWidget(),
        SizedBox(height: 2.h),
        Text(
          _isInitialized ? 'Ready to inspire!' : 'Loading inspiration...',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF718096), // Soft gray
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Column(
      children: [
        CustomIconWidget(
          iconName: 'error_outline',
          color: const Color(0xFFE53E3E), // Soft red
          size: 8.w,
        ),
        SizedBox(height: 1.h),
        Text(
          'Connection Issue',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF2D3748), // Soft dark gray
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          'Retrying automatically...',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: const Color(0xFF718096), // Soft gray
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}
