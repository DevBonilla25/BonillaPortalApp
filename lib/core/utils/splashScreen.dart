import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'package:bonilla_portal/core/app_update/app_update_page.dart';
import 'package:bonilla_portal/core/app_update/app_update_service.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_providers.dart';
import 'package:bonilla_portal/core/auth/app_role.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _videoAsset = 'assets/screenshot/splashgb.mp4';

  late final Future<String?> _sessionFuture;
  late final VideoPlayerController _controller;
  bool _videoReady = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _validateSession();
    _controller = VideoPlayerController.asset(_videoAsset)
      ..addListener(_onVideoUpdate);
    unawaited(_startVideo());
  }

  Future<String?> _validateSession() async {
    try {
      final user = await ref.read(dashboardSessionUserProvider.future);
      if ((user.id ?? '').isNotEmpty) {
        unawaited(_ignore(ref.read(dashboardTicketsProvider.future)));
        return AppEntryRoute.forUser(user);
      }
      return null;
    } catch (_) {
      return null;
    }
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
      unawaited(_leaveAfterSession());
    }
  }

  void _onVideoUpdate() {
    if (_controller.value.isCompleted) {
      unawaited(_leaveAfterSession());
    }
  }

  Future<void> _leaveAfterSession() async {
    if (_leaving || !mounted) return;
    final entryRoute = await _sessionFuture;
    if (!mounted || _leaving) return;

    try {
      final updateInfo = await AppUpdateService().checkForRequiredUpdate();
      if (!mounted || _leaving) return;

      if (updateInfo.updateRequired) {
        _leaving = true;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(
            builder: (_) => AppUpdatePage(updateInfo: updateInfo),
          ),
          (_) => false,
        );
        return;
      }
    } catch (_) {
      // Un fallo temporal de Firebase no debe impedir el ingreso a la app.
    }

    if (!mounted || _leaving) return;
    _leaving = true;
    Navigator.pushNamedAndRemoveUntil(
      context,
      entryRoute ?? 'login',
      (_) => false,
    );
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
