import 'dart:async';

import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/auth/domain/usecases/auth_usecases.dart';
// import 'package:imrabo/core/routing/app_routes.dart';
import 'package:imrabo/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 1500), _continue);
  }

  void _continue() {
    if (!mounted) {
      return;
    }

    _restoreAndContinue();
  }

  Future<void> _restoreAndContinue() async {
    var authenticated = false;
    try {
      authenticated = await locator<AuthUseCases>().restoreSession() != null;
    } catch (_) {
      // An existing secure access token permits local-first startup during a
      // temporary outage. The next protected API request will refresh it.
      // Preserve local-first startup when the API is temporarily unavailable.
      authenticated = await locator<AuthUseCases>().hasLocalSession();
    }
    if (!mounted) return;
    unawaited(
      Navigator.of(context).pushReplacementNamed(
        authenticated ? AppRoutes.permissions : AppRoutes.auth,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(scale: _scaleAnimation, child: child),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  border: Border.all(color: colorScheme.outline),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 42,
                  color: colorScheme.onPrimary,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'ImRabo',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Your intelligent workspace',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
