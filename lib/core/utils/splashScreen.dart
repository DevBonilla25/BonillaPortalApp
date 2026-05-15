import 'package:flutter/material.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:video_player/video_player.dart';

import 'package:bonilla_portal/features/auth/presentation/login_page.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SharedPref _sharedPref = SharedPref();
  late VideoPlayerController _controller;
  bool _videoEnded = false; // Variable para controlar si el video ha terminado

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/screenshot/splashgb.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
        // Agrega un listener para detectar cuando el video llega al final
        _controller.addListener(() async {
          final pos = _controller.value.position;
          final dur = _controller.value.duration;
          if (dur == Duration.zero || pos < dur || _videoEnded) return;

          _videoEnded = true;
          if (!mounted) return;

          final userData = await _sharedPref.read('user');
          if (userData != null) {
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              'home',
              (route) => false,
            );
          } else {
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (context) => const LoginPage(),
              ),
            );
          }
        });
      });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        backgroundColor: Colors.white,
          body: Center(
            child: _controller.value.isInitialized
                ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
                : Container(), // En lugar de CircularProgressIndicator(), usa un Container vacío o cualquier otro widget que desees mostrar mientras se carga el video.
          )

      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }
}