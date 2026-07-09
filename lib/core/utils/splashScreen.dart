import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'package:bonilla_portal/features/auth/presentation/login_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

/// Splash: video en pantalla; sesión Laravel en paralelo → login o home al terminar.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _videoAsset = 'assets/screenshot/splashgb.mp4';
  static const _startupTimeout = Duration(seconds: 8);

  late final Future<bool> _sessionFuture;

  VideoPlayerController? _controller;
  bool _left = false;
  bool _videoEnded = false;

  @override
  void initState() {
    super.initState();
    _sessionFuture =
        ref.read(logisticsAuthRepositoryProvider).hasValidSession();
    _controller = VideoPlayerController.asset(_videoAsset)
      ..addListener(_onVideoUpdate);
    unawaited(_startVideo());
  }

  Future<void> _startVideo() async {
    try {
      await _controller!.initialize().timeout(_startupTimeout);
      if (!mounted) return;
      await _controller!.play();
    } catch (_) {
      _videoEnded = true;
      unawaited(_tryLeave());
    }
  }

  void _onVideoUpdate() {
    final ctrl = _controller;
    if (ctrl == null || !mounted) return;

    if (ctrl.value.isInitialized) {
      setState(() {});
    }

    if (ctrl.value.isCompleted && !_videoEnded) {
      _videoEnded = true;
      unawaited(_tryLeave());
    }
  }

  /// Navega cuando el video terminó y la sesión ya se resolvió (o espera lo mínimo).
  Future<void> _tryLeave() async {
    if (_left || !mounted) return;

    bool goHome;
    try {
      goHome = await _sessionFuture.timeout(
        _startupTimeout,
        onTimeout: () => false,
      );
    } catch (_) {
      goHome = false;
    }

    if (!mounted || _left) return;
    _leave(goHome);
  }

  void _leave(bool goHome) {
    if (_left || !mounted) return;
    _left = true;

    if (goHome) {
      Navigator.pushNamedAndRemoveUntil(context, 'home', (_) => false);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final ready = ctrl != null && ctrl.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ready
          ? Stack(
              fit: StackFit.expand,
              children: [
                FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: ctrl.value.size.width,
                    height: ctrl.value.size.height,
                    child: VideoPlayer(ctrl),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
    );
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideoUpdate);
    _controller?.dispose();
    super.dispose();
  }
}
