import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'package:bonilla_portal/features/dashboard/presentation/dashboard_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _videoAsset = 'assets/screenshot/splashgb.mp4';

  late final VideoPlayerController _controller;
  bool _videoReady = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _preloadDashboard();
    _controller = VideoPlayerController.asset(_videoAsset)
      ..addListener(_onVideoUpdate);
    unawaited(_startVideo());
  }

  void _preloadDashboard() {
    unawaited(_ignore(ref.read(dashboardSessionUserProvider.future)));
    unawaited(_ignore(ref.read(dashboardTicketsProvider.future)));
  }

  Future<void> _ignore<T>(Future<T> future) async {
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _startVideo() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      setState(() {
        _videoReady = true;
      });
      await _controller.play();
    } catch (_) {
      _goHome();
    }
  }

  void _onVideoUpdate() {
    if (_controller.value.isCompleted) {
      _goHome();
    }
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.pushNamedAndRemoveUntil(context, 'home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _videoReady
          ? Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onVideoUpdate);
    _controller.dispose();
    super.dispose();
  }
}
